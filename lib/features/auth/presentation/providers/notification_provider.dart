import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/firebase/firebase_service.dart';
import '../../../../core/notifications/notification_service.dart';

/// Apakah permission notifikasi sudah diberikan?
///
/// Dev B: Panggil di akhir onboarding (setelah data anak tersimpan):
/// ```dart
/// final granted = await ref.read(requestNotificationPermissionProvider.future);
/// ```
final requestNotificationPermissionProvider = FutureProvider<bool>((ref) async {
  return NotificationService.instance.requestPermission();
});

/// Token FCM device saat ini. Null jika belum ada / gagal.
///
/// Dev B: Tidak perlu dipakai langsung — dipanggil otomatis oleh [saveFcmTokenProvider].
final fcmTokenProvider = FutureProvider<String?>((ref) async {
  return NotificationService.instance.getToken();
});

/// Simpan FCM token ke Firestore untuk user yang sedang login.
/// Dev B: watch/read ini setelah login berhasil.
///
/// ```dart
/// // Di auth_notifier setelah login berhasil:
/// ref.read(saveFcmTokenProvider);
/// ```
final saveFcmTokenProvider = FutureProvider<void>((ref) async {
  final user = FirebaseService.instance.auth.currentUser;
  if (user == null) return;
  await NotificationService.instance.saveFcmToken(user.uid);
});

/// Notifier untuk actions scheduling — Dev B pakai ini setelah data anak tersimpan.
///
/// Contoh penggunaan Dev B:
/// ```dart
/// final notifier = ref.read(notificationSchedulerProvider);
/// await notifier.scheduleAllReminders(child: childModel);
/// ```
final notificationSchedulerProvider = Provider<NotificationScheduler>((ref) {
  return NotificationScheduler();
});

/// Helper class yang mengekspose semua scheduling actions.
/// Dibuat class terpisah agar Dev B bisa inject dan test.
class NotificationScheduler {
  final NotificationService _svc = NotificationService.instance;

  /// Jadwalkan semua pengingat untuk satu anak sekaligus:
  /// - Pengingat pengukuran bulanan
  /// - Pengingat semua milestone KPSP yang belum lewat
  Future<void> scheduleAllReminders({
    required String childName,
    required DateTime birthDate,
    List<String> immunizationsDue = const [],
  }) async {
    // 1. Pengingat pengukuran bulanan
    await _svc.scheduleMonthlyReminder(childName: childName);

    // 2. Pengingat milestone KPSP (6, 9, 12, 15, 18, 21, 24 bulan)
    const kpspMilestones = [6, 9, 12, 15, 18, 21, 24];
    for (final ageMonths in kpspMilestones) {
      await _svc.scheduleKpspMilestoneReminder(
        childName: childName,
        birthDate: birthDate,
        ageMonths: ageMonths,
      );
    }
  }

  /// Cancel dan reschedule pengingat (pakai saat pindah anak aktif).
  Future<void> rescheduleForChild({
    required String childName,
    required DateTime birthDate,
  }) async {
    await _svc.cancelAll();
    await scheduleAllReminders(childName: childName, birthDate: birthDate);
  }

  /// Cancel semua notifikasi terjadwal (pakai saat logout).
  Future<void> cancelAll() async {
    await _svc.cancelAll();
  }
}
