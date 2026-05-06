/// Konstanta nama koleksi & field Firestore
/// Hindari typo: selalu gunakan konstanta ini, JANGAN hardcode string

class FirestoreSchema {
  FirestoreSchema._();

  // ─── Collections ─────────────────────────────────────────
  static const String users = 'users';
  static const String children = 'children';
  static const String growthRecords = 'growth_records';
  static const String kpspResults = 'kpsp_results';
  static const String appConfig = 'app_config';

  // ─── users/{uid} fields ──────────────────────────────────
  static const String fUid = 'uid';
  static const String fFullName = 'full_name';
  static const String fPhone = 'phone';
  static const String fAge = 'age';
  static const String fEthnicity = 'ethnicity';
  static const String fEducation = 'education';
  static const String fOccupation = 'occupation';
  static const String fIncomeRange = 'income_range';
  static const String fAddress = 'address';
  static const String fCity = 'city';
  static const String fProvince = 'province';
  static const String fRole = 'role';
  static const String fFcmToken = 'fcm_token';
  static const String fAuthProvider = 'auth_provider';
  static const String fCreatedAt = 'created_at';
  static const String fUpdatedAt = 'updated_at';

  // ─── children/{childId} fields ───────────────────────────
  static const String fChildId = 'id';
  static const String fParentUid = 'parent_uid';
  static const String fName = 'name';
  static const String fBirthDate = 'birth_date';
  static const String fBirthPlace = 'birth_place';
  static const String fGender = 'gender';
  static const String fDeliveryType = 'delivery_type';
  static const String fDeliveryTypeOther = 'delivery_type_other';
  static const String fImmunizations = 'immunizations';
  static const String fPhotoUrl = 'photo_url';

  // ─── growth_records/{recordId} fields ────────────────────
  static const String fMeasuredAt = 'measured_at';
  static const String fAgeMonths = 'age_months';
  static const String fWeightKg = 'weight_kg';
  static const String fHeightCm = 'height_cm';
  static const String fHeadCircCm = 'head_circumference_cm';
  static const String fZscoreWfa = 'zscore_wfa';
  static const String fZscoreLhfa = 'zscore_lhfa';
  static const String fZscoreWfl = 'zscore_wfl';
  static const String fZscoreHcfa = 'zscore_hcfa';
  static const String fNutritionalStatus = 'nutritional_status';

  // ─── kpsp_results/{resultId} fields ─────────────────────
  static const String fEvaluatedAt = 'evaluated_at';
  static const String fAgeGroup = 'age_group';
  static const String fAnswers = 'answers';
  static const String fScore = 'score';
  static const String fInterpretation = 'interpretation';

  // ─── app_config doc IDs ──────────────────────────────────
  static const String configMinVersionAndroid = 'min_version_android';
  static const String configLatestVersion = 'latest_version';
  static const String configForceUpdate = 'force_update';
}
