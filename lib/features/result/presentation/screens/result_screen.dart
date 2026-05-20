import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'dart:math' as math;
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

// ── Design Tokens ─────────────────────────────────────────────────────────────
class _RT {
  // Using AppColors.primary palette
  static const cream = Color(0xFFFDF6F0);
  static const blush = Color(0xFFF9EDE8);
  static const roseSoft = AppColors.primaryContainer;
  static const rose = AppColors.primary;
  static const roseLight = AppColors.primaryLight;
  static const roseMid = AppColors.primary;
  static const roseDark = AppColors.primary;
  static const roseDeep = AppColors.primaryDark;
  static const sage = Color(0xFFD4E4D0);
  static const sageMid = Color(0xFF7EAD78);
  static const sageDark = Color(0xFF3D7A37);
  static const amber = Color(0xFFF7E4BE);
  static const amberMid = Color(0xFFE8C46A);
  static const navy = Color(0xFF2C3550);
  static const navyLight = Color(0xFF4A5578);
  static const ink = Color(0xFF1A1F2E);
  static const inkLight = Color(0xFF4A4F60);
  static const muted = Color(0xFF9EA4B3);
  static const white = Color(0xFFFFFFFF);
  static const divider = Color(0xFFEDE8E3);

  static const radius = 24.0;
  static const radiusSm = 14.0;
  static const radiusXl = 32.0;
}

class ResultScreen extends ConsumerStatefulWidget {
  const ResultScreen({super.key});
  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen>
    with TickerProviderStateMixin {
  bool _giziExpanded = false;
  bool _stimulasiExpanded = false;
  bool _intervensiExpanded = false;

  late AnimationController _fadeController;
  late AnimationController _pulseController;
  late Animation<double> _fadeAnim;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
    _fadeAnim = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOutCubic,
    );
    _pulseAnim = Tween<double>(begin: 0.97, end: 1.03).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedChild = ref.watch(selectedChildProvider);

    if (selectedChild == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(Routes.dashboard);
        }
      });
      return const Scaffold(
        backgroundColor: _RT.cream,
        body: Center(child: CircularProgressIndicator(color: _RT.roseDark)),
      );
    }

    final childDetailAsync = ref.watch(childDetailProvider(selectedChild));
    final latestGrowthAsync = ref.watch(latestGrowthProvider(selectedChild));
    final kpspResultAsync = ref.watch(kpspResultProvider(selectedChild));
    final recommendationAsync = ref.watch(
      recommendationProvider(selectedChild),
    );

    return Scaffold(
      backgroundColor: _RT.cream,
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(context, selectedChild),
      body: childDetailAsync.when(
        loading: () => _buildLoading(),
        error: (e, _) => _buildError(context, e.toString()),
        data: (child) {
          if (child == null) return _buildEmpty(context);
          return latestGrowthAsync.when(
            loading: () => _buildLoading(),
            error: (_, __) => _buildContent(context, child, null, null, null, selectedChild),
            data:
                (growth) => kpspResultAsync.when(
                  loading:
                      () => _buildContent(context, child, growth, null, null, selectedChild),
                  error:
                      (_, __) =>
                          _buildContent(context, child, growth, null, null, selectedChild),
                  data:
                      (kpsp) => recommendationAsync.when(
                        loading:
                            () => _buildContent(
                              context,
                              child,
                              growth,
                              kpsp,
                              null,
                              selectedChild,
                            ),
                        error:
                            (_, __) => _buildContent(
                              context,
                              child,
                              growth,
                              kpsp,
                              null,
                              selectedChild,
                            ),
                        data:
                            (rec) => _buildContent(
                              context,
                              child,
                              growth,
                              kpsp,
                              rec,
                              selectedChild,
                            ),
                      ),
                ),
          );
        },
      ),
    );
  }

  // ── AppBar ────────────────────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar(BuildContext context, String selectedChild) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: Padding(
        padding: const EdgeInsets.all(8),
        child: GestureDetector(
          onTap: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(Routes.dashboard);
            }
          },
          child: Container(
            decoration: BoxDecoration(
              color: _RT.white.withOpacity(0.85),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: _RT.roseDark.withOpacity(0.12),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: _RT.roseDark,
              size: 18,
            ),
          ),
        ),
      ),
    );
  }

  // ── Loading ───────────────────────────────────────────────────────────────────
  Widget _buildLoading() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 100, 20, 20),
      child: Column(
        children: [
          _ShimmerBox(height: 200, radius: _RT.radiusXl),
          const SizedBox(height: 16),
          _ShimmerBox(height: 120, radius: _RT.radius),
          const SizedBox(height: 16),
          _ShimmerBox(height: 80, radius: _RT.radius),
          const SizedBox(height: 16),
          _ShimmerBox(height: 80, radius: _RT.radius),
        ],
      ),
    );
  }

  // ── Error ─────────────────────────────────────────────────────────────────────
  Widget _buildError(BuildContext context, String msg) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: _RT.roseSoft,
                borderRadius: BorderRadius.circular(28),
              ),
              child: const Icon(
                Icons.sentiment_dissatisfied_rounded,
                size: 44,
                color: _RT.roseDark,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Terjadi Kesalahan',
              style: TextStyle(
                fontFamily: 'Georgia',
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: _RT.ink,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              msg,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: _RT.inkLight, height: 1.5),
            ),
            const SizedBox(height: 28),
            _PillButton(
              label: 'Kembali',
              onTap: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(Routes.dashboard);
                }
              },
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
            ScaleTransition(
              scale: _pulseAnim,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  gradient: const RadialGradient(
                    colors: [_RT.roseSoft, _RT.blush],
                  ),
                  borderRadius: BorderRadius.circular(32),
                ),
                child: const Icon(
                  Icons.child_care_rounded,
                  size: 48,
                  color: _RT.roseDark,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Belum Ada Data',
              style: TextStyle(
                fontFamily: 'Georgia',
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: _RT.ink,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Input data pertumbuhan anak\nterlebih dahulu',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: _RT.inkLight, height: 1.6),
            ),
            const SizedBox(height: 28),
            _PillButton(
              label: 'Input Data Pertumbuhan',
              onTap: () => context.push(Routes.growthInput),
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
    String childId,
  ) {
    return FadeTransition(
      opacity: _fadeAnim,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero Header with decorative background
            _buildHeroHeader(child),

            // Content padding
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status Cards
                  _buildStatusCards(child, growth, kpsp),
                  const SizedBox(height: 28),

                  // Section label
                  _SectionLabel(text: 'Rekomendasi Ahli'),
                  const SizedBox(height: 14),

                  // Gizi card
                  _ExpandableCard(
                    icon: Icons.eco_rounded,
                    accent: _RT.sage,
                    accentDark: _RT.sageDark,
                    title: 'Rekomendasi Gizi',
                    subtitle: 'Nutrisi & pola makan',
                    expanded: _giziExpanded,
                    onToggle:
                        () =>
                            setState(() => _giziExpanded = !_giziExpanded),
                    items:
                        recommendation?.nutritionTips.isNotEmpty == true
                            ? recommendation!.nutritionTips
                            : const [
                              'Belum ada data pertumbuhan untuk menghasilkan rekomendasi.',
                            ],
                  ),
                  const SizedBox(height: 12),

                  // Stimulasi card
                  _ExpandableCard(
                    icon: Icons.auto_awesome_rounded,
                    accent: _RT.amber,
                    accentDark: _RT.roseDark,
                    title: 'Rekomendasi Stimulasi',
                    subtitle: 'Aktivitas & tumbuh kembang',
                    expanded: _stimulasiExpanded,
                    onToggle:
                        () => setState(
                          () => _stimulasiExpanded = !_stimulasiExpanded,
                        ),
                    items:
                        recommendation?.stimulationTips.isNotEmpty == true
                            ? _filterMilestones(recommendation!.stimulationTips)
                            : const [
                              'Isi KPSP terlebih dahulu untuk mendapatkan rekomendasi stimulasi.',
                            ],
                  ),
                  const SizedBox(height: 12),

                  // Intervensi card
                  _ExpandableCard(
                    icon: Icons.medical_services_rounded,
                    accent: _RT.roseSoft,
                    accentDark: _RT.roseDark,
                    title: 'Intervensi',
                    subtitle: 'Tindakan & langkah lanjut',
                    expanded: _intervensiExpanded,
                    onToggle:
                        () => setState(
                          () => _intervensiExpanded = !_intervensiExpanded,
                        ),
                    items: _getIntervensiItems(kpsp),
                  ),
                  const SizedBox(height: 28),

                  // Reminder banner
                  _ReminderBanner(),
                  const SizedBox(height: 24),

                  // CTA
                  _PillButton(
                    label: 'Kembali ke Dashboard Anak',
                    onTap: () => context.push('/child/$childId'),
                    fullWidth: true,
                    large: true,
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Hero Header ───────────────────────────────────────────────────────────────
  Widget _buildHeroHeader(dynamic child) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primaryDark, AppColors.primary, AppColors.primaryLight],
        ),
      ),
      child: Stack(
        children: [
          // Decorative blobs
          Positioned(
            top: -30,
            right: -30,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _RT.white.withOpacity(0.06),
              ),
            ),
          ),
          Positioned(
            bottom: 20,
            left: -20,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _RT.white.withOpacity(0.05),
              ),
            ),
          ),
          Positioned(
            top: 80,
            right: 60,
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _RT.white.withOpacity(0.08),
              ),
            ),
          ),

          // Content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 56), // space for appbar
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: _RT.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.child_care_rounded,
                          color: _RT.white,
                          size: 14,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${child.name} • ${child.ageMonths} Bulan',
                          style: const TextStyle(
                            color: _RT.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Hasil\nEvaluasi',
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: _RT.white,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Rangkuman tumbuh kembang si kecil',
                    style: TextStyle(
                      color: _RT.white.withOpacity(0.75),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Status Cards ──────────────────────────────────────────────────────────────
  Widget _buildStatusCards(dynamic child, dynamic growth, dynamic kpsp) {
    // Weight Status (BB/U)
    String weightLabel = 'Menunggu Data';
    Color weightColor = _RT.muted;
    Color weightBg = _RT.blush;

    // Height Status (TB/U)
    String heightLabel = 'Menunggu Data';
    Color heightColor = _RT.muted;
    Color heightBg = _RT.blush;

    // BB/TB Status (Weight for Height)
    String wflLabel = 'Menunggu Data';
    Color wflColor = _RT.muted;
    Color wflBg = _RT.blush;

    if (growth != null && child != null) {
      // Calculate dynamic Z-scores on-the-fly based on child's current gender to guarantee correctness!
      final zscoreWfa = ZScoreCalculator.instance.calculateZScore(
        indicator: 'BB_per_U',
        gender: child.gender,
        ageMonths: growth.ageMonths,
        value: growth.weightKg,
      );
      
      final zscoreLhfa = ZScoreCalculator.instance.calculateZScore(
        indicator: 'PB_per_U',
        gender: child.gender,
        ageMonths: growth.ageMonths,
        value: growth.heightCm,
      );
      
      final zscoreWfl = ZScoreCalculator.instance.calculateZScoreWeightForHeight(
        gender: child.gender,
        weightKg: growth.weightKg,
        heightCm: growth.heightCm,
      );

      // Interpret Weight Status (BB/U)
      if (zscoreWfa != null) {
        final result = ZScoreCalculator.instance.interpretWeightForAge(zscoreWfa);
        weightLabel = result.statusLabel;
        weightColor = _statusColor(result.status);
        weightBg = _statusBg(result.status);
      } else if (growth.zscoreWfa != null) {
        final result = ZScoreCalculator.instance.interpretWeightForAge(growth.zscoreWfa!);
        weightLabel = result.statusLabel;
        weightColor = _statusColor(result.status);
        weightBg = _statusBg(result.status);
      } else if (growth.nutritionalStatus != null) {
        weightLabel = _nutritionalStatusLabel(growth.nutritionalStatus!);
        weightColor = _nutritionalStatusColor(growth.nutritionalStatus!);
        weightBg = _nutritionalStatusBg(growth.nutritionalStatus!);
      }

      // Interpret Height Status (TB/U)
      if (zscoreLhfa != null) {
        final result = ZScoreCalculator.instance.interpretHeightForAge(zscoreLhfa);
        heightLabel = result.statusLabel;
        heightColor = _heightStatusColor(result.status);
        heightBg = _heightStatusBg(result.status);
      } else if (growth.zscoreLhfa != null) {
        final result = ZScoreCalculator.instance.interpretHeightForAge(growth.zscoreLhfa!);
        heightLabel = result.statusLabel;
        heightColor = _heightStatusColor(result.status);
        heightBg = _heightStatusBg(result.status);
      } else if (growth.heightStatus != null) {
        heightLabel = _heightStatusLabel(growth.heightStatus!);
        heightColor = _heightStatusColorByCode(growth.heightStatus!);
        heightBg = _heightStatusBgByCode(growth.heightStatus!);
      }

      // Interpret BB/TB Status (Weight for Height)
      if (zscoreWfl != null) {
        final result = ZScoreCalculator.instance.interpretWeightForHeight(zscoreWfl);
        wflLabel = result.statusLabel;
        wflColor = _wflStatusColor(result.status);
        wflBg = _wflStatusBg(result.status);
      } else if (growth.zscoreWfl != null) {
        final result = ZScoreCalculator.instance.interpretWeightForHeight(growth.zscoreWfl!);
        wflLabel = result.statusLabel;
        wflColor = _wflStatusColor(result.status);
        wflBg = _wflStatusBg(result.status);
      }
    } else if (growth != null) {
      // Fallback if child is null
      if (growth.zscoreWfa != null) {
        final result = ZScoreCalculator.instance.interpretWeightForAge(growth.zscoreWfa!);
        weightLabel = result.statusLabel;
        weightColor = _statusColor(result.status);
        weightBg = _statusBg(result.status);
      }
      if (growth.zscoreLhfa != null) {
        final result = ZScoreCalculator.instance.interpretHeightForAge(growth.zscoreLhfa!);
        heightLabel = result.statusLabel;
        heightColor = _heightStatusColor(result.status);
        heightBg = _heightStatusBg(result.status);
      }
      if (growth.zscoreWfl != null) {
        final result = ZScoreCalculator.instance.interpretWeightForHeight(growth.zscoreWfl!);
        wflLabel = result.statusLabel;
        wflColor = _wflStatusColor(result.status);
        wflBg = _wflStatusBg(result.status);
      }
    }

    // KPSP
    final kpspLabel = kpsp?.interpretation.label ?? 'Belum Dievaluasi';
    final kpspScore = kpsp?.score;
    final kpspColor =
        kpsp != null ? _kpspColor(kpsp.interpretation) : _RT.muted;
    final kpspBg = kpsp != null ? _kpspBg(kpsp.interpretation) : _RT.blush;

    return Column(
      children: [
        // ── Status Gizi Card (BB & TB) ──────────────────────────────────────────
        _GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Section BB/TB: Status Row (GIZI - AT THE VERY TOP!)
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: wflBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.monitor_weight_rounded,
                      color: wflColor,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'STATUS GIZI (BB/TB)',
                          style: TextStyle(
                            fontSize: 10,
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.w600,
                            color: _RT.muted,
                          ),
                        ),
                        Text(
                          wflLabel,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: wflColor,
                          ),
                          softWrap: true,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: wflBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      wflLabel.contains('Baik') || wflLabel.contains('normal')
                          ? Icons.check_rounded
                          : Icons.warning_amber_rounded,
                      color: wflColor,
                      size: 14,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(color: _RT.divider, height: 1),
              const SizedBox(height: 16),

              // Section BB: Status Row
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: weightBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.restaurant_rounded,
                      color: weightColor,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'STATUS BERAT BADAN (BB/U)',
                          style: TextStyle(
                            fontSize: 10,
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.w600,
                            color: _RT.muted,
                          ),
                        ),
                        Text(
                          weightLabel,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: weightColor,
                          ),
                          softWrap: true,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: weightBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      weightLabel.contains('Baik') ||
                              weightLabel.contains('Normal')
                          ? Icons.check_rounded
                          : Icons.warning_amber_rounded,
                      color: weightColor,
                      size: 14,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Section BB: Metric Row
              Row(
                children: [
                  Expanded(
                    child: _MetricTile(
                      icon: Icons.monitor_weight_outlined,
                      label: 'Berat Badan',
                      value: growth != null ? '${growth.weightKg} kg' : '- kg',
                      color: _RT.roseMid,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(color: _RT.divider, height: 1),
              const SizedBox(height: 16),

              // Section TB: Status Row
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: heightBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.straighten_rounded,
                      color: heightColor,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'STATUS TINGGI BADAN (TB/U)',
                          style: TextStyle(
                            fontSize: 10,
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.w600,
                            color: _RT.muted,
                          ),
                        ),
                        Text(
                          heightLabel,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: heightColor,
                          ),
                          softWrap: true,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: heightBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      heightLabel.contains('Normal') ||
                              heightLabel.contains('Tinggi')
                          ? Icons.check_rounded
                          : Icons.warning_amber_rounded,
                      color: heightColor,
                      size: 14,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Section TB: Metric Row
              Row(
                children: [
                  Expanded(
                    child: _MetricTile(
                      icon: Icons.height_rounded,
                      label: 'Tinggi Badan',
                      value: growth != null ? '${growth.heightCm} cm' : '- cm',
                      color: _RT.roseMid,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // ── KPSP Card ─────────────────────────────────────────────────────────
        _GlassCard(
          child: Row(
            children: [
              // Circular score
              SizedBox(
                width: 72,
                height: 72,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: const Size(72, 72),
                      painter: _ArcPainter(
                        progress: kpspScore != null ? kpspScore / 10.0 : 0.0,
                        color: kpspColor,
                        bgColor: kpspBg,
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          kpspScore != null ? '$kpspScore' : '-',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: kpspColor,
                          ),
                        ),
                        if (kpspScore != null)
                          const Text(
                            '/10',
                            style: TextStyle(fontSize: 10, color: _RT.muted),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'PERKEMBANGAN',
                      style: TextStyle(
                        fontSize: 10,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w600,
                        color: _RT.muted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      kpspLabel,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: kpspColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      kpsp == null
                          ? 'Belum ada evaluasi KPSP'
                          : kpsp.interpretation.code == 'appropriate'
                          ? 'Anak berkembang sesuai usianya.'
                          : kpsp.interpretation.code == 'doubtful'
                          ? 'Perlu stimulasi lebih intensif.'
                          : 'Segera konsultasi ke dokter.',
                      style: const TextStyle(
                        fontSize: 13,
                        color: _RT.inkLight,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Color Helpers ─────────────────────────────────────────────────────────────
  Color _statusColor(NutritionalStatus status) => switch (status) {
    NutritionalStatus.normal => _RT.sageDark,
    NutritionalStatus.underweight ||
    NutritionalStatus.stunted ||
    NutritionalStatus.possibleOverweight ||
    NutritionalStatus.overweightRisk =>
      _RT.amberMid,
    _ => _RT.roseDark,
  };

  Color _statusBg(NutritionalStatus status) => switch (status) {
    NutritionalStatus.normal => _RT.sage,
    NutritionalStatus.underweight ||
    NutritionalStatus.stunted ||
    NutritionalStatus.possibleOverweight ||
    NutritionalStatus.overweightRisk =>
      _RT.amber,
    _ => _RT.roseSoft,
  };

  String _nutritionalStatusLabel(String code) => switch (code) {
    'good' => 'Baik',
    'under' => 'Kurang',
    'severe' => 'Buruk',
    'over' => 'Lebih',
    'obese' => 'Obesitas',
    'normal' => 'Normal',
    _ => 'Tidak Diketahui',
  };

  Color _nutritionalStatusColor(String code) => switch (code) {
    'good' => _RT.sageDark,
    'under' || 'over' => _RT.amberMid,
    'severe' || 'obese' => _RT.roseDark,
    _ => _RT.muted,
  };

  Color _nutritionalStatusBg(String code) => switch (code) {
    'good' => _RT.sage,
    'under' || 'over' => _RT.amber,
    'severe' || 'obese' => _RT.roseSoft,
    _ => _RT.blush,
  };

  Color _kpspColor(dynamic interpretation) => switch (
    interpretation.code as String
  ) {
    'appropriate' => _RT.sageDark,
    'doubtful' => _RT.amberMid,
    _ => _RT.roseDark,
  };

  Color _kpspBg(dynamic interpretation) => switch (
    interpretation.code as String
  ) {
    'appropriate' => _RT.sage,
    'doubtful' => _RT.amber,
    _ => _RT.roseSoft,
  };

  // Height Status Helpers
  Color _heightStatusColor(NutritionalStatus status) => switch (status) {
    NutritionalStatus.normal ||
    NutritionalStatus.tallStature =>
      _RT.sageDark,
    NutritionalStatus.severelyStunted ||
    NutritionalStatus.stunted ||
    NutritionalStatus.severelyUnderweight ||
    NutritionalStatus.underweight ||
    NutritionalStatus.overweightRisk ||
    NutritionalStatus.overweight ||
    NutritionalStatus.obese ||
    NutritionalStatus.severelyWasted ||
    NutritionalStatus.wasted ||
    NutritionalStatus.possibleOverweight =>
      _RT.roseDark,
  };

  Color _heightStatusBg(NutritionalStatus status) => switch (status) {
    NutritionalStatus.normal ||
    NutritionalStatus.tallStature =>
      _RT.sage,
    NutritionalStatus.severelyStunted ||
    NutritionalStatus.stunted ||
    NutritionalStatus.severelyUnderweight ||
    NutritionalStatus.underweight ||
    NutritionalStatus.overweightRisk ||
    NutritionalStatus.overweight ||
    NutritionalStatus.obese ||
    NutritionalStatus.severelyWasted ||
    NutritionalStatus.wasted ||
    NutritionalStatus.possibleOverweight =>
      _RT.roseSoft,
  };

  String _heightStatusLabel(String code) => switch (code) {
    'normal' => 'Normal',
    'tall' => 'Tinggi',
    'stunted' => 'Pendek',
    'severelyStunted' => 'Sangat Pendek',
    'good' => 'Baik',
    'under' => 'Kurang',
    _ => 'Tidak Diketahui',
  };

  Color _heightStatusColorByCode(String code) => switch (code) {
    'normal' || 'tall' => _RT.sageDark,
    'stunted' || 'severelyStunted' => _RT.roseDark,
    _ => _RT.muted,
  };

  Color _heightStatusBgByCode(String code) => switch (code) {
    'normal' || 'tall' => _RT.sage,
    'stunted' || 'severelyStunted' => _RT.roseSoft,
    _ => _RT.blush,
  };

  // BB/TB Status Helpers (Weight for Height)
  Color _wflStatusColor(NutritionalStatus status) => switch (status) {
    NutritionalStatus.normal => _RT.sageDark,
    NutritionalStatus.wasted ||
    NutritionalStatus.possibleOverweight ||
    NutritionalStatus.overweightRisk =>
      _RT.amberMid,
    NutritionalStatus.severelyWasted ||
    NutritionalStatus.overweight ||
    NutritionalStatus.obese =>
      _RT.roseDark,
    _ => _RT.muted,
  };

  Color _wflStatusBg(NutritionalStatus status) => switch (status) {
    NutritionalStatus.normal => _RT.sage,
    NutritionalStatus.wasted ||
    NutritionalStatus.possibleOverweight ||
    NutritionalStatus.overweightRisk =>
      _RT.amber,
    NutritionalStatus.severelyWasted ||
    NutritionalStatus.overweight ||
    NutritionalStatus.obese =>
      _RT.roseSoft,
    _ => _RT.blush,
  };

  // Filter out milestones from stimulation tips
  List<String> _filterMilestones(List<String> tips) {
    return tips.where((tip) {
      final lower = tip.toLowerCase();
      return !lower.contains('milestone') &&
          !lower.contains('tanda perkembangan') &&
          !lower.contains('kpsp');
    }).toList();
  }

  // Get intervensi items based on KPSP interpretation
  List<String> _getIntervensiItems(dynamic kpsp) {
    if (kpsp == null) {
      return const [
        'Lakukan evaluasi KPSP terlebih dahulu untuk mendapatkan intervensi yang tepat.',
      ];
    }

    final code = kpsp.interpretation.code as String;
    return switch (code) {
      'appropriate' => [
        'Terima kasih telah mengasuh anak dengan baik.',
        'Teruskan pola asuh sesuai tahapan perkembangan.',
        'Lakukan stimulasi perkembangan anak setiap saat sesuai usia.',
        'Jadwalkan pemeriksaan KPSP pada usia 3 bulan berikutnya.',
      ],
      'doubtful' => [
        'Tingkatkan stimulasi perkembangan anak lebih sering setiap saat.',
        'Lakukan stimulasi secara berkelanjutan untuk mengejar keterlambatan.',
        'Bawa anak ke puskesmas untuk mendeteksi penyakit yang menyebabkan keterlambatan.',
        'Periksa perkembangan anak kembali dalam 2 minggu.',
      ],
      'deviation' => [
        'Datang ke puskesmas atau rumah sakit untuk pemeriksaan menyeluruh.',
        'Lakukan anamnesis, pemeriksaan fisik umum, dan neurologis.',
        'Pemeriksaan penunjang akan dilakukan bila ada indikasi.',
        'Segera konsultasikan dengan dokter spesialis anak.',
      ],
      _ => [
        'Lakukan konsultasi dengan tenaga kesehatan.',
      ],
    };
  }
}

// ── Glass Card ────────────────────────────────────────────────────────────────
class _GlassCard extends StatelessWidget {
  final Widget child;
  const _GlassCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _RT.white,
        borderRadius: BorderRadius.circular(_RT.radius),
        boxShadow: [
          BoxShadow(
            color: _RT.roseDark.withOpacity(0.07),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: _RT.white.withOpacity(0.9),
            blurRadius: 0,
            spreadRadius: 0,
          ),
        ],
        border: Border.all(color: _RT.divider, width: 1.5),
      ),
      child: child,
    );
  }
}

// ── Section Label ─────────────────────────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: _RT.roseDark,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          text,
          style: const TextStyle(
            fontFamily: 'Georgia',
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: _RT.ink,
          ),
        ),
      ],
    );
  }
}

// ── Metric Tile ───────────────────────────────────────────────────────────────
class _MetricTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _MetricTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: _RT.muted),
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: _RT.ink,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ── Arc Painter ───────────────────────────────────────────────────────────────
class _ArcPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color bgColor;

  const _ArcPainter({
    required this.progress,
    required this.color,
    required this.bgColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 6;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = bgColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7,
    );

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      progress * 2 * math.pi,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.progress != progress || old.color != color;
}

// ── Expandable Card ───────────────────────────────────────────────────────────
class _ExpandableCard extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final Color accentDark;
  final String title;
  final String subtitle;
  final bool expanded;
  final VoidCallback onToggle;
  final List<String> items;

  const _ExpandableCard({
    required this.icon,
    required this.accent,
    required this.accentDark,
    required this.title,
    required this.subtitle,
    required this.expanded,
    required this.onToggle,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: _RT.white,
        borderRadius: BorderRadius.circular(_RT.radius),
        border: Border.all(
          color: expanded ? accentDark.withOpacity(0.3) : _RT.divider,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: accentDark.withOpacity(expanded ? 0.08 : 0.04),
            blurRadius: expanded ? 16 : 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: onToggle,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: accent,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, color: accentDark, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: _RT.ink,
                          ),
                        ),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            fontSize: 12,
                            color: _RT.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedRotation(
                    turns: expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 250),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: expanded ? accent : _RT.cream,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: expanded ? accentDark : _RT.muted,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            child:
                expanded
                    ? Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Column(
                        children: [
                          Divider(color: accent, thickness: 1.5, height: 1),
                          const SizedBox(height: 14),
                          ...items.asMap().entries.map(
                            (entry) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 22,
                                    height: 22,
                                    margin: const EdgeInsets.only(
                                      top: 1,
                                      right: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: accent,
                                      borderRadius: BorderRadius.circular(7),
                                    ),
                                    child: Center(
                                      child: Text(
                                        '${entry.key + 1}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: accentDark,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      entry.value,
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        color: _RT.inkLight,
                                        height: 1.55,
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

// ── Reminder Banner ───────────────────────────────────────────────────────────
class _ReminderBanner extends StatelessWidget {
  const _ReminderBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _RT.roseSoft.withOpacity(0.5),
            _RT.blush.withOpacity(0.5),
          ],
        ),
        borderRadius: BorderRadius.circular(_RT.radius),
        border: Border.all(color: _RT.roseSoft, width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _RT.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.calendar_month_rounded,
              color: _RT.roseDark,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pemeriksaan Rutin',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: _RT.roseDeep,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Lakukan pemeriksaan setiap bulan untuk memastikan tumbuh kembang si kecil tetap terpantau optimal.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: _RT.inkLight,
                    height: 1.5,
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

// ── Pill Button ───────────────────────────────────────────────────────────────
class _PillButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool fullWidth;
  final bool large;

  const _PillButton({
    required this.label,
    required this.onTap,
    this.fullWidth = false,
    this.large = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: fullWidth ? double.infinity : null,
        height: large ? 56 : 48,
        padding: const EdgeInsets.symmetric(horizontal: 28),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [_RT.roseDeep, _RT.roseDark],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(50),
          boxShadow: [
            BoxShadow(
              color: _RT.roseDark.withOpacity(0.35),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: const TextStyle(
            color: _RT.white,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }
}

// ── Shimmer Box (loading placeholder) ────────────────────────────────────────
class _ShimmerBox extends StatefulWidget {
  final double height;
  final double radius;
  const _ShimmerBox({required this.height, required this.radius});

  @override
  State<_ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<_ShimmerBox>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.4, end: 0.9).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder:
          (_, __) => Container(
            height: widget.height,
            decoration: BoxDecoration(
              color: _RT.roseSoft.withOpacity(_anim.value),
              borderRadius: BorderRadius.circular(widget.radius),
            ),
          ),
    );
  }
}