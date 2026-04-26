import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../constants/route_names.dart';
import '../../features/auth/presentation/screens/welcome_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/reset_password_screen.dart';
import '../../features/onboarding/presentation/screens/parent_form_screen.dart';
import '../../features/onboarding/presentation/screens/child_form_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/growth/presentation/screens/growth_input_screen.dart';
import '../../features/growth/presentation/screens/growth_chart_screen.dart';
import '../../features/kpsp/presentation/screens/kpsp_screen.dart';
import '../../features/result/presentation/screens/result_screen.dart';
import '../../features/admin/presentation/screens/admin_dashboard_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';

final appRouter = GoRouter(
  initialLocation: Routes.welcome,
  routes: [
    GoRoute(
      path: Routes.welcome,
      pageBuilder: (ctx, state) =>
          _slideTransition(state, const WelcomeScreen()),
    ),
    GoRoute(
      path: Routes.login,
      pageBuilder: (ctx, state) => _slideTransition(state, const LoginScreen()),
    ),
    GoRoute(
      path: Routes.register,
      pageBuilder: (ctx, state) =>
          _slideTransition(state, const RegisterScreen()),
    ),
    GoRoute(
      path: Routes.resetPassword,
      pageBuilder: (ctx, state) =>
          _slideTransition(state, const ResetPasswordScreen()),
    ),
    GoRoute(
      path: Routes.parentForm,
      pageBuilder: (ctx, state) =>
          _slideTransition(state, const ParentFormScreen()),
    ),
    GoRoute(
      path: Routes.childForm,
      pageBuilder: (ctx, state) =>
          _slideTransition(state, const ChildFormScreen()),
    ),
    GoRoute(
      path: Routes.dashboard,
      pageBuilder: (ctx, state) =>
          _slideTransition(state, const DashboardScreen()),
    ),
    GoRoute(
      path: Routes.growthInput,
      pageBuilder: (ctx, state) =>
          _slideTransition(state, const GrowthInputScreen()),
    ),
    GoRoute(
      path: Routes.growthChart,
      pageBuilder: (ctx, state) =>
          _slideTransition(state, const GrowthChartScreen()),
    ),
    GoRoute(
      path: Routes.kpsp,
      pageBuilder: (ctx, state) => _slideTransition(state, const KpspScreen()),
    ),
    GoRoute(
      path: Routes.result,
      pageBuilder: (ctx, state) =>
          _slideTransition(state, const ResultScreen()),
    ),
    GoRoute(
      path: Routes.adminDashboard,
      pageBuilder: (ctx, state) =>
          _slideTransition(state, const AdminDashboardScreen()),
    ),
    GoRoute(
      path: Routes.profile,
      pageBuilder: (ctx, state) =>
          _slideTransition(state, const ProfileScreen()),
    ),
  ],
);

/// Slide from right transition
CustomTransitionPage<void> _slideTransition(GoRouterState state, Widget child) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (ctx, animation, secondaryAnimation, child) {
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
        child: child,
      );
    },
  );
}
