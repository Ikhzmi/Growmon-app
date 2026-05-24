import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/remote_config/app_version_service.dart';

/// Status versi aplikasi terhadap minimum dari Remote Config
///
///
final appVersionStatusProvider = FutureProvider<VersionStatus>((ref) async {
  return AppVersionService.instance.checkVersion();
});

/// Versi app saat ini (dari PackageInfo) — opsional untuk ditampilkan di halaman About
final currentAppVersionProvider = FutureProvider<String>((ref) async {
  return AppVersionService.instance.getCurrentVersion();
});
