import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../constants/route_names.dart';
import 'app_launcher_stub.dart' if (dart.library.html) 'app_launcher_web.dart';

/// Membuka aplikasi Growmon di HP via deep link custom scheme / Android Intent,
/// atau fallback ke halaman login jika dibuka di dalam aplikasi mobile native.
Future<void> openMobileAppOrWebLogin(
  BuildContext context, {
  String path = '',
}) async {
  if (kIsWeb) {
    // Di browser web (HP): Luncurkan Android Intent / Scheme untuk membuka aplikasi yang terinstall
    launchNativeAppFromWeb(path);
  } else {
    // Di aplikasi native mobile: Kembali ke halaman login
    if (context.mounted) {
      context.go(Routes.login);
    }
  }
}
