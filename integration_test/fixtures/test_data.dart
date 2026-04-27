import 'package:cloud_firestore/cloud_firestore.dart';

/// Test data fixtures untuk integration testing
class TestData {
  // ========================================
  // USER DATA
  // ========================================
  
  static Map<String, dynamic> validUserData({
    required String uid,
    required String email,
    String? phone,
  }) {
    return {
      'uid': uid,
      'full_name': 'Test User',
      'phone': phone ?? '081234567890',
      'email': email,
      'age': 28,
      'ethnicity': 'Jawa',
      'education': 'S1',
      'occupation': 'Ibu Rumah Tangga',
      'income_range': 'Rp 1,2 – Rp 3,5 Juta',
      'address': 'Jl. Test No. 123',
      'city': 'Jakarta',
      'province': 'DKI Jakarta',
      'role': 'parent',
      'created_at': FieldValue.serverTimestamp(),
      'updated_at': FieldValue.serverTimestamp(),
    };
  }

  static Map<String, dynamic> adminUserData({
    required String uid,
    required String email,
  }) {
    return {
      ...validUserData(uid: uid, email: email),
      'role': 'admin',
      'full_name': 'Admin Test',
    };
  }

  // ========================================
  // CHILD DATA
  // ========================================
  
  static Map<String, dynamic> validChildData({
    required String parentUid,
    String name = 'Anak Test',
    String gender = 'L',
    int ageMonths = 12,
  }) {
    final birthDate = DateTime.now().subtract(Duration(days: ageMonths * 30));
    
    return {
      'parent_uid': parentUid,
      'name': name,
      'birth_date': Timestamp.fromDate(birthDate),
      'birth_place': 'Jakarta',
      'gender': gender,
      'delivery_type': 'normal',
      'delivery_type_other': null,
      'immunizations': ['BCG', 'DPT 1', 'DPT 2', 'Polio 1', 'Polio 2'],
      'created_at': FieldValue.serverTimestamp(),
    };
  }

  static Map<String, dynamic> childWithCaesarDelivery({
    required String parentUid,
  }) {
    return {
      ...validChildData(parentUid: parentUid),
      'delivery_type': 'caesar',
    };
  }

  static Map<String, dynamic> childWithOtherDelivery({
    required String parentUid,
    String deliveryTypeOther = 'Water Birth',
  }) {
    return {
      ...validChildData(parentUid: parentUid),
      'delivery_type': 'other',
      'delivery_type_other': deliveryTypeOther,
    };
  }

  static Map<String, dynamic> femaleChild({
    required String parentUid,
    int ageMonths = 12,
  }) {
    return {
      ...validChildData(parentUid: parentUid, ageMonths: ageMonths),
      'gender': 'P',
      'name': 'Anak Perempuan Test',
    };
  }

  // ========================================
  // GROWTH RECORD DATA
  // ========================================
  
  static Map<String, dynamic> validGrowthRecord({
    required String childId,
    int ageMonths = 12,
    double weight = 10.5,
    double height = 75.0,
    double headCirc = 45.0,
  }) {
    return {
      'child_id': childId,
      'measured_at': FieldValue.serverTimestamp(),
      'age_months': ageMonths,
      'weight_kg': weight,
      'height_cm': height,
      'head_circumference_cm': headCirc,
      'zscore_wfa': -0.5,
      'zscore_lhfa': -0.8,
      'zscore_wfl': 0.1,
      'zscore_hcfa': -0.2,
      'nutritional_status': 'good',
      'created_at': FieldValue.serverTimestamp(),
    };
  }

  static Map<String, dynamic> underweightGrowthRecord({
    required String childId,
    int ageMonths = 12,
  }) {
    return {
      ...validGrowthRecord(childId: childId, ageMonths: ageMonths),
      'weight_kg': 7.5,
      'zscore_wfa': -2.5,
      'nutritional_status': 'under',
    };
  }

  static Map<String, dynamic> severelyUnderweightGrowthRecord({
    required String childId,
    int ageMonths = 12,
  }) {
    return {
      ...validGrowthRecord(childId: childId, ageMonths: ageMonths),
      'weight_kg': 6.5,
      'zscore_wfa': -3.5,
      'nutritional_status': 'severe',
    };
  }

  static Map<String, dynamic> overweightGrowthRecord({
    required String childId,
    int ageMonths = 12,
  }) {
    return {
      ...validGrowthRecord(childId: childId, ageMonths: ageMonths),
      'weight_kg': 13.0,
      'zscore_wfa': 2.5,
      'nutritional_status': 'over',
    };
  }

  // ========================================
  // KPSP DATA
  // ========================================
  
  static Map<String, dynamic> validKpspResult({
    required String childId,
    int ageGroup = 12,
    int score = 9,
  }) {
    return {
      'child_id': childId,
      'evaluated_at': FieldValue.serverTimestamp(),
      'age_group': ageGroup,
      'answers': _generateKpspAnswers(score),
      'score': score,
      'interpretation': _getKpspInterpretation(score),
      'created_at': FieldValue.serverTimestamp(),
    };
  }

  static Map<String, dynamic> appropriateKpspResult({
    required String childId,
    int ageGroup = 12,
  }) {
    return validKpspResult(childId: childId, ageGroup: ageGroup, score: 10);
  }

  static Map<String, dynamic> doubtfulKpspResult({
    required String childId,
    int ageGroup = 12,
  }) {
    return validKpspResult(childId: childId, ageGroup: ageGroup, score: 7);
  }

  static Map<String, dynamic> deviationKpspResult({
    required String childId,
    int ageGroup = 12,
  }) {
    return validKpspResult(childId: childId, ageGroup: ageGroup, score: 5);
  }

  // Helper untuk generate KPSP answers
  static Map<String, bool> _generateKpspAnswers(int score) {
    final answers = <String, bool>{};
    for (var i = 1; i <= 10; i++) {
      answers['q$i'] = i <= score;
    }
    return answers;
  }

  // Helper untuk interpretasi KPSP
  static String _getKpspInterpretation(int score) {
    if (score >= 9) return 'appropriate';
    if (score >= 7) return 'doubtful';
    return 'deviation';
  }

  // ========================================
  // SYNC QUEUE DATA
  // ========================================
  
  static Map<String, dynamic> syncQueueOperation({
    required String operation,
    required Map<String, dynamic> data,
    int retryCount = 0,
  }) {
    return {
      'operation': operation,
      'data': data,
      'timestamp': DateTime.now().toIso8601String(),
      'retry_count': retryCount,
      'max_retries': 3,
    };
  }

  static Map<String, dynamic> createGrowthRecordOperation({
    required String childId,
    double weight = 10.5,
    double height = 75.0,
    double headCirc = 45.0,
  }) {
    return syncQueueOperation(
      operation: 'create_growth_record',
      data: {
        'child_id': childId,
        'weight_kg': weight,
        'height_cm': height,
        'head_circumference_cm': headCirc,
        'measured_at': DateTime.now().toIso8601String(),
      },
    );
  }

  static Map<String, dynamic> createKpspResultOperation({
    required String childId,
    int ageGroup = 12,
    int score = 9,
  }) {
    return syncQueueOperation(
      operation: 'create_kpsp_result',
      data: {
        'child_id': childId,
        'age_group': ageGroup,
        'score': score,
        'answers': _generateKpspAnswers(score),
        'evaluated_at': DateTime.now().toIso8601String(),
      },
    );
  }

  // ========================================
  // VALIDATION DATA
  // ========================================
  
  static const List<String> validEducationLevels = [
    'SD',
    'SMP',
    'SMA/SMK',
    'D3',
    'S1',
    'S2',
    'S3',
  ];

  static const List<String> validIncomeRanges = [
    '< Rp 535.547',
    'Rp 535.548 – Rp 1,2 Juta',
    'Rp 1,2 – Rp 3,5 Juta',
    'Rp 3,5 – Rp 15 Juta',
    '> Rp 15 Juta',
  ];

  static const List<String> validProvinces = [
    'DKI Jakarta',
    'Jawa Barat',
    'Jawa Tengah',
    'Jawa Timur',
    'Banten',
    // ... tambahkan provinsi lainnya
  ];

  static const List<String> validImmunizations = [
    'BCG',
    'DPT 1',
    'DPT 2',
    'DPT 3',
    'Polio 1',
    'Polio 2',
    'Polio 3',
    'Polio 4',
    'Campak',
  ];

  static const List<int> validKpspAgeGroups = [
    6,
    9,
    12,
    15,
    18,
    21,
    24,
  ];

  // ========================================
  // INVALID DATA (untuk negative testing)
  // ========================================
  
  static const List<String> invalidEmails = [
    'invalid',
    'invalid@',
    '@invalid.com',
    'invalid@.com',
    'invalid..test@test.com',
  ];

  static const List<String> invalidPhones = [
    '123',
    '0812345',
    '12345678901234',
    'abcdefghij',
    '08-1234-5678',
  ];

  static const List<String> weakPasswords = [
    '123',
    'password',
    '12345678',
    'abc',
  ];

  // ========================================
  // EDGE CASES
  // ========================================
  
  static Map<String, dynamic> childWithMinAge({
    required String parentUid,
  }) {
    return validChildData(parentUid: parentUid, ageMonths: 0);
  }

  static Map<String, dynamic> childWithMaxAge({
    required String parentUid,
  }) {
    return validChildData(parentUid: parentUid, ageMonths: 24);
  }

  static Map<String, dynamic> growthRecordWithMinValues({
    required String childId,
  }) {
    return validGrowthRecord(
      childId: childId,
      weight: 2.0,
      height: 44.0,
      headCirc: 30.0,
    );
  }

  static Map<String, dynamic> growthRecordWithMaxValues({
    required String childId,
  }) {
    return validGrowthRecord(
      childId: childId,
      weight: 20.0,
      height: 100.0,
      headCirc: 55.0,
    );
  }

  // ========================================
  // BULK DATA (untuk performance testing)
  // ========================================
  
  static List<Map<String, dynamic>> generateMultipleChildren({
    required String parentUid,
    int count = 5,
  }) {
    return List.generate(
      count,
      (index) => validChildData(
        parentUid: parentUid,
        name: 'Anak Test ${index + 1}',
        gender: index % 2 == 0 ? 'L' : 'P',
        ageMonths: 6 + (index * 3),
      ),
    );
  }

  static List<Map<String, dynamic>> generateMultipleGrowthRecords({
    required String childId,
    int count = 10,
  }) {
    return List.generate(
      count,
      (index) => validGrowthRecord(
        childId: childId,
        ageMonths: index + 1,
        weight: 3.0 + (index * 0.5),
        height: 50.0 + (index * 2.5),
        headCirc: 35.0 + (index * 0.8),
      ),
    );
  }
}
