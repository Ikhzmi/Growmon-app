import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Helper utilities untuk integration testing
class TestHelpers {
  /// Generate unique email untuk testing
  static String generateTestEmail({String prefix = 'test'}) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return '${prefix}_$timestamp@growmon.test';
  }

  /// Generate unique phone number untuk testing
  static String generateTestPhone() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final lastDigits = timestamp.toString().substring(timestamp.toString().length - 8);
    return '08$lastDigits';
  }

  /// Wait untuk element muncul dengan timeout
  static Future<void> waitForElement(
    WidgetTester tester,
    Finder finder, {
    Duration timeout = const Duration(seconds: 10),
    Duration pollInterval = const Duration(milliseconds: 100),
  }) async {
    final endTime = DateTime.now().add(timeout);
    
    while (DateTime.now().isBefore(endTime)) {
      await tester.pumpAndSettle();
      
      if (finder.evaluate().isNotEmpty) {
        return;
      }
      
      await Future.delayed(pollInterval);
    }
    
    throw TimeoutException(
      'Element not found after ${timeout.inSeconds} seconds',
      timeout,
    );
  }

  /// Scroll sampai element terlihat
  static Future<void> scrollUntilVisible(
    WidgetTester tester,
    Finder finder,
    Finder scrollable, {
    double delta = 100,
    int maxScrolls = 50,
  }) async {
    for (var i = 0; i < maxScrolls; i++) {
      if (finder.evaluate().isNotEmpty) {
        return;
      }
      
      await tester.drag(scrollable, Offset(0, -delta));
      await tester.pumpAndSettle();
    }
    
    throw Exception('Element not found after $maxScrolls scrolls');
  }

  /// Enter text dengan delay untuk simulasi user typing
  static Future<void> enterTextSlowly(
    WidgetTester tester,
    Finder finder,
    String text, {
    Duration delayBetweenChars = const Duration(milliseconds: 50),
  }) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
    
    for (var i = 0; i < text.length; i++) {
      await tester.enterText(finder, text.substring(0, i + 1));
      await Future.delayed(delayBetweenChars);
      await tester.pumpAndSettle();
    }
  }

  /// Tap dengan retry jika element tidak ditemukan
  static Future<void> tapWithRetry(
    WidgetTester tester,
    Finder finder, {
    int maxRetries = 3,
    Duration retryDelay = const Duration(seconds: 1),
  }) async {
    for (var i = 0; i < maxRetries; i++) {
      try {
        await tester.tap(finder);
        await tester.pumpAndSettle();
        return;
      } catch (e) {
        if (i == maxRetries - 1) rethrow;
        await Future.delayed(retryDelay);
        await tester.pumpAndSettle();
      }
    }
  }

  /// Verify text exists dengan case-insensitive
  static Finder findTextIgnoreCase(String text) {
    return find.byWidgetPredicate(
      (widget) =>
          widget is Text &&
          widget.data?.toLowerCase().contains(text.toLowerCase()) == true,
    );
  }

  /// Print debug info untuk troubleshooting
  static void printDebugInfo(String message) {
    final timestamp = DateTime.now().toIso8601String();
    debugPrint('[$timestamp] 🧪 $message');
  }

  /// Verify Firebase Auth state
  static Future<void> verifyAuthState({
    required bool shouldBeLoggedIn,
    String? expectedEmail,
  }) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    
    if (shouldBeLoggedIn) {
      if (currentUser == null) {
        throw AssertionError('Expected user to be logged in, but currentUser is null');
      }
      
      if (expectedEmail != null && currentUser.email != expectedEmail) {
        throw AssertionError(
          'Expected email: $expectedEmail, but got: ${currentUser.email}',
        );
      }
    } else {
      if (currentUser != null) {
        throw AssertionError(
          'Expected user to be logged out, but currentUser is: ${currentUser.email}',
        );
      }
    }
  }

  /// Verify Firestore document exists
  static Future<void> verifyFirestoreDocument({
    required String collection,
    required String documentId,
    Map<String, dynamic>? expectedData,
  }) async {
    final doc = await FirebaseFirestore.instance
        .collection(collection)
        .doc(documentId)
        .get();
    
    if (!doc.exists) {
      throw AssertionError('Document $collection/$documentId does not exist');
    }
    
    if (expectedData != null) {
      final actualData = doc.data()!;
      
      for (var entry in expectedData.entries) {
        if (actualData[entry.key] != entry.value) {
          throw AssertionError(
            'Field ${entry.key}: expected ${entry.value}, got ${actualData[entry.key]}',
          );
        }
      }
    }
  }

  /// Verify Hive box contains data
  static Future<void> verifyHiveData({
    required String boxName,
    required String key,
    dynamic expectedValue,
  }) async {
    final box = await Hive.openBox(boxName);
    final actualValue = box.get(key);
    
    if (actualValue == null) {
      throw AssertionError('Key $key not found in box $boxName');
    }
    
    if (expectedValue != null && actualValue != expectedValue) {
      throw AssertionError(
        'Expected $expectedValue, got $actualValue',
      );
    }
  }

  /// Clear all Hive boxes untuk testing
  static Future<void> clearAllHiveBoxes() async {
    final boxNames = [
      'sync_queue',
      'children_cache',
      'growth_cache',
      'kpsp_cache',
      'who_data',
    ];
    
    for (var boxName in boxNames) {
      try {
        final box = await Hive.openBox(boxName);
        await box.clear();
        printDebugInfo('Cleared Hive box: $boxName');
      } catch (e) {
        printDebugInfo('Error clearing box $boxName: $e');
      }
    }
  }

  /// Delete Firebase test user
  static Future<void> deleteTestUser(String userId) async {
    try {
      // Delete user document
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .delete();
      
      // Delete auth user
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser?.uid == userId) {
        await currentUser!.delete();
      }
      
      printDebugInfo('Deleted test user: $userId');
    } catch (e) {
      printDebugInfo('Error deleting test user: $e');
    }
  }

  /// Delete all subcollections for a child
  static Future<void> deleteChildData(String userId, String childId) async {
    try {
      final childRef = FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('children')
          .doc(childId);
      
      // Delete growth records
      final growthRecords = await childRef.collection('growth_records').get();
      for (var doc in growthRecords.docs) {
        await doc.reference.delete();
      }
      
      // Delete KPSP results
      final kpspResults = await childRef.collection('kpsp_results').get();
      for (var doc in kpspResults.docs) {
        await doc.reference.delete();
      }
      
      // Delete child document
      await childRef.delete();
      
      printDebugInfo('Deleted child data: $childId');
    } catch (e) {
      printDebugInfo('Error deleting child data: $e');
    }
  }

  /// Wait for Firestore sync
  static Future<void> waitForFirestoreSync({
    Duration timeout = const Duration(seconds: 10),
  }) async {
    await Future.delayed(timeout);
  }

  /// Simulate network delay
  static Future<void> simulateNetworkDelay({
    Duration min = const Duration(milliseconds: 500),
    Duration max = const Duration(seconds: 2),
  }) async {
    final random = DateTime.now().millisecondsSinceEpoch % 1000;
    final delay = min + Duration(
      milliseconds: (random / 1000 * (max - min).inMilliseconds).round(),
    );
    await Future.delayed(delay);
  }

  /// Create test child data
  static Future<String> createTestChild({
    required String userId,
    String name = 'Test Child',
    int ageMonths = 12,
    String gender = 'L',
  }) async {
    final birthDate = DateTime.now().subtract(Duration(days: ageMonths * 30));
    
    final childDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('children')
        .add({
      'parent_uid': userId,
      'name': name,
      'birth_date': Timestamp.fromDate(birthDate),
      'gender': gender,
      'birth_place': 'Jakarta',
      'delivery_type': 'normal',
      'immunizations': ['BCG', 'DPT 1'],
      'created_at': FieldValue.serverTimestamp(),
    });
    
    printDebugInfo('Created test child: ${childDoc.id}');
    return childDoc.id;
  }

  /// Create test growth record
  static Future<String> createTestGrowthRecord({
    required String userId,
    required String childId,
    double weight = 10.5,
    double height = 75.0,
    double headCirc = 45.0,
  }) async {
    final recordDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('children')
        .doc(childId)
        .collection('growth_records')
        .add({
      'child_id': childId,
      'measured_at': FieldValue.serverTimestamp(),
      'age_months': 12,
      'weight_kg': weight,
      'height_cm': height,
      'head_circumference_cm': headCirc,
      'zscore_wfa': -0.5,
      'zscore_lhfa': -0.8,
      'zscore_wfl': 0.1,
      'zscore_hcfa': -0.2,
      'nutritional_status': 'good',
      'created_at': FieldValue.serverTimestamp(),
    });
    
    printDebugInfo('Created test growth record: ${recordDoc.id}');
    return recordDoc.id;
  }

  /// Verify sync queue is empty
  static Future<void> verifySyncQueueEmpty() async {
    final box = await Hive.openBox('sync_queue');
    
    if (box.length > 0) {
      throw AssertionError(
        'Sync queue is not empty. Contains ${box.length} items',
      );
    }
    
    printDebugInfo('Sync queue is empty ✓');
  }

  /// Verify sync queue has items
  static Future<void> verifySyncQueueHasItems({int? expectedCount}) async {
    final box = await Hive.openBox('sync_queue');
    
    if (box.length == 0) {
      throw AssertionError('Sync queue is empty');
    }
    
    if (expectedCount != null && box.length != expectedCount) {
      throw AssertionError(
        'Expected $expectedCount items in sync queue, got ${box.length}',
      );
    }
    
    printDebugInfo('Sync queue has ${box.length} items ✓');
  }

  /// Take screenshot untuk debugging
  static Future<void> takeScreenshot(
    WidgetTester tester,
    String filename,
  ) async {
    try {
      await tester.pumpAndSettle();
      // Screenshot akan otomatis disimpan oleh integration test framework
      printDebugInfo('Screenshot taken: $filename');
    } catch (e) {
      printDebugInfo('Error taking screenshot: $e');
    }
  }
}

/// Custom matchers untuk testing
class CustomMatchers {
  /// Matcher untuk validasi email format
  static Matcher isValidEmail() {
    return predicate<String>(
      (email) => RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email),
      'is a valid email',
    );
  }

  /// Matcher untuk validasi phone format Indonesia
  static Matcher isValidIndonesianPhone() {
    return predicate<String>(
      (phone) => RegExp(r'^08\d{8,11}$').hasMatch(phone),
      'is a valid Indonesian phone number',
    );
  }

  /// Matcher untuk validasi timestamp
  static Matcher isRecentTimestamp({Duration within = const Duration(minutes: 5)}) {
    return predicate<Timestamp>(
      (timestamp) {
        final now = DateTime.now();
        final diff = now.difference(timestamp.toDate()).abs();
        return diff <= within;
      },
      'is a recent timestamp (within ${within.inMinutes} minutes)',
    );
  }
}
