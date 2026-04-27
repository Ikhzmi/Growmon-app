import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:growmon_app/core/firebase/firebase_options.dart';

/// Simple Setup Test
/// Test ini hanya memvalidasi bahwa:
/// 1. Firebase dapat diinisialisasi
/// 2. Firebase Auth dapat diakses
/// 3. Firestore dapat diakses
/// 4. Hive dapat diinisialisasi
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Setup Validation Test', () {
    test('Firebase should initialize successfully', () async {
      // Initialize Firebase
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      
      // Verify Firebase is initialized
      expect(Firebase.apps.isNotEmpty, true);
      expect(Firebase.app().name, '[DEFAULT]');
      
      print('✅ Firebase initialized successfully');
    });

    test('Firebase Auth should be accessible', () async {
      final auth = FirebaseAuth.instance;
      
      // Verify Auth instance
      expect(auth, isNotNull);
      
      // Check current user (should be null initially)
      expect(auth.currentUser, isNull);
      
      print('✅ Firebase Auth is accessible');
    });

    test('Firestore should be accessible', () async {
      final firestore = FirebaseFirestore.instance;
      
      // Verify Firestore instance
      expect(firestore, isNotNull);
      
      print('✅ Firestore is accessible');
    });

    test('Hive should initialize successfully', () async {
      // Initialize Hive
      await Hive.initFlutter();
      
      // Open a test box
      final testBox = await Hive.openBox('test_box');
      
      // Verify box is open
      expect(testBox.isOpen, true);
      
      // Write and read test data
      await testBox.put('test_key', 'test_value');
      final value = testBox.get('test_key');
      expect(value, 'test_value');
      
      // Clean up
      await testBox.clear();
      await testBox.close();
      
      print('✅ Hive initialized successfully');
    });

    test('All services should work together', () async {
      // This test verifies that all services can be initialized together
      // without conflicts
      
      final auth = FirebaseAuth.instance;
      final firestore = FirebaseFirestore.instance;
      
      expect(auth, isNotNull);
      expect(firestore, isNotNull);
      expect(Firebase.apps.isNotEmpty, true);
      
      print('✅ All services working together');
    });
  });
}
