import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/cache/hive_cache_service.dart';
import 'core/firebase/firebase_options.dart';
import 'core/router/app_router.dart';
import 'core/router/url_strategy_noop.dart'
    if (dart.library.js_util) 'core/router/url_strategy_web.dart';
import 'core/theme/app_theme.dart';
import 'core/sync/sync_engine.dart';

Future<void> main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();

    configureUrl();

    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await FirebaseAuth.instance.setLanguageCode('id');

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
    // Inisialisasi listener SyncEngine saat aplikasi dimulai
    ref.watch(syncOnConnectProvider);

    return MaterialApp.router(
      title: 'Growmon — Pemantauan Tumbuh Kembang Anak',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: appRouter,
    );
  }
}

