import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});
  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> with TickerProviderStateMixin {
  late final AnimationController _enterCtrl;
  late final AnimationController _bobCtrl;
  late final Animation<double> _fadeTop;
  late final Animation<Offset> _slideCard;
  late final Animation<double> _fadeCard;
  late final Animation<Offset> _slideBottom;
  late final Animation<double> _fadeBottom;
  late final Animation<double> _bobAnim;

  @override
  void initState() {
    super.initState();
    _enterCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _bobCtrl   = AnimationController(vsync: this, duration: const Duration(milliseconds: 3200))
      ..repeat(reverse: true);

    _fadeTop = CurvedAnimation(parent: _enterCtrl, curve: const Interval(0.0, 0.35, curve: Curves.easeOut));
    _fadeCard = CurvedAnimation(parent: _enterCtrl, curve: const Interval(0.15, 0.60, curve: Curves.easeOut));
    _slideCard = Tween<Offset>(begin: const Offset(0, 0.07), end: Offset.zero).animate(
        CurvedAnimation(parent: _enterCtrl, curve: const Interval(0.15, 0.60, curve: Curves.easeOutCubic)));
    _fadeBottom = CurvedAnimation(parent: _enterCtrl, curve: const Interval(0.50, 1.0, curve: Curves.easeOut));
    _slideBottom = Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero).animate(
        CurvedAnimation(parent: _enterCtrl, curve: const Interval(0.50, 1.0, curve: Curves.easeOutCubic)));
    _bobAnim = Tween<double>(begin: -6.0, end: 6.0).animate(
        CurvedAnimation(parent: _bobCtrl, curve: Curves.easeInOut));

    Future.delayed(const Duration(milliseconds: 100), _enterCtrl.forward);
  }

  @override
  void dispose() {
    _enterCtrl.dispose();
    _bobCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFB1C2), Color(0xFFFF6B95), Color(0xFFAD2B57)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // ── Top Bar ────────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: FadeTransition(
                  opacity: _fadeTop,
                  child: Row(
                    children: [
                      Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.25),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white.withOpacity(0.4)),
                        ),
                        child: const Icon(Icons.child_care_rounded, color: Colors.white, size: 22),
                      ),
                      const SizedBox(width: 10),
                      Text('Growmon',
                          style: AppTypography.headlineMedium.copyWith(
                              color: Colors.white, fontWeight: FontWeight.w800)),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => context.push(Routes.login),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(AppRadius.full),
                            border: Border.all(color: Colors.white.withOpacity(0.5)),
                          ),
                          child: Text('Masuk', style: AppTypography.labelMedium.copyWith(color: Colors.white)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Illustration ───────────────────────────────────────────────
              Expanded(
                flex: 5,
                child: FadeTransition(
                  opacity: _fadeCard,
                  child: SlideTransition(
                    position: _slideCard,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: _IllustrationCard(bobAnim: _bobAnim),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // ── Bottom Content ─────────────────────────────────────────────
              Expanded(
                flex: 4,
                child: FadeTransition(
                  opacity: _fadeBottom,
                  child: SlideTransition(
                    position: _slideBottom,
                    child: Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFCF9F8),
                        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                      ),
                      padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Headline
                          Text('Sistem Pemantauan\nTumbuh Kembang Anak',
                              style: AppTypography.displaySmall.copyWith(color: AppColors.textPrimary)),
                          const SizedBox(height: 8),
                          Text('Standar WHO & KPSP untuk memantau si kecil dengan akurat.',
                              style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary)),
                          const SizedBox(height: 16),

                          // Glassmorphism Chips
                          Row(
                            children: [
                              _GlassChip(emoji: '📊', label: 'Grafik WHO'),
                              const SizedBox(width: 8),
                              _GlassChip(emoji: '🧠', label: 'KPSP'),
                              const SizedBox(width: 8),
                              _GlassChip(emoji: '🥗', label: 'Gizi'),
                            ],
                          ),
                          const Spacer(),

                          // CTA — White bg, pink text
                          GestureDetector(
                            onTap: () => context.push(Routes.register),
                            child: Container(
                              width: double.infinity,
                              height: 56,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(AppRadius.md),
                                boxShadow: AppShadows.button,
                                border: Border.all(color: AppColors.primaryLight.withOpacity(0.4)),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text('Mulai Sekarang',
                                      style: AppTypography.labelLarge.copyWith(
                                          color: AppColors.primary, fontWeight: FontWeight.w800)),
                                  const SizedBox(width: 8),
                                  const Icon(Icons.arrow_forward_rounded, color: AppColors.primary, size: 20),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          Center(
                            child: GestureDetector(
                              onTap: () => context.push(Routes.login),
                              child: RichText(
                                text: TextSpan(
                                  style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                                  children: [
                                    const TextSpan(text: 'Sudah punya akun? '),
                                    TextSpan(text: 'Masuk di sini',
                                        style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Illustration Card ──────────────────────────────────────────────────────────
class _IllustrationCard extends StatelessWidget {
  final Animation<double> bobAnim;
  const _IllustrationCard({required this.bobAnim});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: bobAnim,
      builder: (_, __) => Transform.translate(
        offset: Offset(0, bobAnim.value * 0.3),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Mother & Baby illustration
            Container(
              width: 180, height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.25),
                border: Border.all(color: Colors.white.withOpacity(0.4), width: 2),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 80, height: 80,
                        decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
                        child: const Icon(Icons.face_retouching_natural_rounded, size: 48, color: Color(0xFFAD2B57)),
                      ),
                      Positioned(
                        bottom: 0, right: 0,
                        child: Container(
                          width: 36, height: 36,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle, color: Colors.white,
                            border: Border.all(color: const Color(0xFFAD2B57).withOpacity(0.3), width: 2),
                          ),
                          child: const Icon(Icons.child_care_rounded, size: 20, color: Color(0xFFAD2B57)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('Ibu & Bayi', style: AppTypography.labelSmall.copyWith(color: Colors.white70)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Stat pills
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _StatPill(icon: Icons.monitor_weight_outlined, label: 'BB/TB',
                    bg: Colors.white.withOpacity(0.25), dy: bobAnim.value * 0.5),
                const SizedBox(width: 10),
                _StatPill(icon: Icons.height_rounded, label: 'PB/U',
                    bg: Colors.white.withOpacity(0.25), dy: -bobAnim.value * 0.5),
                const SizedBox(width: 10),
                _StatPill(icon: Icons.psychology_outlined, label: 'KPSP',
                    bg: Colors.white.withOpacity(0.25), dy: bobAnim.value * 0.4),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color bg;
  final double dy;
  const _StatPill({required this.icon, required this.label, required this.bg, required this.dy});

  @override
  Widget build(BuildContext context) => Transform.translate(
    offset: Offset(0, dy),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.5)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: Colors.white),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: Colors.white)),
        ],
      ),
    ),
  );
}

// ── Glass Chip ─────────────────────────────────────────────────────────────────
class _GlassChip extends StatelessWidget {
  final String emoji, label;
  const _GlassChip({required this.emoji, required this.label});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    decoration: BoxDecoration(
      color: AppColors.primaryContainer,
      borderRadius: BorderRadius.circular(AppRadius.full),
      border: Border.all(color: AppColors.primary.withOpacity(0.25)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(emoji, style: const TextStyle(fontSize: 13)),
        const SizedBox(width: 5),
        Text(label,
            style: AppTypography.labelSmall.copyWith(color: AppColors.primaryDark, fontWeight: FontWeight.w700)),
      ],
    ),
  );
}
