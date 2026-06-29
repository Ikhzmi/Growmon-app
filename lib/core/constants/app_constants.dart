/// Konstanta global aplikasi Growmon
class AppConstants {
  AppConstants._();

  static const String appName = 'Growmon';
  static const String appVersion = '1.0.0';

  static const String colUsers = 'users';
  static const String colChildren = 'children';
  static const String colGrowthRecords = 'growth_records';
  static const String colKpspResults = 'kpsp_results';
  static const String colAppConfig = 'app_config';

  static const String fieldUid = 'uid';
  static const String fieldFullName = 'full_name';
  static const String fieldPhone = 'phone';
  static const String fieldAge = 'age';
  static const String fieldEthnicity = 'ethnicity';
  static const String fieldEducation = 'education';
  static const String fieldOccupation = 'occupation';
  static const String fieldIncomeRange = 'income_range';
  static const String fieldAddress = 'address';
  static const String fieldCity = 'city';
  static const String fieldProvince = 'province';
  static const String fieldRole = 'role';
  static const String fieldCreatedAt = 'created_at';
  static const String fieldUpdatedAt = 'updated_at';
  static const String fieldFcmToken = 'fcm_token';

  static const String fieldParentUid = 'parent_uid';
  static const String fieldName = 'name';
  static const String fieldBirthDate = 'birth_date';
  static const String fieldBirthProvince = 'birth_province';
  static const String fieldBirthCity = 'birth_city';
  static const String fieldBirthDistrict = 'birth_district';
  static const String fieldBirthVillage = 'birth_village';
  static const String fieldGender = 'gender';
  static const String fieldDeliveryType = 'delivery_type';
  static const String fieldDeliveryTypeOther = 'delivery_type_other';
  static const String fieldImmunizations = 'immunizations';

  static const String fieldChildId = 'child_id';
  static const String fieldMeasuredAt = 'measured_at';
  static const String fieldAgeMonths = 'age_months';
  static const String fieldWeightKg = 'weight_kg';
  static const String fieldHeightCm = 'height_cm';
  static const String fieldHeadCircCm = 'head_circumference_cm';
  static const String fieldZscoreWfa = 'zscore_wfa';
  static const String fieldZscoreLhfa = 'zscore_lhfa';
  static const String fieldZscoreWfl = 'zscore_wfl';
  static const String fieldZscoreHcfa = 'zscore_hcfa';
  static const String fieldNutritionalStatus = 'nutritional_status';

  static const String fieldEvaluatedAt = 'evaluated_at';
  static const String fieldAgeGroup = 'age_group';
  static const String fieldAnswers = 'answers';
  static const String fieldScore = 'score';
  static const String fieldInterpretation = 'interpretation';

  static const String roleParent = 'parent';
  static const String roleAdmin = 'admin';

  static const String genderMale = 'L';
  static const String genderFemale = 'P';

  static const String deliveryNormal = 'normal';
  static const String deliveryCaesar = 'caesar';
  static const String deliveryOther = 'other';

  static const List<String> immunizationList = [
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

  static const List<String> educationOptions = [
    'SD',
    'SMP',
    'SMA/SMK',
    'D3',
    'S1',
    'S2',
    'S3',
  ];

  static const List<String> incomeRangeOptions = [
    '< Rp 1.000.000',
    'Rp 1.000.000 – Rp 3.000.000',
    'Rp 3.000.000 – Rp 5.000.000',
    'Rp 5.000.000 – Rp 10.000.000',
    '> Rp 10.000.000',
  ];

  static const List<int> kpspAgeGroups = [6, 9, 12, 15, 18, 21, 24];

  static const int kpspScoreAppropriateMin = 9;
  static const int kpspScoreDoubtfulMin = 7;

  static const String rcMinVersionAndroid = 'min_version_android';
  static const String rcLatestVersion = 'latest_version';
  static const String rcForceUpdateMessage = 'force_update_message';

  static const String configMinVersion = 'min_version_android';
  static const String configLatestVersion = 'latest_version';
  static const String configForceUpdate = 'force_update';

  static const String assetDataJson = 'assets/data.json';

  static const int pageSize = 20;

  static const int rateLimitMaxRequests = 10;
  static const Duration rateLimitWindow = Duration(minutes: 1);
}
