import 'package:package_info_plus/package_info_plus.dart';
import 'remote_config_service.dart';

/// Hasil cek versi aplikasi
enum VersionStatus {
  upToDate,
  updateRequired,
}

/// Service cek versi client vs Remote Config min_version_android
/// Sesuai plan_devA.md — Sprint 5: Version Control Client
class AppVersionService {
  AppVersionService._();

  static AppVersionService? _instance;
  static AppVersionService get instance => _instance ??= AppVersionService._();

  /// Ambil versi app saat ini dari PackageInfo
  Future<String> getCurrentVersion() async {
    final info = await PackageInfo.fromPlatform();
    return info.version;
  }

  /// Cek apakah versi saat ini memenuhi minimum dari Remote Config
  Future<VersionStatus> checkVersion() async {
    try {
      final rc = RemoteConfigService.instance;
      final minVersion = rc.minVersionAndroid;
      final currentVersion = await getCurrentVersion();

      if (_isVersionLower(currentVersion, minVersion)) {
        return VersionStatus.updateRequired;
      }
      return VersionStatus.upToDate;
    } catch (_) {
      return VersionStatus.upToDate;
    }
  }

  /// Bandingkan dua versi semver (major.minor.patch)
  /// Returns true jika [version] lebih rendah dari [minimum]
  bool _isVersionLower(String version, String minimum) {
    final v = _parseSemver(version);
    final m = _parseSemver(minimum);
    if (v == null || m == null) return false;

    for (var i = 0; i < 3; i++) {
      if (v[i] < m[i]) return true;
      if (v[i] > m[i]) return false;
    }
    return false;
  }

  List<int>? _parseSemver(String version) {
    final parts = version.split('.');
    if (parts.length < 3) return null;
    try {
      return [
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2].split('+').first),
      ];
    } catch (_) {
      return null;
    }
  }
}
