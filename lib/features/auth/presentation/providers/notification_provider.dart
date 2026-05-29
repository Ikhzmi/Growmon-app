import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../core/firebase/firebase_service.dart';
import '../../../../core/notifications/notification_service.dart';
import '../../../../core/cache/cache_keys.dart';

/// Apakah permission notifikasi sudah diberikan?
///
final requestNotificationPermissionProvider = FutureProvider<bool>((ref) async {
  return NotificationService.instance.requestPermission();
});

/// Token FCM device saat ini. Null jika belum ada / gagal.
///
final fcmTokenProvider = FutureProvider<String?>((ref) async {
  return NotificationService.instance.getToken();
});

/// Simpan FCM token ke Firestore untuk user yang sedang login.
///
final saveFcmTokenProvider = FutureProvider<void>((ref) async {
  final user = FirebaseService.instance.auth.currentUser;
  if (user == null) return;
  await NotificationService.instance.saveFcmToken(user.uid);
});

/// Notifier untuk actions scheduling — Dev B pakai ini setelah data anak tersimpan.
///
final notificationSchedulerProvider = Provider<NotificationScheduler>((ref) {
  return NotificationScheduler();
});

/// Helper class yang mengekspose semua scheduling actions.
/// Dibuat class terpisah agar Dev B bisa inject dan test.
/// Membersihkan unread count saat app foreground resume
/// Stream yang reaktif — badge otomatis update setiap kali ada perubahan Hive box
final unreadCountProvider = StreamProvider<int>((ref) async* {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  final boxKey = uid != null ? 'notif_list_v2_$uid' : 'notif_list_v2';
  // Emit awal
  yield _countUnread(boxKey);
  // Listen perubahan di Hive box notifications (key user-specific)
  final box = Hive.box(CacheKeys.boxNotifications);
  await for (final _ in box.watch(key: boxKey)) {
    yield _countUnread(boxKey);
  }
});

int _countUnread(String boxKey) {
  try {
    final box = Hive.box(CacheKeys.boxNotifications);
    final raw = box.get(boxKey);
    if (raw == null) return 0;
    final list = (jsonDecode(raw as String) as List<dynamic>)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    return list.where((n) => !(n['isRead'] as bool? ?? false)).length;
  } catch (_) {
    return 0;
  }
}

/// Helpers untuk invalidasi unread count dari mana saja
void refreshUnreadCount(WidgetRef ref) {
  ref.invalidate(unreadCountProvider);
}

class NotificationScheduler {
  final NotificationService _svc = NotificationService.instance;

  /// Jadwalkan semua pengingat untuk satu anak sekaligus:
  /// - Pengingat pengukuran bulanan
  /// - Pengingat semua milestone KPSP yang belum lewat
  /// - Pengingat hari ulang tahun anak
  /// - Pengingat imunisasi (jika ada jadwal yang belum lewat)
  Future<void> scheduleAllReminders({
    required String childId,
    required String childName,
    required DateTime birthDate,
    List<Map<String, dynamic>> immunizations = const [],
  }) async {
    await _svc.scheduleMonthlyAnniversaryReminders(
      childId: childId,
      childName: childName,
      birthDate: birthDate,
    );

    // Jadwalkan pengingat ulang tahun anak
    await _svc.scheduleBirthdayReminder(
      childId: childId,
      childName: childName,
      birthDate: birthDate,
    );

    const kpspMilestones = [6, 9, 12, 15, 18, 21, 24];
    for (final ageMonths in kpspMilestones) {
      await _svc.scheduleKpspMilestoneReminder(
        childName: childName,
        birthDate: birthDate,
        ageMonths: ageMonths,
      );
    }

    // Jadwalkan pengingat imunisasi H-1 untuk setiap vaksin
    for (final imm in immunizations) {
      final name = imm['name'] as String? ?? '';
      final dateStr = imm['date'] as String?;
      if (name.isEmpty || dateStr == null) continue;
      final date = DateTime.tryParse(dateStr);
      if (date == null) continue;
      await _svc.scheduleImmunizationReminder(
        vaccineName: name,
        vaccineDate: date,
      );
    }
  }

  /// Cancel dan reschedule pengingat (pakai saat pindah anak aktif).
  Future<void> rescheduleForChild({
    required String childId,
    required String childName,
    required DateTime birthDate,
    List<Map<String, dynamic>> immunizations = const [],
  }) async {
    await _svc.cancelAll();
    await scheduleAllReminders(
      childId: childId,
      childName: childName,
      birthDate: birthDate,
      immunizations: immunizations,
    );
  }

  /// Cancel semua notifikasi terjadwal (pakai saat logout).
  Future<void> cancelAll() async {
    await _svc.cancelAll();
  }
}
