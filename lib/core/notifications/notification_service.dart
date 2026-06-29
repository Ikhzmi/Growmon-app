import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:timezone/timezone.dart' as tz;

import '../remote_config/remote_config_service.dart';
import '../cache/cache_keys.dart';

/// Status izin notifikasi saat ini.
enum NotificationPermissionStatus {
  /// User belum pernah diminta izin (first launch atau reset).
  notDetermined,
  /// Permission granted (authorized atau provisional).
  granted,
  /// Permission ditolak (bisa minta ulang).
  denied,
  /// Permission permanently denied — harus ke pengaturan aplikasi.
  permanentlyDenied,
}

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    final notification = message.notification;
    if (notification == null) return;
    await NotificationService.instance.showLocalNotification(
      title: notification.title ?? '',
      body: notification.body ?? '',
    );
  } catch (_) {}
}

/// Top-level handler untuk menyimpan notifikasi terjadwal ke histori
/// saat notifikasi diterima di background (dipanggil OS saat app tidak aktif)
@pragma('vm:entry-point')
void _onBackgroundNotificationResponse(NotificationResponse response) {
  final payload = response.payload;
  if (payload == null) return;
  try {
    final data = jsonDecode(payload) as Map<String, dynamic>;
    final title = data['title'] as String? ?? '';
    final body = data['body'] as String? ?? '';
    final category = data['category'] as String? ?? 'Milestone';
    if (title.isEmpty) return;
    NotificationService.instance.saveNotification(
      title: title,
      body: body,
      category: category,
    );
  } catch (_) {}
}

class NotificationService {
  NotificationService._();

  static NotificationService? _instance;
  static NotificationService get instance =>
      _instance ??= NotificationService._();

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotif =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  bool _isRequestingPermission = false;

  static Function(String?)? onNotificationTapped;

  static const AndroidNotificationChannel _mainChannel =
      AndroidNotificationChannel(
        'growmon_main',
        'Growmon Notifikasi',
        description: 'Pengingat pengukuran tumbuh kembang anak',
        importance: Importance.high,
      );

  static const AndroidNotificationChannel _achievementChannel =
      AndroidNotificationChannel(
        'growmon_achievement',
        'Pencapaian Si Kecil',
        description: 'Notifikasi pencapaian dan kabar baik dari Growmon',
        importance: Importance.high,
      );

  static const AndroidNotificationChannel _tipsChannel =
      AndroidNotificationChannel(
        'growmon_tips',
        'Tips & Gizi',
        description: 'Tips nutrisi dan tumbuh kembang untuk Si Kecil',
        importance: Importance.high,
      );

  Future<void> initialize() async {
    if (_initialized) return;

    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    final androidImpl =
        _localNotif
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
    await androidImpl?.createNotificationChannel(_mainChannel);
    await androidImpl?.createNotificationChannel(_achievementChannel);
    await androidImpl?.createNotificationChannel(_tipsChannel);

    const initSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/launcher_icon'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );
    await _localNotif.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Saat notifikasi di-tap atau terpicu saat app aktif → simpan ke histori
        final payload = response.payload;
        if (payload != null) {
          _saveFromPayload(payload);
        }
        onNotificationTapped?.call(payload);
      },
      onDidReceiveBackgroundNotificationResponse: _onBackgroundNotificationResponse,
    );

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      final notification = message.notification;
      if (notification == null) return;

      showLocalNotification(
        title: notification.title ?? '',
        body: notification.body ?? '',
      );
    });

    await _fcm.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    _initialized = true;
  }

  Future<bool> requestPermission() async {
    // Guard against concurrent permission requests which cause
    // FirebaseException "A request for permissions is already running"
    if (_isRequestingPermission) return false;
    _isRequestingPermission = true;

    try {
      final settings = await _fcm.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      // Request Android 13+ local notifications permission
      final androidImplementation =
          _localNotif
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >();
      if (androidImplementation != null) {
        await androidImplementation.requestNotificationsPermission();
      }

      // Request iOS local notifications permission
      final iosImplementation =
          _localNotif
              .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin
              >();
      if (iosImplementation != null) {
        await iosImplementation.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
      }

      return settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;
    } finally {
      _isRequestingPermission = false;
    }
  }

  /// Cek status izin notifikasi saat ini TANPA menampilkan dialog sistem.
  Future<NotificationPermissionStatus> checkPermission() async {
    final settings = await _fcm.getNotificationSettings();

    bool androidEnabled = true;
    final androidImpl = _localNotif.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidImpl != null) {
      final result = await androidImpl.areNotificationsEnabled();
      androidEnabled = result ?? true;
    }

    switch (settings.authorizationStatus) {
      case AuthorizationStatus.authorized:
      case AuthorizationStatus.provisional:
        return androidEnabled
            ? NotificationPermissionStatus.granted
            : NotificationPermissionStatus.denied;

      case AuthorizationStatus.denied:
        // Untuk Android, deteksi permanent denial butuh extra logic.
        // Sementara, kita anggap "denied" biasa — banner akan show tombol "Aktifkan" untuk retry.
        // Banner settings hanya muncul kalau user sudah pernah berinteraksi dengan sistem dan
        // permission_handler mengkonfirmasi permanentlyDenied.
        try {
          // Hanya anggap permanentlyDenied jika permission_handler juga mengkonfirmasi
          // dan notifikasi Android secara eksplisit nonaktif
          final handlerStatus = await ph.Permission.notification.status;
          if (handlerStatus.isPermanentlyDenied && !androidEnabled) {
            return NotificationPermissionStatus.permanentlyDenied;
          }
        } catch (_) {}
        return NotificationPermissionStatus.denied;

      case AuthorizationStatus.notDetermined:
        return NotificationPermissionStatus.notDetermined;
    }
  }

  /// Buka halaman pengaturan aplikasi agar user bisa mengaktifkan notifikasi
  /// secara manual (untuk kasus permanently denied).
  Future<void> openAppSettings() async {
    await ph.openAppSettings();
  }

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

      _fcm.onTokenRefresh.listen((newToken) async {
        await _updateTokenInFirestore(uid, newToken);
      });
    } catch (e) {}
  }

  Future<void> _updateTokenInFirestore(String uid, String token) async {
    await FirebaseFirestore.instance.collection('users').doc(uid).update({
      'fcmToken': token,
      'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Tampilkan notifikasi lokal segera (tidak terjadwal).
  /// Menggunakan channel berbeda berdasarkan kategori:
  /// - Pencapaian → growmon_achievement
  /// - Tips Gizi → growmon_tips
  /// - Milestone / default → growmon_main
  Future<void> showLocalNotification({
    required String title,
    required String body,
    int id = 0,
    String? category,
  }) async {
    final resolvedCategory = category ?? _inferCategory(title, body);
    await saveNotification(
      title: title,
      body: body,
      category: resolvedCategory,
      scheduledAt: DateTime.now(),
    );

    final androidChannel = switch (resolvedCategory) {
      'Pencapaian' => _achievementChannel,
      'Tips Gizi' => _tipsChannel,
      _ => _mainChannel,
    };

    await _localNotif.show(
      id,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          androidChannel.id,
          androidChannel.name,
          channelDescription: androidChannel.description,
          // Selalu paksa high importance agar muncul sebagai heads-up
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
    );
  }

  /// Jadwalkan pengingat pengukuran bulanan.
  /// Interval dari RemoteConfig (`reminderIntervalDays`).
  Future<void> scheduleMonthlyReminder({required String childName}) async {
    final intervalDays = RemoteConfigService.instance.reminderIntervalDays;
    final title = RemoteConfigService.instance.reminderNotifTitle;
    final body = RemoteConfigService.instance.reminderNotifBody;

    final scheduledDate = DateTime.now().add(Duration(days: intervalDays));
    final resolvedBody = body.replaceAll('{childName}', childName);

    // Simpan sebagai log sekarang (timestamp = sekarang)
    await saveNotification(
      title: title,
      body: resolvedBody,
      category: 'Milestone',
      scheduledAt: DateTime.now(),
    );

    await _localNotif.zonedSchedule(
      _NotifIds.monthlyReminder,
      title,
      resolvedBody,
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
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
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

    final title = 'Siapkan Diri untuk Imunisasi Besok ya, Bunda! 💉';
    final body = 'Halo Bunda, besok saatnya si kecil mendapatkan imunisasi $vaccineName. Jangan lupa siapkan buku KIA dan jaga kesehatan si kecil hari ini ya. Semoga sehat selalu! ❤️';
    final payload = jsonEncode({'title': title, 'body': body, 'category': 'Milestone'});

    await _localNotif.zonedSchedule(
      _NotifIds.immunizationReminder,
      title,
      body,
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
      payload: payload,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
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
    final now = DateTime.now();
    final milestoneDate = DateTime(
      birthDate.year,
      birthDate.month + ageMonths,
      birthDate.day,
      8, 0, 0,
    );
    if (milestoneDate.isBefore(now)) return;

    final title = 'Yuk Evaluasi Perkembangan Si Kecil! 🧠';
    final body = 'Halo Bunda! Wah, tidak terasa si kecil $childName kini sudah berusia $ageMonths bulan. Yuk, luangkan waktu sebentar untuk mengisi kuesioner KPSP di Growmon guna memantau milestone perkembangannya! 🥰';
    final payload = jsonEncode({'title': title, 'body': body, 'category': 'Milestone'});

    await _localNotif.zonedSchedule(
      _NotifIds.kpspReminder + ageMonths,
      title,
      body,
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
      payload: payload,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// Jadwalkan pengingat ulang tahun anak.
  Future<void> scheduleBirthdayReminder({
    required String childId,
    required String childName,
    required DateTime birthDate,
  }) async {
    final now = DateTime.now();
    var nextBirthday = DateTime(now.year, birthDate.month, birthDate.day);
    var scheduledDate = DateTime(nextBirthday.year, nextBirthday.month, nextBirthday.day, 8, 0, 0);

    if (scheduledDate.isBefore(now)) {
      nextBirthday = DateTime(now.year + 1, birthDate.month, birthDate.day);
      scheduledDate = DateTime(nextBirthday.year, nextBirthday.month, nextBirthday.day, 8, 0, 0);
    }

    final title = 'Selamat Hari Lahir, Si Kecil $childName! 🎉';
    final body = 'Selamat ulang tahun untuk si kecil $childName tersayang! ❤️ Semoga tumbuh sehat dan ceria selalu ya, Bunda. Yuk, luangkan waktu sejenak untuk menginput data tinggi dan berat badan terbarunya hari ini.';
    final payload = jsonEncode({'title': title, 'body': body, 'category': 'Milestone'});

    final id = _NotifIds.birthdayReminder + (childId.hashCode % 1000).abs();
    await _localNotif.zonedSchedule(
      id,
      title,
      body,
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
      payload: payload,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  DateTime _clampToValidDate(int year, int month, int day, int hour) {
    // Find the last day of target month
    final lastDay = DateTime(year, month + 1, 0).day;
    final clampedDay = day > lastDay ? lastDay : day;
    return DateTime(year, month, clampedDay, hour, 0, 0);
  }

  DateTime _calculateNextAnniversary(DateTime birthDate, DateTime now, int monthsToAdd) {
    int targetMonth = birthDate.month + monthsToAdd;
    int targetYear = birthDate.year;
    return _clampToValidDate(targetYear, targetMonth, birthDate.day, 8);
  }

  /// Jadwalkan pengingat berkala bulanan pada tanggal lahir anak (untuk 12 bulan ke depan).
  Future<void> scheduleMonthlyAnniversaryReminders({
    required String childId,
    required String childName,
    required DateTime birthDate,
  }) async {
    final now = DateTime.now();
    
    for (int i = 1; i <= 12; i++) {
      var targetDate = _calculateNextAnniversary(birthDate, now, i);
      int j = i;
      while (targetDate.isBefore(now)) {
        j += 12;
        targetDate = _calculateNextAnniversary(birthDate, now, j);
      }

      final id = _NotifIds.monthlyReminder + i;
      final title = 'Waktunya Pantau Tumbuh Kembang Si Kecil! 📈';
      final body = 'Halo Bunda! Hari ini si kecil $childName bertambah satu bulan lagi usianya. Yuk, mari kita ukur dan input tinggi serta berat badannya di Growmon agar tumbuh kembangnya selalu terpantau dengan baik! ✨';
      final payload = jsonEncode({'title': title, 'body': body, 'category': 'Milestone'});

      await _localNotif.zonedSchedule(
        id,
        title,
        body,
        _toTZDateTime(targetDate),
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
        payload: payload,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
  }

  /// Cancel semua notifikasi terjadwal (misal saat logout / ganti anak).
  Future<void> cancelAll() async {
    await _localNotif.cancelAll();
  }

  /// Cancel notifikasi spesifik by id.
  Future<void> cancel(int id) async {
    await _localNotif.cancel(id);
  }

  /// Konversi DateTime ke TZDateTime zona WIB (Asia/Jakarta)
  tz.TZDateTime _toTZDateTime(DateTime dt) {
    final location = tz.getLocation('Asia/Jakarta');
    return tz.TZDateTime.from(dt, location);
  }

  /// Simpan notifikasi dari payload JSON (dipanggil saat notifikasi terpicu/di-tap)
  static void _saveFromPayload(String payload) {
    try {
      final data = jsonDecode(payload) as Map<String, dynamic>;
      final title = data['title'] as String? ?? '';
      final body = data['body'] as String? ?? '';
      final category = data['category'] as String? ?? 'Milestone';
      if (title.isEmpty) return;
      NotificationService.instance.saveNotification(
        title: title,
        body: body,
        category: category,
      );
    } catch (_) {}
  }

  // Key dinamis per user — isolasi notif antar akun
  static String get _notifBoxKey {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return uid != null ? 'notif_list_v2_$uid' : 'notif_list_v2';
  }

  /// Baca list notifikasi langsung dari Hive box.
  static List<Map<String, dynamic>> _readFromBox() {
    try {
      final box = Hive.box(CacheKeys.boxNotifications);
      final raw = box.get(_notifBoxKey);
      if (raw == null) return [];
      final decoded = jsonDecode(raw as String) as List<dynamic>;
      return decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) {
      return [];
    }
  }

  /// Tulis list notifikasi langsung ke Hive box.
  static Future<void> _writeToBox(List<Map<String, dynamic>> list) async {
    final box = Hive.box(CacheKeys.boxNotifications);
    await box.put(_notifBoxKey, jsonEncode(list));
  }

  /// Simpan notifikasi ke local Hive box
  Future<void> saveNotification({
    required String title,
    required String body,
    required String category,
    DateTime? scheduledAt,
  }) async {
    try {
      final list = _readFromBox();

      final targetTime = scheduledAt ?? DateTime.now();
      final newTimestamp = targetTime.toIso8601String();

      // Cek duplikasi: title + body sama dalam window 60 menit
      final newTimeMs = targetTime.millisecondsSinceEpoch;
      final isDuplicate = list.any((n) {
        if (n['title'] == title && n['body'] == body) {
          final t = n['timestamp'] as String?;
          if (t != null) {
            final existingTs = DateTime.tryParse(t);
            if (existingTs != null) {
              final diffMs = (newTimeMs - existingTs.millisecondsSinceEpoch).abs();
              if (diffMs ~/ 60000 < 60) return true;
            }
          }
        }
        return false;
      });
      if (isDuplicate) return;

      list.insert(0, {
        'id': '${DateTime.now().millisecondsSinceEpoch}_${list.length}',
        'title': title,
        'body': body,
        'category': category,
        'timestamp': newTimestamp,
        'isRead': false,
      });

      // Simpan maksimal 50 notifikasi 
      if (list.length > 50) list.removeRange(50, list.length);

      await _writeToBox(list);
    } catch (e, st) {
      // Log error agar bisa dideteksi saat debugging
      debugPrint('[NotificationService.saveNotification] ERROR: $e\n$st');
    }
  }

  String _inferCategory(String title, String body) {
    final t = title.toLowerCase();
    final b = body.toLowerCase();
    if (t.contains('luar biasa') || t.contains('kemajuan') || t.contains('hebat') || b.contains('kemajuan')) {
      return 'Pencapaian';
    }
    if (t.contains('tips') || t.contains('mpasi') || t.contains('nutrisi') || t.contains('gizi') || b.contains('mpasi') || b.contains('nutrisi') || b.contains('menu')) {
      return 'Tips Gizi';
    }
    return 'Milestone'; // Default category
  }
}

class _NotifIds {
  static const int monthlyReminder = 1000;
  static const int immunizationReminder = 2000;
  static const int kpspReminder = 3000;
  static const int birthdayReminder = 4000;
}
