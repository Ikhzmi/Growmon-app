import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:growmon_app/core/firebase/firebase_options.dart';
import 'package:growmon_app/main.dart' as app;

/// Helper function untuk mencari widget dengan multiple text options
Finder findAnyText(List<String> texts) {
  for (final text in texts) {
    final finder = find.text(text);
    if (finder.evaluate().isNotEmpty) {
      return finder;
    }
  }
  return find.text(texts.first); // Return first as fallback
}

/// Integration Test: Auth Flow
/// Skenario: Register → Login → Logout
///
/// Test ini memvalidasi:
/// 1. User dapat register dengan email dan password
/// 2. Data user tersimpan di Firestore
/// 3. User dapat login dengan kredensial yang sama
/// 4. User dapat logout dan state auth berubah
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Auth Flow Integration Test', () {
    late FirebaseAuth auth;
    late FirebaseFirestore firestore;

    // Test credentials - gunakan email unik untuk setiap test run
    final testEmail =
        'test_${DateTime.now().millisecondsSinceEpoch}@growmon.test';
    const testPassword = 'TestPassword123!';
    const testPhone = '081234567890';

    setUpAll(() async {
      // Initialize Firebase untuk testing
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      auth = FirebaseAuth.instance;
      firestore = FirebaseFirestore.instance;

      // Logout jika ada user yang masih login
      if (auth.currentUser != null) {
        await auth.signOut();
      }
    });

    tearDownAll(() async {
      // Cleanup: hapus test user setelah semua test selesai
      try {
        if (auth.currentUser != null) {
          final uid = auth.currentUser!.uid;

          // Hapus data Firestore
          await firestore.collection('users').doc(uid).delete();

          // Hapus user dari Firebase Auth
          await auth.currentUser!.delete();
        }
      } catch (e) {
        debugPrint('Cleanup error: $e');
      }
    });

    testWidgets('Complete Auth Flow: Register → Login → Logout', (
      WidgetTester tester,
    ) async {
      // Launch app
      app.main();
      await tester.pumpAndSettle();

      // ========================================
      // STEP 1: REGISTER
      // ========================================
      debugPrint('🧪 Test Step 1: Register new user');

      // Cari tombol "Mulai Pantau" di welcome screen
      final startButton = find.text('Mulai Pantau');
      expect(
        startButton,
        findsOneWidget,
        reason: 'Welcome screen harus menampilkan tombol Mulai Pantau',
      );
      await tester.tap(startButton);
      await tester.pumpAndSettle();

      // Sekarang di register screen
      expect(
        find.text('Buat Akun Baru'),
        findsOneWidget,
        reason: 'Harus navigate ke register screen',
      );

      // Isi form register
      final emailField = find.widgetWithText(TextField, 'Email').first;
      await tester.enterText(emailField, testEmail);
      await tester.pumpAndSettle();

      final phoneField = find.widgetWithText(TextField, 'No. HP');
      await tester.enterText(phoneField, testPhone);
      await tester.pumpAndSettle();

      final passwordField = find.widgetWithText(TextField, 'Password').first;
      await tester.enterText(passwordField, testPassword);
      await tester.pumpAndSettle();

      final confirmPasswordField = find.widgetWithText(
        TextField,
        'Ulangi Password',
      );
      await tester.enterText(confirmPasswordField, testPassword);
      await tester.pumpAndSettle();

      // Tap tombol Daftar
      final registerButton = find.text('Daftar');
      expect(registerButton, findsOneWidget);
      await tester.tap(registerButton);

      // Wait untuk proses register (max 10 detik)
      await tester.pumpAndSettle(const Duration(seconds: 10));

      // Validasi: User harus sudah login
      expect(
        auth.currentUser,
        isNotNull,
        reason: 'User harus sudah login setelah register',
      );
      expect(
        auth.currentUser!.email,
        testEmail,
        reason: 'Email user harus sesuai',
      );

      // Validasi: Data user harus tersimpan di Firestore
      final userDoc =
          await firestore.collection('users').doc(auth.currentUser!.uid).get();
      expect(
        userDoc.exists,
        true,
        reason: 'Data user harus tersimpan di Firestore',
      );
      expect(
        userDoc.data()?['phone'],
        testPhone,
        reason: 'Nomor HP harus tersimpan',
      );

      debugPrint('✅ Register berhasil: ${auth.currentUser!.email}');

      // ========================================
      // STEP 2: LOGOUT
      // ========================================
      debugPrint('🧪 Test Step 2: Logout');

      // Cari menu/tombol logout (sesuaikan dengan implementasi UI)
      // Asumsi: ada drawer atau profile menu dengan tombol logout
      final logoutButton = findAnyText(['Keluar', 'Logout']);

      if (logoutButton.evaluate().isNotEmpty) {
        await tester.tap(logoutButton);
        await tester.pumpAndSettle();
      } else {
        // Jika tidak ada UI logout, logout secara programmatic
        await auth.signOut();
        await tester.pumpAndSettle();
      }

      // Validasi: User harus sudah logout
      expect(auth.currentUser, isNull, reason: 'User harus sudah logout');

      // Validasi: Harus kembali ke welcome/login screen
      final welcomeOrLoginScreen = findAnyText(['Mulai Pantau', 'Masuk']);
      expect(
        welcomeOrLoginScreen,
        findsOneWidget,
        reason: 'Harus kembali ke welcome atau login screen setelah logout',
      );

      debugPrint('✅ Logout berhasil');

      // ========================================
      // STEP 3: LOGIN KEMBALI
      // ========================================
      debugPrint('🧪 Test Step 3: Login dengan kredensial yang sama');

      // Navigate ke login screen jika belum
      final loginLink = findAnyText(['Sudah punya akun? Masuk', 'Masuk']);
      if (loginLink.evaluate().isNotEmpty) {
        await tester.tap(loginLink.first);
        await tester.pumpAndSettle();
      }

      // Isi form login
      final loginEmailField = find.widgetWithText(TextField, 'Email').first;
      await tester.enterText(loginEmailField, testEmail);
      await tester.pumpAndSettle();

      final loginPasswordField =
          find.widgetWithText(TextField, 'Password').first;
      await tester.enterText(loginPasswordField, testPassword);
      await tester.pumpAndSettle();

      // Tap tombol Masuk
      final loginButton = find.text('Masuk');
      expect(loginButton, findsOneWidget);
      await tester.tap(loginButton);

      // Wait untuk proses login
      await tester.pumpAndSettle(const Duration(seconds: 10));

      // Validasi: User harus sudah login kembali
      expect(
        auth.currentUser,
        isNotNull,
        reason: 'User harus sudah login kembali',
      );
      expect(
        auth.currentUser!.email,
        testEmail,
        reason: 'Email user harus sesuai',
      );

      debugPrint('✅ Login berhasil: ${auth.currentUser!.email}');

      // ========================================
      // STEP 4: FINAL LOGOUT
      // ========================================
      debugPrint('🧪 Test Step 4: Final logout untuk cleanup');

      await auth.signOut();
      await tester.pumpAndSettle();

      expect(
        auth.currentUser,
        isNull,
        reason: 'User harus sudah logout untuk cleanup',
      );

      debugPrint('✅ Auth Flow Integration Test PASSED');
    });

    testWidgets('Register dengan email yang sudah ada harus gagal', (
      WidgetTester tester,
    ) async {
      // Buat user test terlebih dahulu
      final existingEmail =
          'existing_${DateTime.now().millisecondsSinceEpoch}@growmon.test';
      await auth.createUserWithEmailAndPassword(
        email: existingEmail,
        password: testPassword,
      );
      await auth.signOut();

      // Launch app
      app.main();
      await tester.pumpAndSettle();

      // Navigate ke register
      final startButton = find.text('Mulai Pantau');
      await tester.tap(startButton);
      await tester.pumpAndSettle();

      // Coba register dengan email yang sama
      final emailField = find.widgetWithText(TextField, 'Email').first;
      await tester.enterText(emailField, existingEmail);
      await tester.pumpAndSettle();

      final phoneField = find.widgetWithText(TextField, 'No. HP');
      await tester.enterText(phoneField, testPhone);
      await tester.pumpAndSettle();

      final passwordField = find.widgetWithText(TextField, 'Password').first;
      await tester.enterText(passwordField, testPassword);
      await tester.pumpAndSettle();

      final confirmPasswordField = find.widgetWithText(
        TextField,
        'Ulangi Password',
      );
      await tester.enterText(confirmPasswordField, testPassword);
      await tester.pumpAndSettle();

      final registerButton = find.text('Daftar');
      await tester.tap(registerButton);
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Validasi: Harus ada error message
      // Cek apakah ada error message yang muncul
      final errorMessages = [
        'sudah digunakan',
        'already in use',
        'email-already-in-use',
      ];

      bool foundError = false;
      for (final errorMsg in errorMessages) {
        if (find.textContaining(errorMsg).evaluate().isNotEmpty) {
          foundError = true;
          break;
        }
      }

      expect(
        foundError,
        true,
        reason: 'Harus menampilkan error message untuk email yang sudah ada',
      );

      debugPrint('✅ Validasi email duplikat berhasil');
    });

    testWidgets('Login dengan kredensial salah harus gagal', (
      WidgetTester tester,
    ) async {
      app.main();
      await tester.pumpAndSettle();

      // Navigate ke login
      final loginLink = findAnyText(['Sudah punya akun? Masuk', 'Masuk']);
      if (loginLink.evaluate().isNotEmpty) {
        await tester.tap(loginLink.first);
        await tester.pumpAndSettle();
      }

      // Isi dengan kredensial salah
      final emailField = find.widgetWithText(TextField, 'Email').first;
      await tester.enterText(emailField, 'wrong@email.com');
      await tester.pumpAndSettle();

      final passwordField = find.widgetWithText(TextField, 'Password').first;
      await tester.enterText(passwordField, 'wrongpassword');
      await tester.pumpAndSettle();

      final loginButton = find.text('Masuk');
      await tester.tap(loginButton);
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Validasi: Harus ada error message
      final errorMessages = [
        'salah',
        'invalid',
        'tidak ditemukan',
        'wrong',
        'incorrect',
      ];

      bool foundError = false;
      for (final errorMsg in errorMessages) {
        if (find.textContaining(errorMsg).evaluate().isNotEmpty) {
          foundError = true;
          break;
        }
      }

      expect(
        foundError,
        true,
        reason: 'Harus menampilkan error message untuk kredensial salah',
      );

      // Validasi: User tidak boleh login
      expect(
        auth.currentUser,
        isNull,
        reason: 'User tidak boleh login dengan kredensial salah',
      );

      debugPrint('✅ Validasi kredensial salah berhasil');
    });
  });
}
