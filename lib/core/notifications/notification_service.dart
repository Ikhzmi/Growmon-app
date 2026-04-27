import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../remote_config/remote_config_service.dart';

// ─── Background message handler (top-level, wajib) ──────────────────────────
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Tidak perlu inisialisasi ulang Firebase di sini — sudah di-handle oleh plugin
  // Log saja, karena UI tidak aktif
}

/// Singleton service untuk FCM + flutter_local_notifications.
/// Dev B tidak perlu berinteraksi langsung — gunakan [notificationPermissionProvider]
/// dan [fcmTokenProvider] dari `notification_provider.dart`.
class NotificationService {
  NotificationService._();

  static NotificationService? _instance;
  static NotificationService get instance =>
      _instance ??= NotificationService._();

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotif =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  // ─── Android notification channel ─────────────────────────────────────────

  static const AndroidNotificationChannel _mainChannel =
      AndroidNotificationChannel(
        'growmon_main', // id
        'Growmon Notifikasi', // name (tampil di System Settings)
        description: 'Pengingat pengukuran tumbuh kembang anak',
        importance: Importance.high,
      );

  // ─── Initialize ───────────────────────────────────────────────────────────

  /// Panggil di `main()` setelah Firebase.initializeApp().
  Future<void> initialize() async {
    if (_initialized) return;

    // 1. Background handler (wajib top-level function)
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // 2. Setup Android channel
    await _localNotif
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_mainChannel);

    // 3. Init flutter_local_notifications
    const initSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false, // kita request manual
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );
    await _localNotif.initialize(initSettings);

    // 4. Handler saat app FOREGROUND — FCM tidak tampil otomatis, kita tampilkan manual
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      final notification = message.notification;
      if (notification == null) return;

      showLocalNotification(
        title: notification.title ?? '',
        body: notification.body ?? '',
      );
    });

    // 5. Foreground presentation options (iOS)
    await _fcm.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    _initialized = true;
  }

  // ─── Permission ───────────────────────────────────────────────────────────

  /// Request permission notifikasi. Return true jika diizinkan.
  /// Panggil saat onboarding selesai (bukan di splash).
  Future<bool> requestPermission() async {
    final settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    return settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
  }

  // ─── FCM Token ────────────────────────────────────────────────────────────

  /// Ambil FCM token device saat ini.
  Future<String?> getToken() async {
    try {
      return await _fcm.getToken();
    } catch (_) {
      return null;
    }
  }

  /// Simpan FCM token ke Firestore `users/{uid}/fcmToken`
  /// dan listen refresh otomatis.
  Future<void> saveFcmToken(String uid) async {
    try {
      final token = await getToken();
      if (token == null) return;

      await _updateTokenInFirestore(uid, token);

      // Refresh listener — token bisa berubah sewaktu-waktu (uninstall-reinstall, dll)
      _fcm.onTokenRefresh.listen((newToken) async {
        await _updateTokenInFirestore(uid, newToken);
      });
    } catch (e) {
      // Gagal simpan token tidak crash app — retry saat berikutnya
    }
  }

  Future<void> _updateTokenInFirestore(String uid, String token) async {
    await FirebaseFirestore.instance.collection('users').doc(uid).update({
      'fcmToken': token,
      'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ─── Local Notification ───────────────────────────────────────────────────

  /// Tampilkan notifikasi lokal segera (tidak terjadwal).
  Future<void> showLocalNotification({
    required String title,
    required String body,
    int id = 0,
  }) async {
    await _localNotif.show(
      id,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _mainChannel.id,
          _mainChannel.name,
          channelDescription: _mainChannel.description,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
    );
  }

  // ─── Schedulers ───────────────────────────────────────────────────────────

  /// Jadwalkan pengingat pengukuran bulanan.
  /// Interval dari RemoteConfig (`reminderIntervalDays`).
  Future<void> scheduleMonthlyReminder({required String childName}) async {
    final intervalDays = RemoteConfigService.instance.reminderIntervalDays;
    final title = RemoteConfigService.instance.reminderNotifTitle;
    final body = RemoteConfigService.instance.reminderNotifBody;

    final scheduledDate = DateTime.now().add(Duration(days: intervalDays));

    await _localNotif.zonedSchedule(
      _NotifIds.monthlyReminder,
      title,
      body.replaceAll('{childName}', childName),
      _toTZDateTime(scheduledDate),
      NotificationDetails(
        android: AndroidNotificationDetails(
          _mainChannel.id,
          _mainChannel.name,
          channelDescription: _mainChannel.description,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// Jadwalkan pengingat imunisasi H-1 sebelum jadwal.
  Future<void> scheduleImmunizationReminder({
    required String vaccineName,
    required DateTime vaccineDate,
  }) async {
    final reminderDate = vaccineDate.subtract(const Duration(days: 1));
    if (reminderDate.isBefore(DateTime.now())) return;

    await _localNotif.zonedSchedule(
      _NotifIds.immunizationReminder,
      'Pengingat Imunisasi Besok 💉',
      'Jangan lupa imunisasi $vaccineName besok!',
      _toTZDateTime(reminderDate),
      NotificationDetails(
        android: AndroidNotificationDetails(
          _mainChannel.id,
          _mainChannel.name,
          channelDescription: _mainChannel.description,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// Jadwalkan pengingat KPSP saat anak mencapai milestone usia.
  /// [ageMonths]: 6, 9, 12, 15, 18, 21, atau 24.
  Future<void> scheduleKpspMilestoneReminder({
    required String childName,
    required DateTime birthDate,
    required int ageMonths,
  }) async {
    final milestoneDate = DateTime(
      birthDate.year,
      birthDate.month + ageMonths,
      birthDate.day,
    );
    if (milestoneDate.isBefore(DateTime.now())) return;

    await _localNotif.zonedSchedule(
      _NotifIds.kpspReminder + ageMonths, // unik per milestone
      'Waktunya Evaluasi Perkembangan 🧠',
      '$childName sudah $ageMonths bulan! Saatnya isi KPSP di Growmon.',
      _toTZDateTime(milestoneDate),
      NotificationDetails(
        android: AndroidNotificationDetails(
          _mainChannel.id,
          _mainChannel.name,
          channelDescription: _mainChannel.description,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// Cancel semua notifikasi terjadwal (misal saat logout / ganti anak).
  Future<void> cancelAll() async {
    await _localNotif.cancelAll();
  }

  /// Cancel notifikasi spesifik by id.
  Future<void> cancel(int id) async {
    await _localNotif.cancel(id);
  }

  // ─── Helpers ──────────────────────────────────────────────────────────────

  /// Konversi DateTime ke TZDateTime zona WIB (Asia/Jakarta)
  tz.TZDateTime _toTZDateTime(DateTime dt) {
    // flutter_local_notifications v17+ menggunakan timezone package
    // Pastikan `timezone` diinisialisasi di main() via tz.initializeTimeZones()
    final location = tz.getLocation('Asia/Jakarta');
    return tz.TZDateTime.from(dt, location);
  }
}

// ─── Notification ID constants ─────────────────────────────────────────────
class _NotifIds {
  static const int monthlyReminder = 1000;
  static const int immunizationReminder = 2000;
  static const int kpspReminder = 3000; // +ageMonths untuk milestone unik
}
