import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/avatar_utils.dart';
import '../../../../shared/models/child_model.dart';
import '../../../../shared/widgets/skeleton_loader.dart';
import '../../../onboarding/presentation/providers/onboarding_provider.dart';
import '../../../growth/presentation/providers/growth_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../kpsp/presentation/providers/kpsp_provider.dart';

class ChildDashboardScreen extends ConsumerStatefulWidget {
  final String childId;

  const ChildDashboardScreen({super.key, required this.childId});

  @override
  ConsumerState<ChildDashboardScreen> createState() =>
      _ChildDashboardScreenState();
}

class _ChildDashboardScreenState extends ConsumerState<ChildDashboardScreen> {
  ChildModel? _child;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(selectedChildProvider.notifier).state = widget.childId;
      }
    });
    _loadChildData();
  }

  Future<void> _loadChildData() async {
    try {
      final childAsync =
          await ref.read(childDetailProvider(widget.childId).future);
      if (mounted && childAsync != null) {
        setState(() {
          _child = childAsync;
          _isLoading = false;
        });
      } else if (mounted) {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded,
                color: AppColors.primary),
            onPressed: () => context.pop(),
          ),
        ),
        body: const Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              SkeletonCard(height: 200),
              SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: SkeletonCard(height: 110)),
                  SizedBox(width: 12),
                  Expanded(child: SkeletonCard(height: 110)),
                ],
              ),
              SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: SkeletonCard(height: 100)),
                  SizedBox(width: 12),
                  Expanded(child: SkeletonCard(height: 100)),
                ],
              ),
              SizedBox(height: 16),
              SkeletonCard(height: 150),
              SizedBox(height: 16),
              SkeletonCard(height: 150),
            ],
          ),
        ),
      );
    }

    if (_child == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded,
                color: AppColors.primary),
            onPressed: () => context.pop(),
          ),
        ),
        body: const Center(
          child: Text('Data anak tidak ditemukan'),
        ),
      );
    }

    final child = _child!;
    final ageMonths = child.ageMonths;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded,
              color: AppColors.primary),
          onPressed: () => context.pop(),
        ),
        title: Text(
          child.name,
          style: AppTypography.headlineMedium
              .copyWith(color: AppColors.primary),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
            onPressed: () =>
                context.push(Routes.editChildWithId(child.id)),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded,
                color: Color(0xFFE53935)),
            onPressed: () => _confirmDeleteChild(child),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Child info card ──────────────────────────
            _buildChildInfoCard(child),
            const SizedBox(height: 20),

            // ── Summary cards (Berat Badan + KPSP) ───────
            _buildSummaryCards(child),
            const SizedBox(height: 20),

            // ── Quick actions ────────────────────────────
            _buildQuickActions(child),
            const SizedBox(height: 20),

            // ── Latest measurements ──────────────────────
            _buildLatestMeasurements(child),
            const SizedBox(height: 20),

            // ── Services section ─────────────────────────
            _buildServicesSection(child, ageMonths),
          ],
        ),
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────
  // Child info card
  // ────────────────────────────────────────────────────────────────
  Widget _buildChildInfoCard(ChildModel child) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF0F5),
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.2),
                width: 2,
              ),
            ),
            child: ClipOval(
              child: child.photoUrl != null && child.photoUrl!.isNotEmpty
                  ? Image.network(
                      child.photoUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          AvatarUtils.childAvatar(ageMonths: child.ageMonths),
                    )
                  : AvatarUtils.childAvatar(ageMonths: child.ageMonths),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  child.name,
                  style: AppTypography.headlineSmall.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Usia ${child.ageMonths} bulan',
                  style: AppTypography.bodyMedium
                      .copyWith(color: AppColors.textSecondary),
                ),
                Text(
                  child.isMale ? 'Laki-laki' : 'Perempuan',
                  style: AppTypography.bodySmall
                      .copyWith(color: AppColors.textHint),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────
  // Summary cards — Berat Badan & KPSP Score
  // ────────────────────────────────────────────────────────────────
  Widget _buildSummaryCards(ChildModel child) {
    final recordsAsync = ref.watch(growthHistoryProvider(child.id));
    final kpspAsync = ref.watch(kpspResultProvider(child.id));

    return recordsAsync.when(
      loading: () => Row(
        children: [
          Expanded(child: SkeletonCard(height: 110)),
          const SizedBox(width: 12),
          Expanded(child: SkeletonCard(height: 110)),
        ],
      ),
      error: (error, stack) => const SizedBox.shrink(),
      data: (records) {
        // Urutkan dari terbaru ke terlama
        final sorted = [...records]
          ..sort((a, b) => b.measuredAt.compareTo(a.measuredAt));
        final latest = sorted.isNotEmpty ? sorted.first : null;

        // Sparkline berat badan (urut lama ke baru)
        final weightPoints = _normalizeSparkPoints(
          sorted.reversed.map((r) => r.weightKg.toDouble()).toList(),
        );

        final beratBadge =
            _getStatusLabel(latest?.nutritionalStatus).toUpperCase();
        final isGood = latest?.isGood ?? false;

        return Row(
          children: [
            // ── Kartu Berat Badan ──
            Expanded(
              child: _SummaryCard(
                icon: Icons.monitor_weight_outlined,
                iconBg: const Color(0xFFFFF0EA),
                iconColor: const Color(0xFFC95A2E),
                badge: latest != null ? beratBadge : '-',
                badgeBg: isGood
                    ? const Color(0xFFE8FBF4)
                    : const Color(0xFFFFF3CD),
                badgeTextColor: isGood
                    ? const Color(0xFF1B7A52)
                    : const Color(0xFF8A6200),
                label: 'BERAT BADAN',
                value: latest != null ? '${latest.weightKg} kg' : '- kg',
                sparkPoints: weightPoints,
                sparkColor: const Color(0xFFFF7043),
              ),
            ),
            const SizedBox(width: 12),

            // ── Kartu KPSP Score ──
            Expanded(
              child: kpspAsync.when(
                loading: () => const SkeletonCard(height: 110),
                error: (error, stack) => _buildKpspCard(null),
                data: (kpsp) => _buildKpspCard(kpsp),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildKpspCard(dynamic kpsp) {
    final hasData = kpsp != null;
    final score = hasData ? kpsp.score : null;
    final total = hasData ? kpsp.answers.length : null;
    final isAppropriate = hasData ? kpsp.isAppropriate : false;
    final badge = hasData
        ? (isAppropriate ? 'SESUAI' : kpsp.interpretation.label.toUpperCase())
        : '-';

    // Sparkline dummy 0.5 jika belum ada data
    final List<double> sparkPoints = hasData
        ? <double>[0.3, 0.45, 0.6, 0.7, (score! / (total ?? 10)).clamp(0.0, 1.0).toDouble()]
        : <double>[0.5, 0.5];

    return _SummaryCard(
      icon: Icons.psychology_outlined,
      iconBg: const Color(0xFFE8FBF4),
      iconColor: const Color(0xFF1B7A52),
      badge: badge,
      badgeBg: isAppropriate
          ? const Color(0xFFE8FBF4)
          : const Color(0xFFFFF3CD),
      badgeTextColor: isAppropriate
          ? const Color(0xFF1B7A52)
          : const Color(0xFF8A6200),
      label: 'KPSP SCORE',
      value: hasData ? '$score/${total ?? '-'}' : '-/-',
      sparkPoints: sparkPoints,
      sparkColor: const Color(0xFF1D9E75),
    );
  }

  /// Normalisasi list double ke rentang 0.0–1.0
  List<double> _normalizeSparkPoints(List<double> values) {
    if (values.isEmpty) return [0.5, 0.5];
    if (values.length == 1) return [0.5];
    final min = values.reduce((a, b) => a < b ? a : b);
    final max = values.reduce((a, b) => a > b ? a : b);
    if (max == min) return values.map((_) => 0.5).toList();
    return values.map((v) => (v - min) / (max - min)).toList();
  }

  // ────────────────────────────────────────────────────────────────
  // Quick actions
  // ────────────────────────────────────────────────────────────────
  Widget _buildQuickActions(ChildModel child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Aksi Cepat',
          style: AppTypography.headlineSmall
              .copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _ActionCard(
                icon: Icons.edit_note_rounded,
                label: 'Input Data',
                color: AppColors.secondary,
                bg: AppColors.secondaryContainer,
                onTap: () => context.push(Routes.growthInput),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ActionCard(
                icon: Icons.assignment_turned_in_outlined,
                label: 'KPSP',
                color: AppColors.primary,
                bg: AppColors.primaryContainer,
                onTap: () => context.push(Routes.kpsp),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _ActionCard(
                icon: Icons.show_chart_rounded,
                label: 'Grafik',
                color: AppColors.posyanduColor,
                bg: AppColors.posyanduBg,
                onTap: () => context.push(Routes.growthChart),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ActionCard(
                icon: Icons.history_rounded,
                label: 'Riwayat',
                color: AppColors.puskesmaColor,
                bg: AppColors.puskesmaBg,
                onTap: () => context
                    .push(Routes.growthHistoryWithId(child.id)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => context.push(Routes.result),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryDark,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
            ),
            icon: const Icon(Icons.analytics_outlined),
            label: const Text(
              'Lihat Hasil & Rekomendasi',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ────────────────────────────────────────────────────────────────
  // Latest measurements
  // ────────────────────────────────────────────────────────────────
  Widget _buildLatestMeasurements(ChildModel child) {
    final recordsAsync = ref.watch(growthHistoryProvider(child.id));

    return recordsAsync.when(
      data: (records) {
        // Urutkan dari terbaru ke terlama untuk dapatkan data terakhir
        final sorted = [...records]
          ..sort((a, b) => b.measuredAt.compareTo(a.measuredAt));
        final latest = sorted.isNotEmpty ? sorted.first : null;
        return _buildMeasurementsContent(child, latest);
      },
      loading: () => _buildMeasurementsLoading(),
      error: (e, _) => _buildMeasurementsError(e.toString()),
    );
  }

  Widget _buildMeasurementsContent(ChildModel child, dynamic latest) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pengukuran Terakhir',
            style: AppTypography.headlineSmall
                .copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          if (latest == null)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Column(
                  children: [
                    Icon(
                      Icons.monitor_weight_outlined,
                      size: 40,
                      color: AppColors.textHint.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Belum ada data pengukuran',
                      style: AppTypography.bodyMedium
                          .copyWith(color: AppColors.textHint),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () =>
                          context.push('/growth-input/${child.id}'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                      ),
                      child: const Text('Input Sekarang'),
                    ),
                  ],
                ),
              ),
            )
          else
            Row(
              children: [
                Expanded(
                  child: _MetricBox(
                    label: 'Berat',
                    value: '${latest.weightKg} kg',
                    icon: Icons.monitor_weight_outlined,
                    color: AppColors.secondary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetricBox(
                    label: 'Tinggi',
                    value: '${latest.heightCm} cm',
                    icon: Icons.height_outlined,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetricBox(
                    label: 'Status',
                    value:
                        _getStatusLabel(latest.nutritionalStatus),
                    icon: Icons.check_circle_outline,
                    color: latest.isGood
                        ? AppColors.success
                        : AppColors.warning,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildMeasurementsLoading() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child:
              CircularProgressIndicator(color: AppColors.primary),
        ),
      ),
    );
  }

  Widget _buildMeasurementsError(String error) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text('Error: $error'),
        ),
      ),
    );
  }

  // ────────────────────────────────────────────────────────────────
  // Services section
  // ────────────────────────────────────────────────────────────────
  Widget _buildServicesSection(ChildModel child, int ageMonths) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Layanan',
          style: AppTypography.headlineSmall
              .copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        _ServiceTile(
          icon: Icons.lightbulb_outline_rounded,
          title: 'Tips Hari Ini',
          subtitle: 'Tips stimulasi sesuai usia',
          color: const Color(0xFFFFB300),
          onTap: () {},
        ),
        const SizedBox(height: 10),
        _ServiceTile(
          icon: Icons.restaurant_menu_outlined,
          title: 'Menu Gizi Seimbang',
          subtitle: 'Rekomendasi menu harian',
          color: AppColors.secondary,
          onTap: () => context.go(Routes.balancedNutritionMenu),
        ),
        const SizedBox(height: 10),
        _ServiceTile(
          icon: Icons.soup_kitchen_outlined,
          title: 'Panduan MPASI',
          subtitle: 'Resep makanan tambahan',
          color: AppColors.primary,
          onTap: () => context.go(Routes.mpasiGuide),
        ),
        const SizedBox(height: 10),
        _ServiceTile(
          icon: Icons.local_hospital_outlined,
          title: 'Faskes Terdekat',
          subtitle: 'Puskesmas & Posyandu',
          color: AppColors.puskesmaColor,
          onTap: () {},
        ),
      ],
    );
  }

  // ────────────────────────────────────────────────────────────────
  // Helpers
  // ────────────────────────────────────────────────────────────────
  String _getStatusLabel(String? status) {
    return switch (status) {
      'good' => 'Baik',
      'under' => 'Kurang',
      'severe' => 'Buruk',
      'over' => 'Lebih',
      'obese' => 'Obesitas',
      _ => '-',
    };
  }

  Future<void> _confirmDeleteChild(ChildModel child) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEBEE),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.delete_outline_rounded,
                  color: Color(0xFFE53935),
                  size: 28,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Hapus Data Anak?',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Data "${child.name}" akan dihapus secara permanen.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            vertical: 13),
                        side: const BorderSide(
                            color: Color(0xFFE0D0D8)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(100),
                        ),
                      ),
                      child: const Text(
                        'Batal',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE53935),
                        padding: const EdgeInsets.symmetric(
                            vertical: 13),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(100),
                        ),
                      ),
                      child: const Text(
                        'Hapus',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (confirmed != true || !mounted) return;

    final uid =
        ref.read(authStateProvider).asData?.value?.uid;
    if (uid == null) return;

    final success = await ref
        .read(childNotifierProvider.notifier)
        .deleteChild(uid, child.id);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? '"${child.name}" berhasil dihapus'
              : 'Gagal menghapus. Coba lagi.',
        ),
        backgroundColor:
            success ? AppColors.success : const Color(0xFFE53935),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );

    if (success) {
      final selectedId = ref.read(selectedChildProvider);
      if (selectedId == child.id) {
        ref.read(selectedChildProvider.notifier).state = null;
      }
      context.pop();
    }
  }
}

// ══════════════════════════════════════════════════════════════════
// _SummaryCard — kartu ringkasan dengan sparkline
// ══════════════════════════════════════════════════════════════════
class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String badge;
  final Color badgeBg;
  final Color badgeTextColor;
  final String label;
  final String value;
  final List<double> sparkPoints;
  final Color sparkColor;

  const _SummaryCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.badge,
    required this.badgeBg,
    required this.badgeTextColor,
    required this.label,
    required this.value,
    required this.sparkPoints,
    required this.sparkColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon + Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 18),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: badgeTextColor,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Label
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: Color(0xFFAFA6AA),
              letterSpacing: 0.6,
            ),
          ),

          const SizedBox(height: 3),

          // Value
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: Color(0xFF1C1118),
              letterSpacing: -0.5,
              height: 1.1,
            ),
          ),

          const SizedBox(height: 8),

          // Sparkline
          SizedBox(
            height: 36,
            width: double.infinity,
            child: CustomPaint(
              painter: _SparklinePainter(
                points: sparkPoints,
                color: sparkColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// _SparklinePainter — bezier curve + area fill + dot
// ══════════════════════════════════════════════════════════════════
class _SparklinePainter extends CustomPainter {
  final List<double> points; // nilai 0.0–1.0
  final Color color;

  const _SparklinePainter({required this.points, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    final step = size.width / (points.length - 1);

    // Hitung koordinat y (dibalik karena y=0 di atas)
    double toY(double v) =>
        size.height - (v * size.height * 0.85) - 2;

    // Build garis bezier
    final linePath = Path();
    for (int i = 0; i < points.length; i++) {
      final x = step * i;
      final y = toY(points[i]);
      if (i == 0) {
        linePath.moveTo(x, y);
      } else {
        final prevX = step * (i - 1);
        final prevY = toY(points[i - 1]);
        final cpX = (prevX + x) / 2;
        linePath.cubicTo(cpX, prevY, cpX, y, x, y);
      }
    }

    // Area fill
    final fillPath = Path.from(linePath)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            color.withValues(alpha: 0.18),
            color.withValues(alpha: 0.0),
          ],
        ).createShader(
            Rect.fromLTWH(0, 0, size.width, size.height))
        ..style = PaintingStyle.fill,
    );

    // Garis
    canvas.drawPath(
      linePath,
      Paint()
        ..color = color
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );

    // Titik dot di ujung
    final lastX = step * (points.length - 1);
    final lastY = toY(points.last);
    canvas.drawCircle(Offset(lastX, lastY), 3.5,
        Paint()..color = color);
    canvas.drawCircle(
      Offset(lastX, lastY),
      3.5,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(_SparklinePainter old) =>
      old.points != points || old.color != color;
}

// ══════════════════════════════════════════════════════════════════
// _ActionCard
// ══════════════════════════════════════════════════════════════════
class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color bg;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.bg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// _MetricBox
// ══════════════════════════════════════════════════════════════════
class _MetricBox extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _MetricBox({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: color.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// _ServiceTile
// ══════════════════════════════════════════════════════════════════
class _ServiceTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ServiceTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border:
              Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A0A12),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF888888),
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: color, size: 24),
          ],
        ),
      ),
    );
  }
}