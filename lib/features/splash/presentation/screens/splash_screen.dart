import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/firebase/firestore_schema.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/growmon_data_engine.dart';
import '../../../../core/utils/mpasi_data_engine.dart';
import '../../../../core/utils/zscore_calculator.dart';
import '../../../../core/utils/kpsp_engine.dart';
import '../../../../core/remote_config/remote_config_service.dart';
import '../../../../core/remote_config/app_version_service.dart';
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

  bool _updateRequired = false;
  String _minVersion = '1.0.0';
  String _currentVersion = '1.0.0';

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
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

    _initializeApp();
  }

  Future<void> _initializeApp() async {
    final startTime = DateTime.now();
    await _initEngines();

    try {
      final status = await AppVersionService.instance.checkVersion();
      if (status == VersionStatus.updateRequired) {
        final minV = RemoteConfigService.instance.minVersionAndroid;
        final currV = await AppVersionService.instance.getCurrentVersion();
        if (mounted) {
          setState(() {
            _updateRequired = true;
            _minVersion = minV;
            _currentVersion = currV;
          });
        }
        return;
      }
    } catch (_) {}

    final elapsed = DateTime.now().difference(startTime);
    final remainingDelay = const Duration(seconds: 3) - elapsed;

    if (remainingDelay.isNegative) {
      if (mounted) _navigateByRole();
    } else {
      await Future.delayed(remainingDelay);
      if (mounted) _navigateByRole();
    }
  }

  Future<void> _navigateByRole() async {
    if (!mounted) return;

    // Safely check if the router has already navigated away to a deep link (e.g. verify-pending-email)
    try {
      final currentPath = GoRouter.of(context).routerDelegate.currentConfiguration.uri.path;
      if (currentPath != Routes.splash) {
        return;
      }
    } catch (_) {}

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        if (mounted) context.go(Routes.welcome);
        return;
      }

      if (!user.emailVerified) {
        if (mounted) context.go(Routes.login);
        return;
      }

      await Future.delayed(const Duration(milliseconds: 500));

      final doc = await FirebaseFirestore.instance
          .collection(AppConstants.colUsers)
          .doc(user.uid)
          .get()
          .timeout(
            const Duration(seconds: 15),
            onTimeout: () {
              throw TimeoutException('Failed to fetch user data');
            },
          );

      if (!mounted) return;

      if (!doc.exists) {
        await FirebaseAuth.instance.signOut();
        if (mounted) context.go(Routes.welcome);
        return;
      }

      final data = doc.data();
      final role = data?[FirestoreSchema.fRole] as String? ?? 'parent';

      if (!mounted) return;

      if (role == AppConstants.roleAdmin) {
        context.go(Routes.adminDashboard);
      } else {
        context.go(Routes.dashboard);
      }
    } catch (_) {
      if (mounted) {
        context.go(Routes.dashboard);
      }
    }
  }

  Future<void> _initEngines() async {
    try {
      await Future.wait([
        RemoteConfigService.instance.initialize(),
        ZScoreCalculator.instance.initialize(),
        GrowmonDataEngine.instance.initialize(),
        MpasiDataEngine.instance.initialize(),
        KpspEngine.instance.initialize(),
        NotificationService.instance.initialize(),
        initializeDateFormatting('id_ID', null),
      ]);
      tz.initializeTimeZones();

      // Permission notifikasi sekarang diminta secara eksplisit via
      // NotificationPermissionSheet di dashboard — HAPUS dari sini.
    } catch (_) {}
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_updateRequired) {
      return Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF880E4F),
                Color(0xFF4A0027),
              ],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.2),
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.system_update_rounded,
                      size: 72,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    'Pembaruan Wajib!',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Versi baru Growmon telah tersedia demi kenyamanan, keamanan data, serta performa offline sync terbaru.\n\nMohon perbarui aplikasi Anda untuk terus memantau tumbuh kembang si kecil.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 14,
                      height: 1.6,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Versi Anda: $_currentVersion',
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.7),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.4),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Versi Minimum: $_minVersion',
                          style: const TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 12,
                            color: Color(0xFF69F0AE),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Container(
                    width: double.infinity,
                    height: 56,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF69F0AE).withValues(alpha: 0.3),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: () async {
                        final url = Uri.parse(RemoteConfigService.instance.appUpdateUrl);
                        if (await canLaunchUrl(url)) {
                          await launchUrl(url, mode: LaunchMode.externalApplication);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF69F0AE),
                        foregroundColor: const Color(0xFF003311),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      child: const Text(
                        'Perbarui Sekarang',
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Dibuat oleh Tim Growmon App',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 11,
                      color: Colors.white.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final size = MediaQuery.of(context).size;

    final logoSize = size.shortestSide * 0.35;
    const maxLogoSize = 200.0;
    final finalLogoSize = logoSize > maxLogoSize ? maxLogoSize : logoSize;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF880E4F),
              Color(0xFF4A0027),
            ],
          ),
        ),
        child: LayoutBuilder(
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
                          Container(
                            width: finalLogoSize,
                            height: finalLogoSize,
                            decoration: BoxDecoration(
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.25),
                                  blurRadius: 25,
                                  offset: const Offset(0, 12),
                                ),
                              ],
                              borderRadius: BorderRadius.circular(
                                finalLogoSize * 0.22,
                              ),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.15),
                                width: 1.5,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(
                                finalLogoSize * 0.22,
                              ),
                              child: Image.asset(
                                'assets/images/icon.png',
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          SizedBox(height: constraints.maxHeight * 0.02),
                          Text(
                            'Growmon',
                            style: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 38,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: 1.8,
                              shadows: [
                                Shadow(
                                  color: Colors.black.withValues(alpha: 0.2),
                                  offset: const Offset(0, 4),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: constraints.maxHeight * 0.012),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24.0),
                            child: Text(
                              'PANTAU TUMBUH KEMBANG ANAK',
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Colors.white.withValues(alpha: 0.7),
                                letterSpacing: 3.0,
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
      ),
    );
  }
}
