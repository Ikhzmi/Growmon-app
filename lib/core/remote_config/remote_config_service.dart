import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Key constants untuk semua parameter Firebase Remote Config
/// Sesuai konfigurasi Firebase Console Growmon
class RCKeys {
  RCKeys._();

  static const String minVersionAndroid = 'min_version_android';
  static const String appUpdateUrl = 'app_update_url';
  static const String featureKpspEnabled = 'feature_kpsp_enabled';
  static const String featureAdminExport = 'feature_admin_export_enabled';
  static const String reminderIntervalDays = 'reminder_interval_days';
  static const String reminderNotifTitle = 'reminder_notif_title';
  static const String reminderNotifBody = 'reminder_notif_body';
  static const String welcomeBannerText = 'welcome_banner_text';
  static const String maintenanceMode = 'maintenance_mode';
  static const String maintenanceMessage = 'maintenance_message';
  static const String maxPhotoSizeMb = 'max_photo_size_mb';
}

/// Default values — fallback offline / sebelum fetch RC
const Map<String, dynamic> _rcDefaults = {
  RCKeys.minVersionAndroid: '1.0.0',
  RCKeys.appUpdateUrl: 'https://growmon-app.web.app',
  RCKeys.featureKpspEnabled: true,
  RCKeys.featureAdminExport: true,
  RCKeys.reminderIntervalDays: 30,
  RCKeys.reminderNotifTitle: 'Waktunya Pantau Si Kecil! 👶',
  RCKeys.reminderNotifBody: 'Catat tumbuh kembang anak bulan ini di Growmon.',
  RCKeys.welcomeBannerText: '',
  RCKeys.maintenanceMode: false,
  RCKeys.maintenanceMessage: 'Growmon sedang dalam pemeliharaan. Mohon tunggu.',
  RCKeys.maxPhotoSizeMb: 5.0,
};

/// Service wrapper untuk Firebase Remote Config
/// Fetch dilakukan saat app launch dengan cache 1 jam
class RemoteConfigService {
  RemoteConfigService._();

  static RemoteConfigService? _instance;
  static RemoteConfigService get instance =>
      _instance ??= RemoteConfigService._();

  late FirebaseRemoteConfig _rc;
  bool _initialized = false;

  /// Inisialisasi RC — panggil di main() setelah Firebase.initializeApp()
  Future<void> initialize() async {
    if (_initialized) return;
    _rc = FirebaseRemoteConfig.instance;

    await _rc.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 10),
        minimumFetchInterval: const Duration(hours: 1),
      ),
    );

    await _rc.setDefaults(_rcDefaults);

    try {
      await _rc.fetchAndActivate().timeout(const Duration(milliseconds: 1200));
    } catch (_) {
    }
    _initialized = true;
  }

  // ─── String getters ─────────────────────────────────────────

  /// Versi minimum Android yang diizinkan (contoh: "1.2.0")
  String get minVersionAndroid => _rc.getString(RCKeys.minVersionAndroid);

  /// URL untuk memperbarui aplikasi
  String get appUpdateUrl => _rc.getString(RCKeys.appUpdateUrl);

  /// Judul notifikasi reminder pengukuran
  String get reminderNotifTitle => _rc.getString(RCKeys.reminderNotifTitle);

  /// Body notifikasi reminder pengukuran
  String get reminderNotifBody => _rc.getString(RCKeys.reminderNotifBody);

  /// Teks banner sambutan di home (kosong = tidak tampil)
  String get welcomeBannerText => _rc.getString(RCKeys.welcomeBannerText);

  /// Pesan maintenance mode
  String get maintenanceMessage => _rc.getString(RCKeys.maintenanceMessage);

  // ─── Boolean getters ────────────────────────────────────────

  /// Apakah fitur KPSP aktif?
  bool get isKpspEnabled => _rc.getBool(RCKeys.featureKpspEnabled);

  /// Apakah fitur export PDF/Excel di admin aktif?
  bool get isAdminExportEnabled => _rc.getBool(RCKeys.featureAdminExport);

  /// Apakah app sedang dalam mode maintenance?
  bool get isMaintenanceMode => _rc.getBool(RCKeys.maintenanceMode);

  // ─── Number getters ─────────────────────────────────────────

  /// Interval pengingat pengukuran dalam hari
  int get reminderIntervalDays => _rc.getInt(RCKeys.reminderIntervalDays);

  /// Ukuran maksimum foto upload (MB)
  double get maxPhotoSizeMb => _rc.getDouble(RCKeys.maxPhotoSizeMb);

  // ─── Feature flag helper ─────────────────────────────────────

  /// Apakah banner sambutan perlu ditampilkan?
  bool get hasWelcomeBanner => welcomeBannerText.isNotEmpty;
}

// ─── Riverpod Providers ──────────────────────────────────────

/// Provider akses RemoteConfigService — gunakan di widget untuk feature flags
final remoteConfigProvider = Provider<RemoteConfigService>((ref) {
  return RemoteConfigService.instance;
});

/// Apakah maintenance mode aktif? Dev B: listen ini untuk tampilkan maintenance screen
final maintenanceModeProvider = Provider<bool>((ref) {
  return ref.watch(remoteConfigProvider).isMaintenanceMode;
});

/// Apakah fitur KPSP aktif? Dev B: gunakan untuk hide/show menu KPSP
final kpspEnabledProvider = Provider<bool>((ref) {
  return ref.watch(remoteConfigProvider).isKpspEnabled;
});
