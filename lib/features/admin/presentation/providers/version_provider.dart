import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/remote_config/app_version_service.dart';

/// Status versi aplikasi terhadap minimum dari Remote Config
/// ✅ Siap Sprint 5
///
/// Dev B: watch ini di root widget (MaterialApp wrapper / SplashScreen):
///
/// ```dart
/// final statusAsync = ref.watch(appVersionStatusProvider);
/// statusAsync.when(
///   data: (status) {
///     if (status == VersionStatus.updateRequired) {
///       // Tampilkan dialog force update (tidak bisa dismiss)
///       _showForceUpdateDialog(context);
///     }
///   },
///   loading: () => ...,
///   error: (_, __) => ..., // anggap ok jika gagal → jangan block user
/// );
/// ```
final appVersionStatusProvider = FutureProvider<VersionStatus>((ref) async {
  return AppVersionService.instance.checkVersion();
});

/// Versi app saat ini (dari PackageInfo) — opsional untuk ditampilkan di halaman About
final currentAppVersionProvider = FutureProvider<String>((ref) async {
  return AppVersionService.instance.getCurrentVersion();
});
