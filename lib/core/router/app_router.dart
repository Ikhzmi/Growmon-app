import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../constants/route_names.dart';
import '../../shared/models/child_model.dart';
import '../../features/splash/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/welcome_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/reset_password_screen.dart';
import '../../features/onboarding/presentation/screens/parent_form_screen.dart';
import '../../features/onboarding/presentation/screens/child_form_screen.dart';
import '../../features/onboarding/presentation/screens/edit_child_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/growth/presentation/screens/growth_input_screen.dart';
import '../../features/growth/presentation/screens/growth_chart_screen.dart';
import '../../features/kpsp/presentation/screens/kpsp_screen.dart';
import '../../features/result/presentation/screens/result_screen.dart';
// import '../../features/admin/presentation/screens/admin_dashboard_screen.dart';
// import '../../features/admin/presentation/screens/admin_dashboard_screen_simple.dart';
import '../../features/admin/presentation/screens/admin_dashboard_screen.dart';
import '../../features/admin/presentation/screens/admin_child_detail_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/profile/presentation/screens/complete_profile_screen.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/developer/presentation/screens/dev_mode_screen.dart';
import '../../features/dashboard/presentation/screens/balanced_nutrition_menu_screen.dart';
import '../../features/dashboard/presentation/screens/age_specific_nutrition_screen.dart';
import '../../features/dashboard/presentation/screens/mpasi_guide_screen.dart';
import '../../features/dashboard/presentation/screens/age_specific_mpasi_screen.dart';
import '../../features/dashboard/presentation/screens/nearby_faskes_screen.dart';
import '../../features/dashboard/presentation/screens/child_dashboard_screen.dart';
import '../../features/dashboard/presentation/screens/growth_history_screen.dart';

/// Routes that don't require authentication
const _publicRoutes = {
  Routes.splash,
  Routes.welcome,
  Routes.login,
  Routes.register,
  Routes.resetPassword,
};

final appRouter = GoRouter(
  initialLocation: Routes.splash,
  redirect: (context, state) {
    final loggedIn = FirebaseAuth.instance.currentUser != null;
    final currentPath = state.matchedLocation;
    final isPublic = _publicRoutes.contains(currentPath);

    // Not logged in and trying to access a protected route → redirect to login
    if (!loggedIn && !isPublic) {
      return Routes.login;
    }

    // Logged in users on welcome page → let splash handle role-based redirect
    // (login/register screens handle their own redirect after auth success)
    if (loggedIn && currentPath == Routes.welcome) {
      return Routes.splash;
    }

    return null; // no redirect
  },
  routes: [
    GoRoute(
      path: Routes.splash,
      pageBuilder:
          (ctx, state) => _slideTransition(state, const SplashScreen()),
    ),
    GoRoute(
      path: Routes.welcome,
      pageBuilder:
          (ctx, state) => _slideTransition(state, const WelcomeScreen()),
    ),
    GoRoute(
      path: Routes.login,
      pageBuilder: (ctx, state) => _slideTransition(state, const LoginScreen()),
    ),
    GoRoute(
      path: Routes.register,
      pageBuilder:
          (ctx, state) => _slideTransition(state, const RegisterScreen()),
    ),
    GoRoute(
      path: Routes.resetPassword,
      pageBuilder:
          (ctx, state) => _slideTransition(state, const ResetPasswordScreen()),
    ),
    GoRoute(
      path: Routes.parentForm,
      pageBuilder:
          (ctx, state) => _slideTransition(state, const ParentFormScreen()),
    ),
    GoRoute(
      path: Routes.childForm,
      pageBuilder:
          (ctx, state) => _slideTransition(state, const ChildFormScreen()),
    ),
    GoRoute(
      path: Routes.dashboard,
      pageBuilder:
          (ctx, state) => _fadeTransition(state, const DashboardScreen()),
    ),
    GoRoute(
      path: Routes.growthInput,
      pageBuilder:
          (ctx, state) => _slideTransition(state, const GrowthInputScreen()),
    ),
    GoRoute(
      path: Routes.growthChart,
      pageBuilder:
          (ctx, state) => _fadeTransition(state, const GrowthChartScreen()),
    ),
    GoRoute(
      path: Routes.kpsp,
      pageBuilder: (ctx, state) => _fadeTransition(state, const KpspScreen()),
    ),
    GoRoute(
      path: Routes.result,
      pageBuilder:
          (ctx, state) => _slideTransition(state, const ResultScreen()),
    ),
    GoRoute(
      path: Routes.adminDashboard,
      pageBuilder:
          (ctx, state) => _slideTransition(state, const AdminDashboardScreen()),
    ),
    GoRoute(
      path: '/admin/child/:childId',
      pageBuilder: (ctx, state) {
        final childId = state.pathParameters['childId'] ?? '';
        final parentUid = state.uri.queryParameters['parentUid'] ?? '';
        return _slideTransition(state, AdminChildDetailScreen(childId: childId, parentUid: parentUid));
      },
    ),
    GoRoute(
      path: Routes.profile,
      pageBuilder:
          (ctx, state) => _fadeTransition(state, const ProfileScreen()),
    ),
    GoRoute(
      path: Routes.devMode,
      pageBuilder:
          (ctx, state) => _slideTransition(state, const DevModeScreen()),
    ),
    GoRoute(
      path: Routes.editProfile,
      pageBuilder:
          (ctx, state) => _slideTransition(state, const EditProfileScreen()),
    ),
    GoRoute(
      path: Routes.completeProfile,
      pageBuilder:
          (ctx, state) => _slideTransition(state, const CompleteProfileScreen()),
    ),
    GoRoute(
      path: '/edit-child/:childId',
      pageBuilder: (ctx, state) {
        final childId = state.pathParameters['childId'] ?? '';
        return _slideTransition(state, EditChildScreen(childId: childId));
      },
    ),
    GoRoute(
      path: Routes.balancedNutritionMenu,
      pageBuilder: (ctx, state) => _fadeTransition(state, const BalancedNutritionMenuScreen()),
    ),
    GoRoute(
      path: Routes.ageSpecificNutrition,
      pageBuilder: (ctx, state) {
        final ageMonths = state.extra as int? ?? 0;
        return _slideTransition(state, AgeSpecificNutritionScreen(ageMonths: ageMonths));
      },
    ),
    GoRoute(
      path: Routes.mpasiGuide,
      pageBuilder: (ctx, state) => _fadeTransition(state, const MpasiGuideScreen()),
    ),
    GoRoute(
      path: Routes.ageSpecificMpasi,
      pageBuilder: (ctx, state) {
        final ageMonths = state.extra as int? ?? 0;
        return _slideTransition(state, AgeSpecificMpasiScreen(ageMonths: ageMonths));
      },
    ),
    GoRoute(
      path: Routes.nearbyFaskes,
      pageBuilder: (ctx, state) {
        final child = state.extra as ChildModel;
        return _slideTransition(state, NearbyFaskesScreen(child: child));
      },
    ),
    GoRoute(
      path: '/child/:childId',
      pageBuilder: (ctx, state) {
        final childId = state.pathParameters['childId'] ?? '';
        return _fadeTransition(state, ChildDashboardScreen(childId: childId));
      },
    ),
    GoRoute(
      path: '/growth-history/:childId',
      pageBuilder: (ctx, state) {
        final childId = state.pathParameters['childId'] ?? '';
        return _slideTransition(state, GrowthHistoryScreen(childId: childId));
      },
    ),
  ],
);

/// Slide from right transition — used for sub-pages (forms, input, result)
CustomTransitionPage<void> _slideTransition(GoRouterState state, Widget child) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 300),
    reverseTransitionDuration: const Duration(milliseconds: 250),
    transitionsBuilder: (ctx, animation, secondaryAnimation, child) {
      final offsetAnim = Tween<Offset>(
        begin: const Offset(1, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));
      final fadeAnim = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOut,
      );
      return SlideTransition(
        position: offsetAnim,
        child: FadeTransition(opacity: fadeAnim, child: child),
      );
    },
  );
}

/// Smooth fade + subtle scale transition — used for bottom nav tab switching
CustomTransitionPage<void> _fadeTransition(GoRouterState state, Widget child) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 250),
    reverseTransitionDuration: const Duration(milliseconds: 200),
    transitionsBuilder: (ctx, animation, secondaryAnimation, child) {
      final fadeAnim = CurvedAnimation(
        parent: animation,
        curve: Curves.easeInOut,
      );
      final scaleAnim = Tween<double>(
        begin: 0.96,
        end: 1.0,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));
      return FadeTransition(
        opacity: fadeAnim,
        child: ScaleTransition(scale: scaleAnim, child: child),
      );
    },
  );
}
