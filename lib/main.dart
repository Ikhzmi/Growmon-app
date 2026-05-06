import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:timezone/data/latest.dart' as tz;

import 'core/cache/hive_cache_service.dart';
import 'core/firebase/firebase_options.dart';
import 'core/notifications/notification_service.dart';
import 'core/remote_config/remote_config_service.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/kpsp_engine.dart';
import 'core/utils/zscore_calculator.dart';
import 'core/utils/dev_time_manager.dart';

Future<void> main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();

    // Firebase
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // Remote Config — fetch parameter RC (maintenance mode, versi minimum, feature flags)
    await RemoteConfigService.instance.initialize();

    // Hive local storage + buka semua boxes
    await Hive.initFlutter();
    await HiveCacheService.initBoxes();

    // WHO Z-Score data → load data.json → cache ke Hive permanen
    await ZScoreCalculator.instance.initialize();

    // KPSP data → load pertanyaan KPSP dari data.json → cache ke Hive permanen
    await KpspEngine.instance.initialize();

    // Locale Indonesia untuk format tanggal
    await initializeDateFormatting('id_ID', null);

    // Timezone data (diperlukan oleh NotificationService untuk scheduled notifications)
    tz.initializeTimeZones();

    // Notification service — FCM + local notifications
    await NotificationService.instance.initialize();

    // Developer Time Manager — untuk testing dengan waktu custom
    await DevTimeManager.instance.initialize();

    runApp(const ProviderScope(child: GrowmonApp()));
  } catch (e, stackTrace) {
    runApp(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Terjadi Kesalahan saat inisialisasi:\n$e\n\n$stackTrace',
                style: const TextStyle(color: Colors.red),
                textDirection: TextDirection.ltr,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class GrowmonApp extends ConsumerWidget {
  const GrowmonApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Growmon — Pemantauan Tumbuh Kembang Anak',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: appRouter,
    );
  }
}
