import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'dart:math' as math;
import '../../../../core/constants/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/zscore_calculator.dart';
import '../../../../core/utils/growmon_data_engine.dart';
import '../../../../shared/widgets/skeleton_loader.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../onboarding/presentation/providers/onboarding_provider.dart';
import '../../../growth/presentation/providers/growth_provider.dart';
import '../../../kpsp/presentation/providers/kpsp_provider.dart';
import '../../../recommendation/presentation/providers/recommendation_provider.dart';

// ── Design Tokens ─────────────────────────────────────────────────────────────
class _RT {
  // Warm rose-blush palette
  static const cream = Color(0xFFFDF6F0);
  static const blush = Color(0xFFF9EDE8);
  static const roseSoft = Color(0xFFF2C4B8);
  static const roseMid = Color(0xFFE8997F);
  static const roseDark = Color(0xFFBF5D44);
  static const roseDeep = Color(0xFF8B3A27);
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
        context.go(Routes.dashboard);
      });
      return const Scaffold(
        backgroundColor: _RT.cream,
        body: Center(child: CircularProgressIndicator(color: _RT.roseDark)),
      );
    }

    final childDetailAsync = ref.watch(childDetailProvider(selectedChild));
    final latestGrowthAsync = ref.watch(latestGrowthProvider(selectedChild));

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
            error: (e, st) => _buildContent(context, child, null),
            data: (growth) => _buildContent(context, child, growth),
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
          onTap: () => context.go('/child/$selectedChild'),
          child: Container(
            decoration: BoxDecoration(
              color: _RT.white.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: _RT.roseDark.withValues(alpha: 0.12),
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
      actions: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _RT.white.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: _RT.roseDark.withValues(alpha: 0.12),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(
              Icons.ios_share_rounded,
              color: _RT.roseDark,
              size: 18,
            ),
          ),
        ),
      ],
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
              label: 'Kembali ke Dashboard',
              onTap: () => context.go(Routes.dashboard),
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
              onTap: () => context.go(Routes.growthInput),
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
  ) {
    String? statusGiziLabel;
    List<String> panduanMakan = [];
    String? tindakLanjut;
    List<String> catatanKhususUsia = [];

    final engine = GrowmonDataEngine.instance;
    if (engine.isInitialized) {
      if (growth != null && growth.zscoreWfa != null) {
        final guide = engine.getStatusGuideFromZScore(growth.zscoreWfa!);
        if (guide != null) {
          statusGiziLabel = guide.label;
          panduanMakan = guide.panduanMakan;
          tindakLanjut = guide.tindakLanjut;
        }
      }
      final nutrition = engine.getNutritionForAge(child.ageMonths);
      if (nutrition != null) {
        catatanKhususUsia = nutrition.tips;
      }
    }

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
                  _buildStatusCards(growth),
                  const SizedBox(height: 28),

                  if (statusGiziLabel != null) ...[
                    _SectionLabel(text: 'Panduan Gizi ($statusGiziLabel)'),
                    const SizedBox(height: 14),
                    _buildCatatanKhusus(panduanMakan, tindakLanjut),
                    const SizedBox(height: 28),
                  ],

                  if (catatanKhususUsia.isNotEmpty) ...[
                    _SectionLabel(text: 'Catatan Khusus (${child.ageMonths} Bulan)'),
                    const SizedBox(height: 14),
                    _buildCatatanKhusus(catatanKhususUsia, null),
                    const SizedBox(height: 28),
                  ],

                  // Reminder banner
                  _ReminderBanner(),
                  const SizedBox(height: 24),

                  // Faskes button
                  _PillButton(
                    label: 'Cari Puskesmas / Posyandu Terdekat',
                    onTap: () => context.push(Routes.nearbyFaskes, extra: child),
                    fullWidth: true,
                    large: true,
                  ),
                  const SizedBox(height: 16),

                  // CTA
                  _PillButton(
                    label: 'Input Data Baru',
                    onTap: () => context.go(Routes.growthInput),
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

  Widget _buildCatatanKhusus(List<String> panduan, String? tindakLanjut) {
    return _GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _RT.amber,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.sticky_note_2_rounded, color: _RT.roseDark, size: 18),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Berdasarkan Pedoman Kemenkes',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _RT.ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...panduan.map((tip) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('• ', style: TextStyle(color: _RT.roseDark, fontWeight: FontWeight.bold)),
                Expanded(
                  child: Text(
                    tip,
                    style: const TextStyle(
                      fontSize: 13,
                      color: _RT.inkLight,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          )),
          if (tindakLanjut != null && tindakLanjut.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _RT.roseSoft.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _RT.roseSoft),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline_rounded, color: _RT.roseDeep, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      tindakLanjut,
                      style: const TextStyle(
                        fontSize: 12,
                        color: _RT.roseDeep,
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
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
          colors: [Color(0xFF8B3A27), Color(0xFFBF5D44), Color(0xFFE8997F)],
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
                color: _RT.white.withValues(alpha: 0.06),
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
                color: _RT.white.withValues(alpha: 0.05),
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
                color: _RT.white.withValues(alpha: 0.08),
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
                      color: _RT.white.withValues(alpha: 0.2),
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
                      color: _RT.white.withValues(alpha: 0.75),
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
  Widget _buildStatusCards(dynamic growth) {
    // Nutrition (BB)
    String nutritionLabel = 'Menunggu Data';
    Color nutritionColor = _RT.muted;
    Color nutritionBg = _RT.blush;

    // Height (TB)
    String lengthLabel = 'Menunggu Data';
    Color lengthColor = _RT.muted;
    Color lengthBg = _RT.blush;

    if (growth != null) {
      if (growth.zscoreWfa != null) {
        final result = ZScoreCalculator.instance.interpretWeightForAge(
          growth.zscoreWfa!,
        );
        nutritionLabel = result.statusLabel;
        nutritionColor = _statusColor(result.status);
        nutritionBg = _statusBg(result.status);
      }
      if (growth.zscoreLhfa != null) {
        final resultL = ZScoreCalculator.instance.interpretHeightForAge(
          growth.zscoreLhfa!,
        );
        lengthLabel = resultL.statusLabel;
        lengthColor = _statusColor(resultL.status);
        lengthBg = _statusBg(resultL.status);
      }
    }

    return Column(
      children: [
        // ── BB & TB Card ──────────────────────────────────────────────────────
        _GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: nutritionBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.monitor_weight_outlined,
                      color: nutritionColor,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'STATUS BB/UMUR',
                        style: TextStyle(
                          fontSize: 10,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w600,
                          color: _RT.muted,
                        ),
                      ),
                      Text(
                        nutritionLabel,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: nutritionColor,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: nutritionBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      nutritionLabel.contains('Baik') ||
                              nutritionLabel.contains('Normal')
                          ? Icons.check_rounded
                          : Icons.warning_amber_rounded,
                      color: nutritionColor,
                      size: 14,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(color: _RT.divider, height: 1),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: lengthBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.height_rounded,
                      color: lengthColor,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'STATUS TB/UMUR',
                        style: TextStyle(
                          fontSize: 10,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w600,
                          color: _RT.muted,
                        ),
                      ),
                      Text(
                        lengthLabel,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: lengthColor,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: lengthBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      lengthLabel.contains('Normal') || lengthLabel.contains('Tinggi')
                          ? Icons.check_rounded
                          : Icons.warning_amber_rounded,
                      color: lengthColor,
                      size: 14,
                    ),
                  ),
                ],
              ),
              if (growth != null) ...[
                const SizedBox(height: 16),
                const Divider(color: _RT.divider, height: 1),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _MetricTile(
                        icon: Icons.monitor_weight_outlined,
                        label: 'Berat Badan',
                        value: '${growth.weightKg} kg',
                        color: _RT.roseMid,
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 44,
                      color: _RT.divider,
                      margin: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    Expanded(
                      child: _MetricTile(
                        icon: Icons.height_rounded,
                        label: 'Tinggi Badan',
                        value: '${growth.heightCm} cm',
                        color: _RT.roseMid,
                      ),
                    ),
                  ],
                ),
              ],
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
    'good' => 'Gizi Baik',
    'under' => 'Gizi Kurang',
    'severe' => 'Gizi Buruk',
    'over' => 'Gizi Lebih',
    'obese' => 'Obesitas',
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
            color: _RT.roseDark.withValues(alpha: 0.07),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: _RT.white.withValues(alpha: 0.9),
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
            _RT.roseSoft.withValues(alpha: 0.5),
            _RT.blush.withValues(alpha: 0.5),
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
              color: _RT.roseDark.withValues(alpha: 0.35),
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
              color: _RT.roseSoft.withValues(alpha: _anim.value),
              borderRadius: BorderRadius.circular(widget.radius),
            ),
          ),
    );
  }
}