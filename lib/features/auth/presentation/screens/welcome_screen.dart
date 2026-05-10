import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_footer.dart';

// ─────────────────────────────────────────────────────────────────────────────
// WelcomeScreen
// ─────────────────────────────────────────────────────────────────────────────
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with TickerProviderStateMixin {
  // Entry animations
  late final AnimationController _enterCtrl;
  // Floating / bob animation for the baby image
  late final AnimationController _bobCtrl;

  late final Animation<double> _fadeTop;
  late final Animation<double> _fadeHero;
  late final Animation<Offset> _slideHero;
  late final Animation<double> _fadeContent;
  late final Animation<Offset> _slideContent;
  late final Animation<double> _bobAnim;

  @override
  void initState() {
    super.initState();

    _enterCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    _bobCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat(reverse: true);

    // Staggered intervals
    _fadeTop = CurvedAnimation(
      parent: _enterCtrl,
      curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
    );

    _fadeHero = CurvedAnimation(
      parent: _enterCtrl,
      curve: const Interval(0.1, 0.55, curve: Curves.easeOut),
    );
    _slideHero = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _enterCtrl,
        curve: const Interval(0.1, 0.55, curve: Curves.easeOutCubic),
      ),
    );

    _fadeContent = CurvedAnimation(
      parent: _enterCtrl,
      curve: const Interval(0.45, 1.0, curve: Curves.easeOut),
    );
    _slideContent = Tween<Offset>(
      begin: const Offset(0, 0.10),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _enterCtrl,
        curve: const Interval(0.45, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _bobAnim = Tween<double>(
      begin: -5.0,
      end: 5.0,
    ).animate(CurvedAnimation(parent: _bobCtrl, curve: Curves.easeInOut));

    Future.delayed(const Duration(milliseconds: 80), _enterCtrl.forward);
  }

  @override
  void dispose() {
    _enterCtrl.dispose();
    _bobCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F5),
      body: Stack(
        children: [
          // ── Decorative background blobs ──────────────────────────────────
          const _DecorativeBackground(),

          // ── Main content ─────────────────────────────────────────────────
          SafeArea(
            child: Column(
              children: [
                // Top bar — logo + "Masuk" pill
                FadeTransition(opacity: _fadeTop, child: _TopBar()),

                // Hero — baby image with bob animation
                Expanded(
                  flex: 6,
                  child: FadeTransition(
                    opacity: _fadeHero,
                    child: SlideTransition(
                      position: _slideHero,
                      child: _HeroImage(bobAnim: _bobAnim, size: size),
                    ),
                  ),
                ),

                // Content card (title, subtitle, badges, buttons, footer)
                FadeTransition(
                  opacity: _fadeContent,
                  child: SlideTransition(
                    position: _slideContent,
                    child: _ContentCard(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Decorative Background — soft circles & curves
// ─────────────────────────────────────────────────────────────────────────────
class _DecorativeBackground extends StatelessWidget {
  const _DecorativeBackground();

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return SizedBox(
      width: size.width,
      height: size.height,
      child: CustomPaint(painter: _BlobPainter()),
    );
  }
}

class _BlobPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Large top-right circle
    final paintTopRight =
        Paint()
          ..color = const Color(0xFFFFD6E5).withValues(alpha: 0.55)
          ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(size.width + 20, -30),
      size.width * 0.52,
      paintTopRight,
    );

    // Medium top-left arc
    final paintTopLeft =
        Paint()
          ..color = const Color(0xFFFFBDD4).withValues(alpha: 0.35)
          ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(-size.width * 0.15, size.height * 0.08),
      size.width * 0.38,
      paintTopLeft,
    );

    // Bottom-left blob
    final paintBotLeft =
        Paint()
          ..color = const Color(0xFFFFD6E5).withValues(alpha: 0.40)
          ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(-20, size.height * 0.70),
      size.width * 0.30,
      paintBotLeft,
    );

    // Bottom-right small accent
    final paintBotRight =
        Paint()
          ..color = const Color(0xFFAD2B57).withValues(alpha: 0.07)
          ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(size.width + 10, size.height * 0.88),
      size.width * 0.28,
      paintBotRight,
    );

    // Tiny decorative dots
    final paintDot =
        Paint()
          ..color = const Color(0xFFAD2B57).withValues(alpha: 0.12)
          ..style = PaintingStyle.fill;
    for (final pos in [
      Offset(size.width * 0.18, size.height * 0.20),
      Offset(size.width * 0.82, size.height * 0.38),
      Offset(size.width * 0.10, size.height * 0.55),
      Offset(size.width * 0.88, size.height * 0.60),
    ]) {
      canvas.drawCircle(pos, 5, paintDot);
    }

    // Wavy top-center stripe
    final path = Path();
    path.moveTo(0, size.height * 0.52);
    path.quadraticBezierTo(
      size.width * 0.25,
      size.height * 0.49,
      size.width * 0.50,
      size.height * 0.52,
    );
    path.quadraticBezierTo(
      size.width * 0.75,
      size.height * 0.55,
      size.width,
      size.height * 0.52,
    );
    path.lineTo(size.width, size.height * 0.55);
    path.quadraticBezierTo(
      size.width * 0.75,
      size.height * 0.58,
      size.width * 0.50,
      size.height * 0.55,
    );
    path.quadraticBezierTo(
      size.width * 0.25,
      size.height * 0.52,
      0,
      size.height * 0.55,
    );
    path.close();
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFFFBDD4).withValues(alpha: 0.25)
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─────────────────────────────────────────────────────────────────────────────
// Top bar — branding + "Masuk" pill
// ─────────────────────────────────────────────────────────────────────────────
class _TopBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // App logo pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppRadius.full),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    'assets/images/icon.png',
                    width: 26,
                    height: 26,
                    fit: BoxFit.cover,
                    errorBuilder:
                        (_, __, ___) => Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.child_care_rounded,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Growmon',
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Hero image — baby.png with floating animation
// ─────────────────────────────────────────────────────────────────────────────
class _HeroImage extends StatelessWidget {
  final Animation<double> bobAnim;
  final Size size;

  const _HeroImage({required this.bobAnim, required this.size});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: bobAnim,
      builder:
          (_, __) => Transform.translate(
            offset: Offset(0, bobAnim.value),
            child: Center(
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  // Soft glow circle behind baby
                  Container(
                    width: size.width * 0.82,
                    height: size.width * 0.82,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          const Color(0xFFFFB8CC).withValues(alpha: 0.45),
                          const Color(0xFFFFD6E5).withValues(alpha: 0.20),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),

                  // App icon image
                  Image.asset(
                    'assets/images/baby.png',
                    width: size.width * 0.92,
                    fit: BoxFit.contain,
                    errorBuilder:
                        (_, __, ___) => Container(
                          width: size.width * 0.75,
                          height: size.width * 0.75,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primaryContainer,
                          ),
                          child: const Icon(
                            Icons.child_care_rounded,
                            size: 80,
                            color: AppColors.primary,
                          ),
                        ),
                  ),

                  // Floating badge — BB/TB
                  Positioned(
                    left: 0,
                    bottom: size.width * 0.10,
                    child: _FloatingBadge(
                      icon: Icons.monitor_weight_outlined,
                      label: 'BB/TB',
                      offset: Offset(0, -bobAnim.value * 0.6),
                    ),
                  ),

                  // Floating badge — Tinggi
                  Positioned(
                    right: 0,
                    bottom: size.width * 0.16,
                    child: _FloatingBadge(
                      icon: Icons.straighten_rounded,
                      label: 'PB/U',
                      offset: Offset(0, bobAnim.value * 0.6),
                    ),
                  ),

                  // Floating badge — KPSP
                  Positioned(
                    right: size.width * 0.06,
                    top: 0,
                    child: _FloatingBadge(
                      icon: Icons.psychology_outlined,
                      label: 'KPSP',
                      offset: Offset(0, -bobAnim.value * 0.4),
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }
}

class _FloatingBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Offset offset;

  const _FloatingBadge({
    required this.icon,
    required this.label,
    required this.offset,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: offset,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.18),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: AppColors.primary),
            const SizedBox(height: 3),
            Text(
              label,
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Content card — transparan + frosted glass effect
// ─────────────────────────────────────────────────────────────────────────────
class _ContentCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(36)),
      child: BackdropFilter(
        // Efek blur frosted glass — naikkan sigma untuk blur lebih kuat
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            // alpha: 0.72 → transparan sedang. Turunkan ke 0.55 untuk lebih transparan
            color: Colors.white.withValues(alpha: 0.72),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(36)),
            border: Border(
              top: BorderSide(
                color: Colors.white.withValues(alpha: 0.60),
                width: 1.2,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFAD2B57).withValues(alpha: 0.10),
                blurRadius: 24,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Drag handle
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFD6E5),
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                ),
                const SizedBox(height: 20),

                // ── Title ──────────────────────────────────────────────────────
                Text(
                  'Sistem Pemantauan\nTumbuh Kembang Anak',
                  textAlign: TextAlign.center,
                  style: AppTypography.displaySmall.copyWith(
                    color: AppColors.textPrimary,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 10),

                // ── Subtitle ───────────────────────────────────────────────────
                Text(
                  'Pantau pertumbuhan dan perkembangan anak\n'
                  'dengan standar WHO dan KPSP secara akurat\n'
                  'dan mudah bersama Growmon.',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 18),

                // ── Feature badges ─────────────────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    _FeatureBadge(emoji: '📊', label: 'Standar WHO'),
                    SizedBox(width: 8),
                    _FeatureBadge(emoji: '🧠', label: 'KPSP'),
                    SizedBox(width: 8),
                    _FeatureBadge(emoji: '🥗', label: 'Gizi'),
                  ],
                ),
                const SizedBox(height: 24),

                // ── Primary CTA ────────────────────────────────────────────────
                GestureDetector(
                  onTap: () => context.push(Routes.register),
                  child: Container(
                    width: double.infinity,
                    height: 54,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradientH,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.38),
                          blurRadius: 14,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Mulai Pantau',
                          style: AppTypography.labelLarge.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // ── Login Button ───────────────────────────────────────────────
                GestureDetector(
                  onTap: () => context.push(Routes.login),
                  child: Container(
                    width: double.infinity,
                    height: 54,
                    decoration: BoxDecoration(
                      // Tombol Masuk juga sedikit transparan agar konsisten
                      color: Colors.white.withValues(alpha: 0.80),
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: AppColors.primary, width: 1.5),
                    ),
                    child: Center(
                      child: Text(
                        'Masuk',
                        style: AppTypography.labelLarge.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),

                // ── Footer ─────────────────────────────────────────────────────
                const AppFooter(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Feature Badge chip
// ─────────────────────────────────────────────────────────────────────────────
class _FeatureBadge extends StatelessWidget {
  final String emoji;
  final String label;

  const _FeatureBadge({required this.emoji, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.20)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 13)),
          const SizedBox(width: 5),
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
