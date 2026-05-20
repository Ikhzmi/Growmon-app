// File ini di-generate berdasarkan google-services.json dari Firebase Console
// Project: growmon-app | Package: com.growmon.app
// JANGAN edit manual — jika update Firebase project, jalankan: flutterfire configure

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => android,
      TargetPlatform.iOS =>
        throw UnsupportedError(
          'iOS belum dikonfigurasi. Tambahkan GoogleService-Info.plist dan jalankan flutterfire configure.',
        ),
      _ =>
        throw UnsupportedError(
          'Platform tidak didukung: $defaultTargetPlatform',
        ),
    };
  }

  /// Konfigurasi Web — dari Firebase Console (growmon-app)
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyA-VOOVtmC3FjAopZnyzwEaE2kR5vfDlB4',
    appId: '1:724207295483:android:b025899b87a6b7df0bc95e',
    messagingSenderId: '724207295483',
    projectId: 'growmon-app',
    authDomain: 'growmon-app.firebaseapp.com',
    storageBucket: 'growmon-app.firebasestorage.app',
  );

  /// Konfigurasi Android — dari google-services.json (com.growmon.app)
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyA-VOOVtmC3FjAopZnyzwEaE2kR5vfDlB4',
    appId: '1:724207295483:android:b025899b87a6b7df0bc95e',
    messagingSenderId: '724207295483',
    projectId: 'growmon-app',
    storageBucket: 'growmon-app.firebasestorage.app',
  );
}
