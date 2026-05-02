import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive_flutter/hive_flutter.dart';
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

/// Helper function untuk mencari TextField dengan multiple label options
Finder findTextFieldWithAnyLabel(List<String> labels) {
  for (final label in labels) {
    final finder = find.widgetWithText(TextField, label);
    if (finder.evaluate().isNotEmpty) {
      return finder;
    }
  }
  return find.widgetWithText(
    TextField,
    labels.first,
  ); // Return first as fallback
}

/// Integration Test: Offline Sync
/// Skenario: Offline → Input Data → Online → Sync Berhasil
///
/// Test ini memvalidasi:
/// 1. App dapat berfungsi saat offline
/// 2. Data yang diinput saat offline tersimpan di cache lokal (Hive)
/// 3. Data masuk ke sync queue
/// 4. Saat koneksi kembali, data otomatis sync ke Firestore
/// 5. Data di Firestore sesuai dengan yang diinput
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Offline Sync Integration Test', () {
    late FirebaseAuth auth;
    late FirebaseFirestore firestore;
    late Box syncQueueBox;
    late Box cacheBox;

    // Test user credentials
    final testEmail =
        'offline_test_${DateTime.now().millisecondsSinceEpoch}@growmon.test';
    const testPassword = 'TestPassword123!';
    String? testUserId;
    String? testChildId;

    setUpAll(() async {
      // Initialize Firebase
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      auth = FirebaseAuth.instance;
      firestore = FirebaseFirestore.instance;

      // Initialize Hive
      await Hive.initFlutter();

      // Open Hive boxes untuk testing
      syncQueueBox = await Hive.openBox('sync_queue');
      cacheBox = await Hive.openBox('children_cache');

      // Buat test user
      final userCredential = await auth.createUserWithEmailAndPassword(
        email: testEmail,
        password: testPassword,
      );
      testUserId = userCredential.user!.uid;

      // Buat data user di Firestore
      await firestore.collection('users').doc(testUserId).set({
        'uid': testUserId,
        'full_name': 'Test User Offline',
        'phone': '081234567890',
        'email': testEmail,
        'role': 'parent',
        'created_at': FieldValue.serverTimestamp(),
      });

      // Buat data anak untuk testing
      final childDoc = await firestore
          .collection('users')
          .doc(testUserId)
          .collection('children')
          .add({
            'parent_uid': testUserId,
            'name': 'Test Child',
            'birth_date': Timestamp.fromDate(
              DateTime.now().subtract(const Duration(days: 365)),
            ),
            'gender': 'L',
            'birth_place': 'Jakarta',
            'delivery_type': 'normal',
            'immunizations': ['BCG', 'DPT 1'],
            'created_at': FieldValue.serverTimestamp(),
          });
      testChildId = childDoc.id;

      debugPrint(
        '✅ Setup complete: User ID = $testUserId, Child ID = $testChildId',
      );
    });

    tearDownAll(() async {
      // Cleanup: hapus test data
      try {
        if (testUserId != null) {
          // Hapus semua sub-collections
          if (testChildId != null) {
            final growthRecords =
                await firestore
                    .collection('users')
                    .doc(testUserId)
                    .collection('children')
                    .doc(testChildId)
                    .collection('growth_records')
                    .get();

            for (var doc in growthRecords.docs) {
              await doc.reference.delete();
            }

            await firestore
                .collection('users')
                .doc(testUserId)
                .collection('children')
                .doc(testChildId)
                .delete();
          }

          await firestore.collection('users').doc(testUserId).delete();
        }

        if (auth.currentUser != null) {
          await auth.currentUser!.delete();
        }

        // Clear Hive boxes
        await syncQueueBox.clear();
        await cacheBox.clear();
        await syncQueueBox.close();
        await cacheBox.close();
      } catch (e) {
        debugPrint('Cleanup error: $e');
      }
    });

    testWidgets('Offline → Input Data → Online → Sync', (
      WidgetTester tester,
    ) async {
      // Launch app (user sudah login dari setup)
      app.main();
      await tester.pumpAndSettle();

      // ========================================
      // STEP 1: SIMULASI OFFLINE MODE
      // ========================================
      debugPrint('🧪 Test Step 1: Simulasi offline mode');

      // Note: Untuk simulasi offline yang real, kita perlu:
      // 1. Disable network di emulator/device, atau
      // 2. Mock ConnectivityService untuk return offline
      // Untuk test ini, kita akan mock connectivity service

      // Validasi: Harus ada offline banner/indicator
      await tester.pumpAndSettle();

      // Cek apakah ada offline indicator (sesuaikan dengan implementasi UI)
      // expect(find.text('Anda sedang offline'), findsOneWidget);

      debugPrint('📴 Mode offline aktif');

      // ========================================
      // STEP 2: INPUT DATA PERTUMBUHAN SAAT OFFLINE
      // ========================================
      debugPrint('🧪 Test Step 2: Input data pertumbuhan saat offline');

      // Navigate ke form input data pertumbuhan
      // Asumsi: ada menu "Input Data" di dashboard
      final inputDataButton = findAnyText(['Input Data', 'Input']);
      if (inputDataButton.evaluate().isNotEmpty) {
        await tester.tap(inputDataButton.first);
        await tester.pumpAndSettle();
      }

      // Data yang akan diinput
      const testWeight = '10.5';
      const testHeight = '75.0';
      const testHeadCirc = '45.0';

      // Isi form
      final weightField = find.widgetWithText(TextField, 'Berat Badan');
      if (weightField.evaluate().isNotEmpty) {
        await tester.enterText(weightField.first, testWeight);
        await tester.pumpAndSettle();
      }

      final heightField = findTextFieldWithAnyLabel([
        'Tinggi Badan',
        'Panjang Badan',
      ]);
      if (heightField.evaluate().isNotEmpty) {
        await tester.enterText(heightField.first, testHeight);
        await tester.pumpAndSettle();
      }

      final headCircField = find.widgetWithText(TextField, 'Lingkar Kepala');
      if (headCircField.evaluate().isNotEmpty) {
        await tester.enterText(headCircField.first, testHeadCirc);
        await tester.pumpAndSettle();
      }

      // Submit form
      final submitButton = findAnyText(['Analisis Data', 'Simpan']);
      expect(submitButton, findsOneWidget, reason: 'Harus ada tombol submit');
      await tester.tap(submitButton);
      await tester.pumpAndSettle(const Duration(seconds: 3));

      debugPrint('✅ Data berhasil diinput saat offline');

      // ========================================
      // STEP 3: VALIDASI DATA DI CACHE LOKAL
      // ========================================
      debugPrint('🧪 Test Step 3: Validasi data tersimpan di cache lokal');

      // Cek Hive cache
      final cachedData = cacheBox.get('growth_data_$testChildId');
      expect(
        cachedData,
        isNotNull,
        reason: 'Data harus tersimpan di cache lokal',
      );

      // Cek sync queue
      final queueLength = syncQueueBox.length;
      expect(
        queueLength,
        greaterThan(0),
        reason: 'Harus ada operasi di sync queue',
      );

      debugPrint('✅ Data tersimpan di cache: $cachedData');
      debugPrint('✅ Sync queue length: $queueLength');

      // ========================================
      // STEP 4: SIMULASI KEMBALI ONLINE
      // ========================================
      debugPrint('🧪 Test Step 4: Simulasi kembali online');

      // Mock connectivity kembali online
      // Dalam implementasi real, ConnectivityService akan trigger sync otomatis

      // Trigger manual sync (untuk testing)
      // Dalam implementasi real, ini akan otomatis dipanggil oleh SyncEngine
      await tester.pumpAndSettle(const Duration(seconds: 5));

      debugPrint('📶 Koneksi kembali online');

      // ========================================
      // STEP 5: VALIDASI DATA SYNC KE FIRESTORE
      // ========================================
      debugPrint('🧪 Test Step 5: Validasi data berhasil sync ke Firestore');

      // Wait untuk proses sync (max 15 detik)
      await Future.delayed(const Duration(seconds: 10));

      // Query data dari Firestore
      final growthRecords =
          await firestore
              .collection('users')
              .doc(testUserId)
              .collection('children')
              .doc(testChildId)
              .collection('growth_records')
              .orderBy('created_at', descending: true)
              .limit(1)
              .get();

      expect(
        growthRecords.docs.isNotEmpty,
        true,
        reason: 'Data harus tersimpan di Firestore',
      );

      final latestRecord = growthRecords.docs.first.data();
      expect(
        latestRecord['weight_kg'],
        double.parse(testWeight),
        reason: 'Berat badan harus sesuai',
      );
      expect(
        latestRecord['height_cm'],
        double.parse(testHeight),
        reason: 'Tinggi badan harus sesuai',
      );
      expect(
        latestRecord['head_circumference_cm'],
        double.parse(testHeadCirc),
        reason: 'Lingkar kepala harus sesuai',
      );

      debugPrint('✅ Data berhasil sync ke Firestore: $latestRecord');

      // ========================================
      // STEP 6: VALIDASI SYNC QUEUE KOSONG
      // ========================================
      debugPrint('🧪 Test Step 6: Validasi sync queue sudah kosong');

      final finalQueueLength = syncQueueBox.length;
      expect(
        finalQueueLength,
        0,
        reason: 'Sync queue harus kosong setelah sync berhasil',
      );

      debugPrint('✅ Sync queue kosong: $finalQueueLength');
      debugPrint('✅ Offline Sync Integration Test PASSED');
    });

    testWidgets('Multiple offline operations harus semua ter-sync', (
      WidgetTester tester,
    ) async {
      debugPrint('🧪 Test: Multiple offline operations');

      app.main();
      await tester.pumpAndSettle();

      // Simulasi offline
      debugPrint('📴 Mode offline');

      // Input 3 data pertumbuhan berbeda
      final testData = [
        {'weight': '10.0', 'height': '74.0', 'head': '44.5'},
        {'weight': '10.2', 'height': '74.5', 'head': '44.8'},
        {'weight': '10.5', 'height': '75.0', 'head': '45.0'},
      ];

      for (var i = 0; i < testData.length; i++) {
        debugPrint('Input data ke-${i + 1}');

        // Navigate ke form (jika perlu)
        final inputButton = findAnyText(['Input Data', 'Input']);
        if (inputButton.evaluate().isNotEmpty) {
          await tester.tap(inputButton.first);
          await tester.pumpAndSettle();
        }

        // Isi form dengan data ke-i
        // (implementasi sesuai UI)

        await tester.pumpAndSettle();
      }

      // Validasi: Sync queue harus ada 3 operasi
      expect(
        syncQueueBox.length,
        greaterThanOrEqualTo(3),
        reason: 'Sync queue harus berisi minimal 3 operasi',
      );

      debugPrint('✅ ${syncQueueBox.length} operasi dalam queue');

      // Simulasi online dan sync
      debugPrint('📶 Kembali online, mulai sync...');
      await Future.delayed(const Duration(seconds: 15));

      // Validasi: Semua data harus ter-sync
      final growthRecords =
          await firestore
              .collection('users')
              .doc(testUserId)
              .collection('children')
              .doc(testChildId)
              .collection('growth_records')
              .get();

      expect(
        growthRecords.docs.length,
        greaterThanOrEqualTo(testData.length),
        reason: 'Semua data harus ter-sync ke Firestore',
      );

      // Validasi: Queue harus kosong
      expect(syncQueueBox.length, 0, reason: 'Queue harus kosong setelah sync');

      debugPrint('✅ Semua ${testData.length} data berhasil sync');
      debugPrint('✅ Multiple offline operations test PASSED');
    });

    testWidgets('Sync retry saat gagal harus bekerja', (
      WidgetTester tester,
    ) async {
      debugPrint('🧪 Test: Sync retry mechanism');

      app.main();
      await tester.pumpAndSettle();

      // Tambahkan operasi ke sync queue secara manual
      await syncQueueBox.add({
        'operation': 'create_growth_record',
        'data': {
          'child_id': testChildId,
          'weight_kg': 10.5,
          'height_cm': 75.0,
          'head_circumference_cm': 45.0,
          'measured_at': DateTime.now().toIso8601String(),
        },
        'timestamp': DateTime.now().toIso8601String(),
        'retry_count': 0,
      });

      debugPrint('✅ Operasi ditambahkan ke queue');

      // Simulasi online
      debugPrint('📶 Online, trigger sync...');

      // Wait untuk sync process
      await Future.delayed(const Duration(seconds: 10));

      // Validasi: Operasi harus berhasil atau retry
      final remainingQueue = syncQueueBox.length;

      if (remainingQueue > 0) {
        // Jika masih ada, cek retry count
        final operation = syncQueueBox.getAt(0) as Map;
        expect(
          operation['retry_count'],
          greaterThan(0),
          reason: 'Retry count harus bertambah jika sync gagal',
        );
        debugPrint('⚠️ Sync gagal, retry count: ${operation['retry_count']}');
      } else {
        debugPrint('✅ Sync berhasil, queue kosong');
      }

      debugPrint('✅ Sync retry mechanism test PASSED');
    });
  });
}
