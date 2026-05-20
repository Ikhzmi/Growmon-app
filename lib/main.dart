import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/flutter_web_plugins.dart' show usePathUrlStrategy;
import 'package:hive_flutter/hive_flutter.dart';
import 'core/cache/hive_cache_service.dart';
import 'core/firebase/firebase_options.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();

    // Gunakan path-based URL strategy untuk web (supaya deep links bekerja)
    usePathUrlStrategy();

    // Firebase (Dibutuhkan segera oleh SplashScreen untuk auth)
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await FirebaseAuth.instance.setLanguageCode('id');

    // Hive local storage + buka semua boxes (Dibutuhkan oleh provider awal)
    await Hive.initFlutter();
    await HiveCacheService.initBoxes();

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
