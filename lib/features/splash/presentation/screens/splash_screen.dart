
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/firebase/firestore_schema.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/growmon_data_engine.dart';
import '../../../../core/utils/zscore_calculator.dart';
import '../../../../core/utils/kpsp_engine.dart';
import '../../../../core/utils/dev_time_manager.dart';
import '../../../../core/remote_config/remote_config_service.dart';
import '../../../../core/notifications/notification_service.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:timezone/data/latest.dart' as tz;

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fadeAnim;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _fadeAnim = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeIn));
    _scaleAnim = Tween<double>(
      begin: 0.8,
      end: 1,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack));

    _ctrl.forward();

    // Inisialisasi engine data secara paralel saat splash
    _initEngines();

    // Navigate based on auth session + role after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        _navigateByRole();
      }
    });
  }

  Future<void> _navigateByRole() async {
    if (!mounted) {
      debugPrint('🔴 [Splash] Widget not mounted, skipping navigation');
      return;
    }

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        debugPrint('🔴 [Splash] No user logged in, redirecting to welcome');
        if (mounted) context.go(Routes.welcome);
        return;
      }

      debugPrint('🔵 [Splash] Fetching user role for UID: ${user.uid}');

      // Add timeout to prevent hanging
      final doc = await FirebaseFirestore.instance
          .collection(AppConstants.colUsers)
          .doc(user.uid)
          .get()
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              debugPrint('🔴 [Splash] Timeout fetching user data');
              throw TimeoutException('Failed to fetch user data');
            },
          );

      if (!mounted) {
        debugPrint('🔴 [Splash] Widget unmounted during fetch');
        return;
      }

      if (!doc.exists) {
        debugPrint('🔴 [Splash] User document does not exist, logging out');
        // User document deleted but still authenticated → logout and redirect
        await FirebaseAuth.instance.signOut();
        if (mounted) context.go(Routes.welcome);
        return;
      }

      final data = doc.data();
      debugPrint('🔵 [Splash] User data: $data');

      final role = data?[FirestoreSchema.fRole] as String? ?? 'parent';
      debugPrint('🔵 [Splash] User role: $role');

      if (!mounted) return;

      if (role == AppConstants.roleAdmin) {
        debugPrint('✅ [Splash] Admin detected, navigating to admin dashboard');
        context.go(Routes.adminDashboard);
      } else {
        debugPrint(
          '✅ [Splash] Parent detected, navigating to parent dashboard',
        );
        context.go(Routes.dashboard);
      }
    } catch (e, stackTrace) {
      debugPrint('🔴 [Splash] Error fetching role: $e');
      debugPrint('🔴 [Splash] StackTrace: $stackTrace');
      // On error, logout and redirect to welcome (safer than guessing role)
      if (mounted) {
        final router = GoRouter.of(context);
        await FirebaseAuth.instance.signOut();
        router.go(Routes.welcome);
      }
    }
  }

  Future<void> _initEngines() async {
    try {
      await Future.wait([
        RemoteConfigService.instance.initialize(),
        ZScoreCalculator.instance.initialize(),
        GrowmonDataEngine.instance.initialize(),
        KpspEngine.instance.initialize(),
        NotificationService.instance.initialize(),
        DevTimeManager.instance.initialize(),
        initializeDateFormatting('id_ID', null),
      ]);
      tz.initializeTimeZones();
    } catch (e) {
      debugPrint('Error initializing engines: $e');
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Making it responsive using MediaQuery and LayoutBuilder
    final size = MediaQuery.of(context).size;

    // Calculate responsive sizes based on shortest side (handles both portrait and landscape gracefully)
    final logoSize = size.shortestSide * 0.35;
    const maxLogoSize = 200.0;
    final finalLogoSize = logoSize > maxLogoSize ? maxLogoSize : logoSize;

    return Scaffold(
      backgroundColor: const Color(
        0xFF880E4F,
      ), // Dark background matching Dashboard
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Center(
            child: AnimatedBuilder(
              animation: _ctrl,
              builder: (context, child) {
                return Opacity(
                  opacity: _fadeAnim.value,
                  child: Transform.scale(
                    scale: _scaleAnim.value,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // App Logo Icon
                        Container(
                          width: finalLogoSize,
                          height: finalLogoSize,
                          decoration: BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.3),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                            borderRadius: BorderRadius.circular(
                              finalLogoSize * 0.2,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(
                              finalLogoSize * 0.2,
                            ),
                            child: Image.asset(
                              'assets/images/icon.png',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        SizedBox(height: constraints.maxHeight * 0.04),
                        // App Name
                        Text(
                          'Growmon',
                          style: AppTypography.displaySmall.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                          ),
                        ),
                        SizedBox(height: constraints.maxHeight * 0.01),
                        // Tagline
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0),
                          child: Text(
                            'Pantau Tumbuh Kembang Anak',
                            style: AppTypography.bodyLarge.copyWith(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
