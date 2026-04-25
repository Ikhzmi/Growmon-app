import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/status_chip.dart';
import '../../../../shared/widgets/skeleton_loader.dart';
import '../../../../shared/mocks/mock_data.dart';

class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _isLoading = true;
  bool _giziExpanded = true;
  bool _stimulasiExpanded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await Future.delayed(
      const Duration(milliseconds: 900),
    ); // TODO: wire recommendationProvider
    if (!mounted) return;
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    // Ambil data dari mock — akan diganti provider saat backend siap
    final child = MockData.children.isNotEmpty ? MockData.children.first : null;
    final growth = MockData.growthRecords.isNotEmpty
        ? MockData.growthRecords.last
        : null;
    final kpsp = MockData.kpspResult;

    // Tampilkan empty state jika belum ada data
    if (child == null || growth == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          elevation: 0,
          leading: GestureDetector(
            onTap: () => context.pop(),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  boxShadow: AppShadows.card,
                ),
                child: const Icon(Icons.arrow_back_ios_rounded, size: 18),
              ),
            ),
          ),
          title: Text(
            'Hasil & Rekomendasi',
            style: AppTypography.headlineMedium,
          ),
        ),
        body: Center(
          child: Padding(
            padding: AppSpacing.screenPadding,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.bar_chart_rounded,
                  size: 72,
                  color: AppColors.primaryContainer,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text('Belum Ada Data', style: AppTypography.headlineMedium),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Input data pertumbuhan anak terlebih dahulu untuk melihat hasil evaluasi',
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xl),
                AppButton.primary(
                  label: '+ Input Data Pertumbuhan',
                  onPressed: () => context.go(Routes.growthInput),
                  icon: Icons.add_rounded,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => context.pop(),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                boxShadow: AppShadows.card,
              ),
              child: const Icon(Icons.arrow_back_ios_rounded, size: 18),
            ),
          ),
        ),
        title: Text('Hasil & Rekomendasi', style: AppTypography.headlineMedium),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded, color: AppColors.primary),
            onPressed: () {}, // TODO: share screenshot
          ),
        ],
      ),
      body: _isLoading
          ? Padding(
              padding: AppSpacing.screenPadding,
              child: Column(
                children: const [
                  SkeletonCard(height: 130),
                  SizedBox(height: AppSpacing.md),
                  SkeletonCard(height: 100),
                  SizedBox(height: AppSpacing.md),
                  SkeletonCard(height: 120),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: AppSpacing.screenPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Text('Hasil Evaluasi', style: AppTypography.headlineLarge),
                  Text(
                    '${child.name} (${child.ageMonths} Bulan)',
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // Card Status Gizi
                  AppCard.colored(
                    headerColor: AppColors.primaryContainer,
                    title: 'Status Gizi',
                    headerIcon: Icons.monitor_weight_outlined,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          children: [
                            Expanded(
                              child: _GrowthMetric(
                                label: 'BB',
                                value: '${growth.weightKg} kg',
                                zscore: growth.zscoreWfa,
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 50,
                              color: AppColors.divider,
                            ),
                            Expanded(
                              child: _GrowthMetric(
                                label: 'TB',
                                value: '${growth.heightCm} cm',
                                zscore: growth.zscoreLhfa,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Center(
                          child: StatusChip(
                            label: 'Gizi Baik ✓',
                            status: ChipStatus.good,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Card Status Perkembangan
                  AppCard.colored(
                    headerColor: AppColors.secondaryContainer,
                    title: 'Status Perkembangan',
                    headerIcon: Icons.psychology_outlined,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: AppSpacing.sm),
                        if (kpsp != null) ...[
                          Row(
                            children: [
                              Text(
                                'Skor KPSP:',
                                style: AppTypography.bodyMedium.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Text(
                                '${kpsp.score} dari 10',
                                style: AppTypography.headlineSmall.copyWith(
                                  color: AppColors.secondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Center(
                            child: StatusChip(
                              label: 'Sesuai Usia ✓',
                              status: ChipStatus.good,
                            ),
                          ),
                        ] else
                          Text(
                            'Belum ada evaluasi KPSP',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textHint,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Rekomendasi Gizi
                  _ExpandableCard(
                    title: '🥗 Rekomendasi Gizi',
                    expanded: _giziExpanded,
                    onToggle: () =>
                        setState(() => _giziExpanded = !_giziExpanded),
                    items: const [
                      'Berikan ASI dan MPASI yang kaya protein dan zat besi',
                      'Sajikan sayuran hijau minimal 2 kali sehari',
                      'Berikan buah-buahan segar sebagai selingan',
                      'Hindari makanan tinggi gula dan garam',
                      'Pastikan asupan makan 3x sehari + 2x selingan',
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Rekomendasi Stimulasi
                  _ExpandableCard(
                    title: '🎯 Rekomendasi Stimulasi',
                    expanded: _stimulasiExpanded,
                    onToggle: () => setState(
                      () => _stimulasiExpanded = !_stimulasiExpanded,
                    ),
                    items: const [
                      'Stimulasi perkembangan anak setiap saat sesering mungkin',
                      'Ajak bermain permainan interaktif seperti petak umpet',
                      'Lakukan latihan berdiri dan berjalan dengan pegangan',
                      'Sering ajak berbicara dan menyebutkan nama benda',
                      'Bacakan cerita pendek sebelum tidur',
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // Banner
                  Container(
                    padding: AppSpacing.cardPadding,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          AppColors.primaryContainer,
                          AppColors.secondaryContainer,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calendar_month_rounded,
                          color: AppColors.primary,
                          size: 24,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            'Lakukan pemeriksaan rutin setiap bulan untuk memantau tumbuh kembang si kecil',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  AppButton.primary(
                    label: '+ Input Data Baru',
                    onPressed: () => context.go(Routes.growthInput),
                    icon: Icons.add_rounded,
                  ),
                  const SizedBox(height: AppSpacing.huge),
                ],
              ),
            ),
    );
  }
}

class _GrowthMetric extends StatelessWidget {
  final String label;
  final String value;
  final double zscore;
  const _GrowthMetric({
    required this.label,
    required this.value,
    required this.zscore,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.labelSmall.copyWith(color: AppColors.textHint),
        ),
        Text(
          value,
          style: AppTypography.headlineSmall.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          'Z: ${zscore.toStringAsFixed(2)}',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    ),
  );
}

class _ExpandableCard extends StatelessWidget {
  final String title;
  final bool expanded;
  final VoidCallback onToggle;
  final List<String> items;

  const _ExpandableCard({
    required this.title,
    required this.expanded,
    required this.onToggle,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: onToggle,
            behavior: HitTestBehavior.opaque,
            child: Row(
              children: [
                Expanded(
                  child: Text(title, style: AppTypography.headlineSmall),
                ),
                Icon(
                  expanded
                      ? Icons.expand_less_rounded
                      : Icons.expand_more_rounded,
                  color: AppColors.textHint,
                ),
              ],
            ),
          ),
          if (expanded) ...[
            const SizedBox(height: AppSpacing.md),
            const Divider(color: AppColors.divider),
            const SizedBox(height: AppSpacing.sm),
            ...items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      margin: const EdgeInsets.only(top: 6, right: 10),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        item,
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
