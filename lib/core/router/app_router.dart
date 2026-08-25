import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../constants/route_names.dart';
import '../../shared/models/child_model.dart';
import '../../shared/models/growth_data_model.dart';
import '../../features/splash/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/welcome_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/reset_password_screen.dart';
import '../../features/auth/presentation/screens/reset_password_confirm_screen.dart';
import '../../features/onboarding/presentation/screens/child_form_screen.dart';
import '../../features/onboarding/presentation/screens/edit_child_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/growth/presentation/screens/growth_input_screen.dart';
import '../../features/growth/presentation/screens/growth_chart_screen.dart';
import '../../features/kpsp/presentation/screens/kpsp_screen.dart';
import '../../features/kpsp/presentation/screens/kpsp_result_screen.dart';
import '../../features/result/presentation/screens/result_screen.dart';
import '../../features/admin/presentation/screens/admin_dashboard_screen.dart';
import '../../features/admin/presentation/screens/admin_child_detail_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/profile/presentation/screens/about_app_screen.dart';
import '../../features/profile/presentation/screens/complete_profile_screen.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/profile/presentation/screens/change_password_screen.dart';
import '../../features/profile/presentation/screens/change_email_screen.dart';
import '../../features/profile/presentation/screens/email_verification_screen.dart';
import '../../features/profile/presentation/screens/verify_email_change_screen.dart';
import '../../features/profile/presentation/screens/verify_pending_email_screen.dart';
import '../../features/profile/presentation/screens/revert_email_change_screen.dart';
import '../../features/dashboard/presentation/screens/balanced_nutrition_menu_screen.dart';
import '../../features/dashboard/presentation/screens/age_specific_nutrition_screen.dart';
import '../../features/dashboard/presentation/screens/mpasi_guide_screen.dart';
import '../../features/dashboard/presentation/screens/age_specific_mpasi_screen.dart';
import '../../features/dashboard/presentation/screens/nearby_faskes_screen.dart';
import '../../features/dashboard/presentation/screens/child_dashboard_screen.dart';
import '../../features/dashboard/presentation/screens/growth_history_screen.dart';
import '../../features/dashboard/presentation/screens/notification_screen.dart';

/// Routes that don't require authentication
const _publicRoutes = {
  Routes.splash,
  Routes.welcome,
  Routes.login,
  Routes.register,
  Routes.resetPassword,
  Routes.resetPasswordConfirm,
  Routes.verifyEmail,
  Routes.verifyEmailChange,
  Routes.verifyPendingEmail,
  Routes.revertEmailChange,
  '/__/auth/action',
  '/auth-action',
};

final appRouter = GoRouter(
  initialLocation: Routes.splash,
  redirect: (context, state) {
    final user = FirebaseAuth.instance.currentUser;
    final loggedIn = user != null;
    final isVerified = user?.emailVerified ?? false;
    final currentPath = state.matchedLocation;

    if (currentPath == '/__/auth/action' || currentPath == '/auth-action') {
      final oobCode = state.uri.queryParameters['oobCode'] ?? '';
      final mode = state.uri.queryParameters['mode'] ?? '';
      if (mode == 'verifyEmail') {
        return '${Routes.verifyEmailChange}?oobCode=$oobCode';
      } else if (mode == 'verifyAndChangeEmail') {
        return '${Routes.verifyPendingEmail}?oobCode=$oobCode';
      } else if (mode == 'resetPassword') {
        return '${Routes.resetPasswordConfirm}?oobCode=$oobCode';
      } else if (mode == 'recoverEmail') {
        return '${Routes.revertEmailChange}?oobCode=$oobCode';
      }
    }

    final isPublic = _publicRoutes.contains(currentPath);

    if (!loggedIn && !isPublic) {
      return Routes.login;
    }

    if (loggedIn && !isVerified && !isPublic) {
      return Routes.verifyEmail;
    }

    if (loggedIn && currentPath == Routes.welcome) {
      return Routes.splash;
    }

    return null;
  },
  routes: [
    GoRoute(
      path: Routes.splash,
      pageBuilder:
          (ctx, state) => _fadeTransition(state, const SplashScreen()),
    ),
    GoRoute(
      path: Routes.welcome,
      pageBuilder:
          (ctx, state) => _fadeTransition(state, const WelcomeScreen()),
    ),
    GoRoute(
      path: Routes.login,
      pageBuilder: (ctx, state) => _fadeTransition(state, const LoginScreen()),
    ),
    GoRoute(
      path: Routes.register,
      pageBuilder:
          (ctx, state) => _fadeTransition(state, const RegisterScreen()),
    ),
    GoRoute(
      path: Routes.resetPassword,
      pageBuilder:
          (ctx, state) => _fadeTransition(state, const ResetPasswordScreen()),
    ),
    GoRoute(
      path: '/__/auth/action',
      pageBuilder: (ctx, state) {
        final oobCode = state.uri.queryParameters['oobCode'] ?? '';
        final mode = state.uri.queryParameters['mode'] ?? '';
        if (mode == 'verifyEmail') {
          return _fadeTransition(
            state,
            VerifyEmailChangeScreen(oobCode: oobCode),
          );
        } else if (mode == 'verifyAndChangeEmail') {
          return _fadeTransition(
            state,
            VerifyPendingEmailScreen(oobCode: oobCode),
          );
        } else if (mode == 'recoverEmail') {
          return _fadeTransition(
            state,
            RevertEmailChangeScreen(oobCode: oobCode),
          );
        } else if (mode == 'resetPassword') {
          return _fadeTransition(
            state,
            ResetPasswordConfirmScreen(oobCode: oobCode),
          );
        }
        return _fadeTransition(
          state,
          const SplashScreen(),
        );
      },
    ),
    GoRoute(
      path: '/auth-action',
      pageBuilder: (ctx, state) {
        final oobCode = state.uri.queryParameters['oobCode'] ?? '';
        final mode = state.uri.queryParameters['mode'] ?? '';
        if (mode == 'verifyEmail') {
          return _fadeTransition(
            state,
            VerifyEmailChangeScreen(oobCode: oobCode),
          );
        } else if (mode == 'verifyAndChangeEmail') {
          return _fadeTransition(
            state,
            VerifyPendingEmailScreen(oobCode: oobCode),
          );
        } else if (mode == 'recoverEmail') {
          return _fadeTransition(
            state,
            RevertEmailChangeScreen(oobCode: oobCode),
          );
        } else if (mode == 'resetPassword') {
          return _fadeTransition(
            state,
            ResetPasswordConfirmScreen(oobCode: oobCode),
          );
        }
        return _fadeTransition(
          state,
          const SplashScreen(),
        );
      },
    ),
    GoRoute(
      path: Routes.resetPasswordConfirm,
      pageBuilder: (ctx, state) {
        final oobCode = state.uri.queryParameters['oobCode'] ?? '';
        return _fadeTransition(
          state,
          ResetPasswordConfirmScreen(oobCode: oobCode),
        );
      },
    ),
    GoRoute(
      path: Routes.verifyEmail,
      pageBuilder: (ctx, state) {
        final oobCode = state.uri.queryParameters['oobCode'] ?? '';
        return _fadeTransition(
          state,
          EmailVerificationScreen(oobCode: oobCode),
        );
      },
    ),
    GoRoute(
      path: Routes.verifyPendingEmail,
      pageBuilder: (ctx, state) {
        final oobCode = state.uri.queryParameters['oobCode'] ?? '';
        return _fadeTransition(
          state,
          VerifyPendingEmailScreen(oobCode: oobCode),
        );
      },
    ),
    GoRoute(
      path: Routes.revertEmailChange,
      pageBuilder: (ctx, state) {
        final oobCode = state.uri.queryParameters['oobCode'] ?? '';
        return _fadeTransition(
          state,
          RevertEmailChangeScreen(oobCode: oobCode),
        );
      },
    ),

    GoRoute(
      path: Routes.childForm,
      pageBuilder:
          (ctx, state) => _fadeTransition(state, const ChildFormScreen()),
    ),
    GoRoute(
      path: Routes.dashboard,
      pageBuilder:
          (ctx, state) => _fadeTransition(state, const DashboardScreen()),
      routes: [
        GoRoute(
          path: 'child/:childId',
          pageBuilder: (ctx, state) {
            final childId = state.pathParameters['childId'] ?? '';
            return _fadeTransition(state, ChildDashboardScreen(childId: childId));
          },
        ),
      ],
    ),
    GoRoute(
      path: Routes.growthInput,
      pageBuilder: (ctx, state) {
        final extra = state.extra as Map<String, dynamic>?;
        final recordId = extra?['recordId'] as String?;
        final existingData = extra?['existingData'] as GrowthDataModel?;
        return _fadeTransition(
          state,
          GrowthInputScreen(recordId: recordId, existingData: existingData),
        );
      },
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
      path: Routes.kpspResult,
      pageBuilder: (ctx, state) {
        final extra = state.extra as Map<String, dynamic>?;
        final childId = extra?['childId'] as String? ?? '';
        final result = extra?['result'];
        return _fadeTransition(
          state,
          KpspResultScreen(childId: childId, result: result),
        );
      },
    ),
    GoRoute(
      path: Routes.result,
      pageBuilder:
          (ctx, state) => _fadeTransition(state, const ResultScreen()),
    ),
    GoRoute(
      path: Routes.adminDashboard,
      pageBuilder:
          (ctx, state) => _fadeTransition(state, const AdminDashboardScreen()),
    ),
    GoRoute(
      path: '/admin/child/:childId',
      pageBuilder: (ctx, state) {
        final childId = state.pathParameters['childId'] ?? '';
        final parentUid = state.uri.queryParameters['parentUid'] ?? '';
        return _fadeTransition(state, AdminChildDetailScreen(childId: childId, parentUid: parentUid));
      },
    ),
    GoRoute(
      path: Routes.profile,
      pageBuilder:
          (ctx, state) => _fadeTransition(state, const ProfileScreen()),
    ),
    GoRoute(
      path: Routes.aboutApp,
      pageBuilder:
          (ctx, state) => _fadeTransition(state, const AboutAppScreen()),
    ),

    GoRoute(
      path: Routes.editProfile,
      pageBuilder:
          (ctx, state) => _fadeTransition(state, const EditProfileScreen()),
    ),
    GoRoute(
      path: Routes.changePassword,
      pageBuilder:
          (ctx, state) => _fadeTransition(state, const ChangePasswordScreen()),
    ),
    GoRoute(
      path: Routes.changeEmail,
      pageBuilder:
          (ctx, state) => _fadeTransition(state, const ChangeEmailScreen()),
    ),
    GoRoute(
      path: Routes.completeProfile,
      pageBuilder:
          (ctx, state) => _fadeTransition(state, const CompleteProfileScreen()),
    ),
    GoRoute(
      path: '/edit-child/:childId',
      pageBuilder: (ctx, state) {
        final childId = state.pathParameters['childId'] ?? '';
        return _fadeTransition(state, EditChildScreen(childId: childId));
      },
    ),
    GoRoute(
      path: Routes.balancedNutritionMenu,
      pageBuilder: (ctx, state) => _fadeTransition(state, const BalancedNutritionMenuScreen()),
    ),
    GoRoute(
      path: Routes.ageSpecificNutrition,
      pageBuilder: (ctx, state) {
        final extra = state.extra;
        int ageMonths = 0;
        DateTime? birthDate;
        if (extra is Map<String, dynamic>) {
          ageMonths = extra['ageMonths'] as int? ?? 0;
          birthDate = extra['birthDate'] as DateTime?;
        } else if (extra is int) {
          ageMonths = extra;
        }
        // Guard: Rekomendasi gizi belum support untuk anak >= 24 bulan (data belum lengkap)
        if (ageMonths >= 24) {
          return _fadeTransition(
            state,
            const _FeatureUnavailableScreen(
              title: 'Rekomendasi Gizi',
              description:
                  'Layanan rekomendasi gizi untuk usia 24 bulan ke atas saat ini masih dalam tahap pengembangan dan penyempurnaan data. Fitur ini akan kami hadirkan pada pembaruan aplikasi berikutnya.',
            ),
          );
        }
        return _fadeTransition(state, AgeSpecificNutritionScreen(ageMonths: ageMonths, birthDate: birthDate));
      },
    ),
    GoRoute(
      path: Routes.mpasiGuide,
      pageBuilder: (ctx, state) => _fadeTransition(state, const MpasiGuideScreen()),
    ),
    GoRoute(
      path: Routes.ageSpecificMpasi,
      pageBuilder: (ctx, state) {
        final extra = state.extra;
        int ageMonths = 0;
        DateTime? birthDate;
        if (extra is Map<String, dynamic>) {
          ageMonths = extra['ageMonths'] as int? ?? 0;
          birthDate = extra['birthDate'] as DateTime?;
        } else if (extra is int) {
          ageMonths = extra;
        }
        // Guard: MPASI belum support untuk anak >= 24 bulan (data belum lengkap)
        if (ageMonths >= 24) {
          return _fadeTransition(
            state,
            const _FeatureUnavailableScreen(
              title: 'Panduan MPASI',
              description:
                  'Layanan panduan MPASI untuk usia 24 bulan ke atas saat ini masih dalam tahap pengembangan dan penyempurnaan data. Fitur ini akan kami hadirkan pada pembaruan aplikasi berikutnya.',
            ),
          );
        }
        return _fadeTransition(state, AgeSpecificMpasiScreen(ageMonths: ageMonths, birthDate: birthDate));
      },
    ),
    GoRoute(
      path: Routes.nearbyFaskes,
      pageBuilder: (ctx, state) {
        final child = state.extra as ChildModel;
        return _fadeTransition(state, NearbyFaskesScreen(child: child));
      },
    ),
    GoRoute(
      path: '/growth-history/:childId',
      pageBuilder: (ctx, state) {
        final childId = state.pathParameters['childId'] ?? '';
        return _fadeTransition(state, GrowthHistoryScreen(childId: childId));
      },
    ),
    GoRoute(
      path: Routes.notifications,
      pageBuilder:
          (ctx, state) => _fadeTransition(state, const NotificationScreen()),
    ),
  ],
);

/// Fade transition for all screens
CustomTransitionPage<void> _fadeTransition(GoRouterState state, Widget child) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 300),
    reverseTransitionDuration: const Duration(milliseconds: 250),
    transitionsBuilder: (ctx, animation, secondaryAnimation, child) {
      final fadeAnim = CurvedAnimation(
        parent: animation,
        curve: Curves.easeIn,
      );
      return FadeTransition(opacity: fadeAnim, child: child);
    },
  );
}

/// Widget untuk fitur yang belum tersedia (misal untuk usia di luar jangkauan beta)
class _FeatureUnavailableScreen extends StatelessWidget {
  final String title;
  final String description;
  const _FeatureUnavailableScreen({
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCF9F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFF880E4F),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          title,
          style: const TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFCE4EC),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF880E4F).withValues(alpha: 0.12),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.access_time_rounded,
                    size: 48,
                    color: Color(0xFF880E4F),
                  ),
                ),
                const SizedBox(height: 28),
                const Text(
                  'Fitur Sedang Dikembangkan',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1A0A12),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  description,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 14,
                    color: Color(0xFF5C3A4A),
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 36),
                FilledButton(
                  onPressed: () {
                    if (Navigator.canPop(context)) {
                      Navigator.pop(context);
                    }
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF880E4F),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 36,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Kembali',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}