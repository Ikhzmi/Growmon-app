import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/models/child_model.dart';
import '../../../../shared/widgets/skeleton_loader.dart';
import '../../../../shared/widgets/app_bottom_nav.dart';
import '../../../onboarding/presentation/providers/onboarding_provider.dart';
import '../../../growth/presentation/providers/growth_provider.dart';

class ChildDashboardScreen extends ConsumerStatefulWidget {
  final String childId;

  const ChildDashboardScreen({super.key, required this.childId});

  @override
  ConsumerState<ChildDashboardScreen> createState() => _ChildDashboardScreenState();
}

class _ChildDashboardScreenState extends ConsumerState<ChildDashboardScreen> {
  ChildModel? _child;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadChildData();
  }

  Future<void> _loadChildData() async {
    try {
      final childAsync = await ref.read(childDetailProvider(widget.childId).future);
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
            icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.primary),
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
            icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.primary),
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
          icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.primary),
          onPressed: () => context.pop(),
        ),
        title: Text(
          child.name,
          style: AppTypography.headlineMedium.copyWith(color: AppColors.primary),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
            onPressed: () => context.push(Routes.editChildWithId(child.id)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Child info card
            _buildChildInfoCard(child),
            const SizedBox(height: 20),

            // Quick actions
            _buildQuickActions(child),
            const SizedBox(height: 20),

            // Latest measurements
            _buildLatestMeasurements(child),
            const SizedBox(height: 20),

            // Services section
            _buildServicesSection(child, ageMonths),
          ],
        ),
      ),
    );
  }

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
          // Avatar
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                child.name.isNotEmpty ? child.name[0].toUpperCase() : '?',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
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
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  child.gender == 'Laki-laki' ? 'Laki-laki' : 'Perempuan',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textHint,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(ChildModel child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Aksi Cepat',
          style: AppTypography.headlineSmall.copyWith(
            fontWeight: FontWeight.w700,
          ),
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
            const SizedBox(height: 12),
            Expanded(
              child: _ActionCard(
                icon: Icons.history_rounded,
                label: 'Riwayat',
                color: AppColors.puskesmaColor,
                bg: AppColors.puskesmaBg,
                onTap: () => context.push(Routes.growthHistoryWithId(child.id)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLatestMeasurements(ChildModel child) {
    final recordsAsync = ref.watch(growthHistoryProvider(child.id));

    return recordsAsync.when(
      data: (records) {
        final latest = records.isNotEmpty ? records.first : null;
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
            style: AppTypography.headlineSmall.copyWith(
              fontWeight: FontWeight.w700,
            ),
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
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textHint,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => context.push('/growth-input/${child.id}'),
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
                    value: _getStatusLabel(latest.nutritionalStatus),
                    icon: Icons.check_circle_outline,
                    color: latest.isGood ? AppColors.success : AppColors.warning,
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
          child: CircularProgressIndicator(color: AppColors.primary),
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

  Widget _buildServicesSection(ChildModel child, int ageMonths) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Layanan',
          style: AppTypography.headlineSmall.copyWith(
            fontWeight: FontWeight.w700,
          ),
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
          icon: Icons.child_care_outlined,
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
}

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
          border: Border.all(color: color.withValues(alpha: 0.2)),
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