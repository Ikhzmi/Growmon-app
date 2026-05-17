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
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(Routes.dashboard);
              }
            },
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const SkeletonCard(height: 200),
              const SizedBox(height: 16),
              Row(
                children: const [
                  Expanded(child: SkeletonCard(height: 110)),
                  SizedBox(width: 12),
                  Expanded(child: SkeletonCard(height: 110)),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: const [
                  Expanded(child: SkeletonCard(height: 100)),
                  SizedBox(width: 12),
                  Expanded(child: SkeletonCard(height: 100)),
                ],
              ),
              const SizedBox(height: 16),
              const SkeletonCard(height: 150),
              const SizedBox(height: 16),
              const SkeletonCard(height: 150),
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
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(Routes.dashboard);
              }
            },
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
      backgroundColor: const Color(0xFFF8F9FA),
      body: CustomScrollView(
        slivers: [
          // ── Modern Sliver App Bar ──────────────────────────
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: AppColors.primary,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(Routes.dashboard);
                }
              },
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined, color: Colors.white),
                onPressed: () => context.push(Routes.editChildWithId(child.id)),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded, color: Colors.white),
                onPressed: () => _confirmDeleteChild(child),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.primary,
                      AppColors.primaryDark,
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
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
                      const SizedBox(height: 16),
                      Text(
                        child.name,
                        style: AppTypography.headlineMedium.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${child.ageMonths} bulan • ${child.isMale ? 'Laki-laki' : 'Perempuan'}',
                          style: AppTypography.bodySmall.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          
          // ── Main Content ──────────────────────────
          SliverToBoxAdapter(
            child: Transform.translate(
              offset: const Offset(0, -20),
              child: Container(
                decoration: const BoxDecoration(
                  color: Color(0xFFF8F9FA),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Summary cards (Berat Badan + KPSP) ───────
                    const SizedBox(height: 8),
                    _buildSummaryCards(child),
                    const SizedBox(height: 24),

                    // ── Quick actions ────────────────────────────
                    _buildQuickActions(child),
                    const SizedBox(height: 24),

                    // ── Services section ─────────────────────────
                    _buildServicesSection(child, ageMonths),
                  ],
                ),
              ),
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
        children: const [
          Expanded(child: SkeletonCard(height: 120)),
          SizedBox(width: 16),
          Expanded(child: SkeletonCard(height: 120)),
        ],
      ),
      error: (error, stack) => const SizedBox.shrink(),
      data: (records) {
        // Urutkan dari terbaru ke terlama
        final sorted = [...records]
          ..sort((a, b) => b.measuredAt.compareTo(a.measuredAt));
        final latest = sorted.isNotEmpty ? sorted.first : null;

        final beratBadge =
            _getStatusLabel(latest?.nutritionalStatus).toUpperCase();
        final isGood = latest?.isGood ?? false;

        return Row(
          children: [
            // ── Kartu Berat Badan ──
            Expanded(
              child: _SummaryCard(
                icon: Icons.monitor_weight_rounded,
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
              ),
            ),
            const SizedBox(width: 16),

            // ── Kartu KPSP Score ──
            Expanded(
              child: kpspAsync.when(
                loading: () => const SkeletonCard(height: 120),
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

    return _SummaryCard(
      icon: Icons.psychology_rounded,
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
    );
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
              .copyWith(fontWeight: FontWeight.w800, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _ActionCard(
                icon: Icons.add_circle_outline_rounded,
                label: 'Input Data',
                color: AppColors.secondary,
                bg: AppColors.secondaryContainer.withValues(alpha: 0.5),
                onTap: () => context.push(Routes.growthInput),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ActionCard(
                icon: Icons.assignment_turned_in_outlined,
                label: 'KPSP',
                color: AppColors.primary,
                bg: AppColors.primaryContainer.withValues(alpha: 0.5),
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
                bg: AppColors.posyanduBg.withValues(alpha: 0.5),
                onTap: () => context.push(Routes.growthChart),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ActionCard(
                icon: Icons.history_rounded,
                label: 'Riwayat',
                color: AppColors.puskesmaColor,
                bg: AppColors.puskesmaBg.withValues(alpha: 0.5),
                onTap: () => context
                    .push(Routes.growthHistoryWithId(child.id)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => context.push(Routes.result),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryDark,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 4,
              shadowColor: AppColors.primaryDark.withValues(alpha: 0.4),
            ),
            icon: const Icon(Icons.analytics_outlined),
            label: const Text(
              'Lihat Hasil & Rekomendasi',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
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
              .copyWith(fontWeight: FontWeight.w800, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 16),
        _ServiceTile(
          icon: Icons.restaurant_menu_rounded,
          title: 'Menu Gizi Seimbang',
          subtitle: 'Rekomendasi menu harian',
          color: AppColors.secondary,
          onTap: () => context.push(Routes.ageSpecificNutrition, extra: ageMonths),
        ),
        const SizedBox(height: 12),
        _ServiceTile(
          icon: Icons.soup_kitchen_rounded,
          title: 'Panduan MPASI',
          subtitle: 'Resep makanan tambahan',
          color: AppColors.primary,
          onTap: () => context.push(Routes.ageSpecificMpasi, extra: ageMonths),
        ),
        const SizedBox(height: 12),
        _ServiceTile(
          icon: Icons.local_hospital_rounded,
          title: 'Faskes Terdekat',
          subtitle: 'Temukan klinik, puskesmas, dll',
          color: AppColors.puskesmaColor,
          onTap: () => context.push(Routes.nearbyFaskes, extra: child),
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
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(Routes.dashboard);
      }
    }
  }
}

// ══════════════════════════════════════════════════════════════════
// _SummaryCard — Modern glassmorphism-inspired summary card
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

  const _SummaryCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.badge,
    required this.badgeBg,
    required this.badgeTextColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(height: 16),
          // Label
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Color(0xFFAFA6AA),
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 6),
          // Value
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: Color(0xFF1C1118),
              letterSpacing: -0.5,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 12),
          // Badge (Responsive)
          SizedBox(
            width: double.infinity,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: badgeTextColor,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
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
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.1)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 10),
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
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.1)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1A0A12),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF888888),
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, color: color.withValues(alpha: 0.5), size: 18),
          ],
        ),
      ),
    );
  }
}