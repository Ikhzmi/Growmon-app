import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/zscore_calculator.dart';
import '../../../../shared/widgets/skeleton_loader.dart';
import '../../../../shared/widgets/app_bottom_nav.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../onboarding/presentation/providers/onboarding_provider.dart';
import '../../../growth/presentation/providers/growth_provider.dart';
import '../../../kpsp/presentation/providers/kpsp_provider.dart';
import '../../../recommendation/presentation/providers/recommendation_provider.dart';

class ResultScreen extends ConsumerStatefulWidget {
  const ResultScreen({super.key});
  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen> {
  bool _giziExpanded = false;
  bool _stimulasiExpanded = false;

  @override
  Widget build(BuildContext context) {
    // ✅ Watch providers dari Dev A
    final selectedChild = ref.watch(selectedChildProvider);

    // Jika belum ada anak yang dipilih, redirect ke dashboard
    if (selectedChild == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go(Routes.dashboard);
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // Watch child detail
    final childDetailAsync = ref.watch(childDetailProvider(selectedChild));
    // Watch latest growth record
    final latestGrowthAsync = ref.watch(latestGrowthProvider(selectedChild));
    // Watch KPSP result
    final kpspResultAsync = ref.watch(kpspResultProvider(selectedChild));
    // Watch recommendation (gizi + stimulasi)
    final recommendationAsync = ref.watch(
      recommendationProvider(selectedChild),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      // ── AppBar ─────────────────────────────────────────────────────────────
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: const Color(0x1AF06292),
        surfaceTintColor: Colors.white,
        leading: IconButton(
          onPressed: () => context.go(Routes.dashboard),
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.primary),
        ),
        title: Text(
          'Hasil & Rekomendasi',
          style: AppTypography.headlineMedium.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.share_rounded, color: AppColors.primary),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFFFCE4EC)),
        ),
      ),

      body: childDetailAsync.when(
        loading: () => _buildLoading(),
        error: (error, stack) => _buildError(context, error.toString()),
        data: (child) {
          if (child == null) {
            return _buildEmpty(context);
          }

          // Combine growth and kpsp data
          return latestGrowthAsync.when(
            loading: () => _buildLoading(),
            error:
                (error, stack) =>
                    _buildContent(context, child, null, null, null),
            data: (growth) {
              return kpspResultAsync.when(
                loading:
                    () => _buildContent(context, child, growth, null, null),
                error:
                    (error, stack) =>
                        _buildContent(context, child, growth, null, null),
                data:
                    (kpsp) => recommendationAsync.when(
                      loading:
                          () =>
                              _buildContent(context, child, growth, kpsp, null),
                      error:
                          (_, __) =>
                              _buildContent(context, child, growth, kpsp, null),
                      data:
                          (rec) =>
                              _buildContent(context, child, growth, kpsp, rec),
                    ),
              );
            },
          );
        },
      ),

      bottomNavigationBar: const AppBottomNav(activeTab: BottomNavTab.profil),
    );
  }

  // ── Loading ───────────────────────────────────────────────────────────────────
  Widget _buildLoading() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: const [
          SkeletonCard(height: 130),
          SizedBox(height: 14),
          SkeletonCard(height: 110),
          SizedBox(height: 14),
          SkeletonCard(height: 120),
        ],
      ),
    );
  }

  // ── Error ─────────────────────────────────────────────────────────────────────
  Widget _buildError(BuildContext context, String errorMsg) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: Color(0x1AEF5350),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline_rounded,
                size: 40,
                color: AppColors.error,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Terjadi Kesalahan',
              style: AppTypography.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              errorMsg,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () => context.go(Routes.dashboard),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryDark,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                ),
                child: Text(
                  'Kembali ke Dashboard',
                  style: AppTypography.headlineSmall.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Empty ─────────────────────────────────────────────────────────────────────
  Widget _buildEmpty(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: AppColors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.bar_chart_rounded,
                size: 40,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Belum Ada Data',
              style: AppTypography.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Input data pertumbuhan anak terlebih dahulu',
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () => context.go(Routes.growthInput),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryDark,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                ),
                child: Text(
                  'Input Data Pertumbuhan',
                  style: AppTypography.headlineSmall.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Content ───────────────────────────────────────────────────────────────────
  Widget _buildContent(
    BuildContext context,
    dynamic child,
    dynamic growth,
    dynamic kpsp,
    dynamic recommendation,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ──────────────────────────────────────────────────────────
          Text(
            'Hasil Evaluasi',
            style: AppTypography.displayMedium.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              const Icon(
                Icons.child_care_rounded,
                color: AppColors.primaryLight,
                size: 18,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                '${child.name} • ${child.ageMonths} Bulan',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),

          // ── Bento Grid ───────────────────────────────────────────────────────
          _buildBentoGrid(growth, kpsp),
          const SizedBox(height: AppSpacing.xl),

          // ── Rekomendasi Section ──────────────────────────────────────────────
          Text(
            'Rekomendasi Ahli',
            style: AppTypography.headlineMedium.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Gizi — dari recommendationProvider
          _ExpandableCard(
            icon: Icons.restaurant_menu_outlined,
            iconBg: AppColors.accentContainer,
            title: 'Rekomendasi Gizi',
            expanded: _giziExpanded,
            onToggle: () => setState(() => _giziExpanded = !_giziExpanded),
            items:
                recommendation?.nutritionTips.isNotEmpty == true
                    ? recommendation!.nutritionTips
                    : const [
                      'Belum ada data pertumbuhan untuk menghasilkan rekomendasi.',
                    ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Stimulasi — dari recommendationProvider
          _ExpandableCard(
            icon: Icons.smart_toy_outlined,
            iconBg: AppColors.surfaceAlt,
            title: 'Rekomendasi Stimulasi',
            expanded: _stimulasiExpanded,
            onToggle:
                () => setState(() => _stimulasiExpanded = !_stimulasiExpanded),
            items:
                recommendation?.stimulationTips.isNotEmpty == true
                    ? recommendation!.stimulationTips
                    : const [
                      'Isi KPSP terlebih dahulu untuk mendapatkan rekomendasi stimulasi.',
                    ],
          ),
          const SizedBox(height: AppSpacing.xl),

          // ── Reminder ─────────────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.primaryDark.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(AppRadius.xl),
              border: Border.all(
                color: AppColors.primaryDark.withValues(alpha: 0.1),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.primaryDark,
                  size: 20,
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Text(
                    'Lakukan pemeriksaan rutin setiap bulan untuk memastikan tumbuh kembang si kecil tetap terpantau dengan optimal.',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),

          // ── CTA ───────────────────────────────────────────────────────────────
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: () => context.go(Routes.growthInput),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryDark,
                foregroundColor: Colors.white,
                elevation: 4,
                shadowColor: AppColors.primaryDark.withValues(alpha: 0.3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
              ),
              child: Text(
                'Input Data Baru',
                style: AppTypography.headlineSmall.copyWith(
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.huge),
        ],
      ),
    );
  }

  // ── Bento Grid ────────────────────────────────────────────────────────────────
  Widget _buildBentoGrid(dynamic growth, dynamic kpsp) {
    // Derive real nutrition status label from Z-Score
    String nutritionStatusLabel = 'Menunggu Data';
    Color nutritionStatusColor = AppColors.textHint;
    if (growth != null) {
      if (growth.zscoreWfa != null) {
        final result = ZScoreCalculator.instance.interpretWeightForAge(
          growth.zscoreWfa!,
        );
        nutritionStatusLabel = result.statusLabel;
        nutritionStatusColor = _statusColor(result.status);
      } else if (growth.nutritionalStatus != null) {
        nutritionStatusLabel = _nutritionalStatusLabel(
          growth.nutritionalStatus!,
        );
        nutritionStatusColor = _nutritionalStatusColor(
          growth.nutritionalStatus!,
        );
      }
    }

    // Derive real KPSP status
    final kpspLabel = kpsp?.interpretation.label ?? 'Belum Dievaluasi';
    final kpspScore = kpsp?.score;
    final kpspColor =
        kpsp != null ? _kpspColor(kpsp.interpretation) : AppColors.textHint;

    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Nutrisi card
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.accentContainer,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Stack(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'STATUS NUTRISI',
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.textSecondary,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            nutritionStatusLabel,
                            style: AppTypography.headlineSmall.copyWith(
                              color: nutritionStatusColor,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            children: [
                              Expanded(
                                child: _MetricMini(
                                  label: 'Berat Badan',
                                  value:
                                      growth != null
                                          ? '${growth.weightKg} kg'
                                          : '—',
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: _MetricMini(
                                  label: 'Tinggi Badan',
                                  value:
                                      growth != null
                                          ? '${growth.heightCm} cm'
                                          : '—',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Positioned(
                        right: -8,
                        bottom: -8,
                        child: Opacity(
                          opacity: 0.1,
                          child: const Icon(
                            Icons.restaurant_rounded,
                            size: 64,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),

              // KPSP card
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Stack(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PERKEMBANGAN',
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.textSecondary,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            kpspLabel,
                            style: AppTypography.headlineSmall.copyWith(
                              color: kpspColor,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            children: [
                              SizedBox(
                                width: 52,
                                height: 52,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    CustomPaint(
                                      size: const Size(52, 52),
                                      painter: _CircularProgressPainter(
                                        progress:
                                            kpspScore != null
                                                ? kpspScore / 10.0
                                                : 0.0,
                                        color: kpspColor,
                                      ),
                                    ),
                                    Text(
                                      kpspScore != null ? '$kpspScore/10' : '-',
                                      style: AppTypography.labelSmall.copyWith(
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  kpsp == null
                                      ? 'Belum ada evaluasi KPSP'
                                      : kpsp.interpretation.code ==
                                          'appropriate'
                                      ? 'Anak berkembang sesuai usianya.'
                                      : kpsp.interpretation.code == 'doubtful'
                                      ? 'Perlu stimulasi lebih intensif.'
                                      : 'Segera konsultasi ke dokter.',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.textSecondary,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Positioned(
                        right: -8,
                        bottom: -8,
                        child: Opacity(
                          opacity: 0.1,
                          child: const Icon(
                            Icons.psychology_rounded,
                            size: 64,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Helper: warna berdasarkan NutritionalStatus ────────────────────────────
  Color _statusColor(NutritionalStatus status) {
    switch (status) {
      case NutritionalStatus.normal:
        return AppColors.success;
      case NutritionalStatus.underweight:
      case NutritionalStatus.stunted:
      case NutritionalStatus.possibleOverweight:
      case NutritionalStatus.overweightRisk:
        return AppColors.warning;
      case NutritionalStatus.severelyUnderweight:
      case NutritionalStatus.severelyStunted:
      case NutritionalStatus.severelyWasted:
      case NutritionalStatus.wasted:
      case NutritionalStatus.overweight:
      case NutritionalStatus.obese:
        return AppColors.error;
      default:
        return AppColors.textSecondary;
    }
  }

  String _nutritionalStatusLabel(String code) {
    return switch (code) {
      'good' => 'Gizi Baik',
      'under' => 'Gizi Kurang',
      'severe' => 'Gizi Buruk',
      'over' => 'Gizi Lebih',
      'obese' => 'Obesitas',
      _ => 'Tidak Diketahui',
    };
  }

  Color _nutritionalStatusColor(String code) {
    return switch (code) {
      'good' => AppColors.success,
      'under' || 'over' => AppColors.warning,
      'severe' || 'obese' => AppColors.error,
      _ => AppColors.textSecondary,
    };
  }

  Color _kpspColor(dynamic interpretation) {
    return switch (interpretation.code as String) {
      'appropriate' => AppColors.success,
      'doubtful' => AppColors.warning,
      _ => AppColors.error,
    };
  }
}

// ── Metric Mini ───────────────────────────────────────────────────────────────
class _MetricMini extends StatelessWidget {
  final String label;
  final String value;

  const _MetricMini({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(color: AppColors.textHint),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: AppTypography.headlineSmall.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Circular Progress Painter ─────────────────────────────────────────────────
class _CircularProgressPainter extends CustomPainter {
  final double progress;
  final Color color;

  const _CircularProgressPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;

    // Background track
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = AppColors.border.withValues(alpha: 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );

    // Progress arc
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -1.5708, // -90 degrees
      progress * 2 * 3.14159,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_CircularProgressPainter old) =>
      old.progress != progress || old.color != color;
}

// ── Expandable Card ───────────────────────────────────────────────────────────
class _ExpandableCard extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final String title;
  final bool expanded;
  final VoidCallback onToggle;
  final List<String> items;

  const _ExpandableCard({
    required this.icon,
    required this.iconBg,
    required this.title,
    required this.expanded,
    required this.onToggle,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0DAD2B57),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: onToggle,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Icon(icon, color: AppColors.primaryDark, size: 20),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Text(
                    title,
                    style: AppTypography.headlineSmall.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  AnimatedRotation(
                    turns: expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(
                      Icons.expand_more_rounded,
                      color: AppColors.textHint,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            child:
                expanded
                    ? Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        0,
                        AppSpacing.lg,
                        AppSpacing.lg,
                      ),
                      child: Column(
                        children: [
                          const Divider(color: AppColors.divider),
                          const SizedBox(height: AppSpacing.sm),
                          ...items.map(
                            (item) => Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.md,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      top: 3,
                                      right: AppSpacing.md,
                                    ),
                                    child: Icon(
                                      Icons.check_circle_rounded,
                                      color: AppColors.info,
                                      size: 16,
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      item,
                                      style: AppTypography.bodyMedium.copyWith(
                                        color: AppColors.textSecondary,
                                        height: 1.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                    : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
