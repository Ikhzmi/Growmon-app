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
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/kpsp_engine.dart';
import 'core/utils/zscore_calculator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // 2. Remote Config — fetch parameter RC (maintenance mode, versi minimum, feature flags)
  await RemoteConfigService.instance.initialize();

  // 3. Hive local storage + buka semua boxes
  await Hive.initFlutter();
  await HiveCacheService.initBoxes();

  // 4. WHO Z-Score data → load data.json → cache ke Hive permanen
  await ZScoreCalculator.instance.initialize();

  // 5. KPSP data → load pertanyaan KPSP dari data.json → cache ke Hive permanen
  await KpspEngine.instance.initialize();

  // 6. Locale Indonesia untuk format tanggal
  await initializeDateFormatting('id_ID', null);

  // 7. Timezone data (diperlukan oleh NotificationService untuk scheduled notifications)
  tz.initializeTimeZones();

  // 8. Notification service — FCM + local notifications
  await NotificationService.instance.initialize();

  runApp(const ProviderScope(child: GrowmonApp()));
}

class GrowmonApp extends ConsumerWidget {
  const GrowmonApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'Growmon',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      // Router akan dikonfigurasi Dev B dengan go_router
      home: const _SplashPlaceholder(),
    );
  }
}

/// Placeholder sementara — akan diganti Dev B dengan GoRouter + splash screen asli
class _SplashPlaceholder extends StatelessWidget {
  const _SplashPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: AppColors.primary),
            SizedBox(height: 16),
            Text(
              'Growmon',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
