/// Semua key untuk Hive boxes dan cache entries
class CacheKeys {
  CacheKeys._();

  static const String boxWhoData = 'who_data';
  static const String boxKpspData = 'kpsp_data';
  static const String boxChildrenCache = 'children_cache';
  static const String boxGrowthCache = 'growth_cache';
  static const String boxSyncQueue = 'sync_queue';
  static const String boxUserProfile = 'user_profile';
  static const String boxAdminDashboard = 'admin_dashboard';
  static const String boxLocationCache = 'location_cache';
  static const String boxNotifications = 'notifications';

  static const String notificationsListKey = 'notifications_list';

  static const String whoDataKey = 'who_reference_data';
  static const String kpspDataKey = 'kpsp_questions';

  static String childrenKey(String parentUid) => 'children_$parentUid';
  static String latestGrowthKey(String childId) => 'latest_growth_$childId';
  static String growthHistoryKey(String childId) => 'growth_history_$childId';
  static String dashboardKey(String childId) => 'dashboard_$childId';
  static String normalRangeKey(int ageMonths, String gender) =>
      'range_${ageMonths}_$gender';
  static String kpspQuestionsKey(int ageMonths) => 'kpsp_q_$ageMonths';
  static String kpspResultKey(String childId) => 'kpsp_result_$childId';
  static String recommendationKey(String childId) => 'recommendation_$childId';
  static String userProfileKey(String uid) => 'profile_$uid';
  static String districtsKey(String city) => 'districts_${city.toLowerCase().replaceAll(' ', '_')}';
  static String villagesKey(String districtId) => 'villages_$districtId';

  static const String adminEntriesKey = 'admin_entries_v2';
  static const String adminLastOffsetKey = 'admin_last_offset_v2';

  static const Duration ttlPermanent = Duration(days: 36500);
  static const Duration ttlOneHour = Duration(hours: 1);
  static const Duration ttlOneDay = Duration(days: 1);
  static const Duration ttlThirtyDays = Duration(days: 30);
  static const Duration ttlAdminDashboard = Duration(minutes: 30);
}
