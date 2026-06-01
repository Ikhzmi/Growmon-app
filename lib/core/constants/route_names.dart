class Routes {
  Routes._();

  static const splash = '/splash';
  static const welcome = '/';
  static const login = '/login';
  static const register = '/register';
  static const resetPassword = '/reset-password';
  static const resetPasswordConfirm = '/reset-password/confirm';
  static const verifyEmail = '/verify-email';
  static const childForm = '/child-form';
  static const dashboard = '/dashboard';
  static const growthInput = '/growth-input';
  static const growthChart = '/growth-chart';
  static const kpsp = '/kpsp';
  static const result = '/result';
  static const adminDashboard = '/admin';
  static const profile = '/profile';
  static const editProfile = '/edit-profile';
  static const aboutApp = '/about-app';
  static const changePassword = '/change-password';
  static const changeEmail = '/change-email';
  static const verifyEmailChange = '/verify-email-change';
  static const verifyPendingEmail = '/verify-pending-email';
  static const revertEmailChange = '/revert-email-change';
  static const completeProfile = '/complete-profile';
  static const editChild = '/edit-child';
  static const balancedNutritionMenu = '/nutrition-menu';
  static const mpasiGuide = '/mpasi-guide';
  static const growthHistory = '/growth-history';
  static const ageSpecificNutrition = '/age-specific-nutrition';
  static const ageSpecificMpasi = '/age-specific-mpasi';
  static const nearbyFaskes = '/nearby-faskes';
  static const kpspResult = '/kpsp-result';
  static const notifications = '/notifications';

  static String editChildWithId(String childId) => '/edit-child/$childId';
  static String childDashboard(String childId) => '/dashboard/child/$childId';
  static String growthHistoryWithId(String childId) => '/growth-history/$childId';
  static String kpspResultWithId(String childId) => '/kpsp-result/$childId';
}
