import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/growmon_data_engine.dart';
import '../../../../core/utils/zscore_calculator.dart';
import '../../../../shared/widgets/app_bottom_nav.dart';
import '../../../../shared/widgets/skeleton_loader.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../onboarding/presentation/providers/onboarding_provider.dart';
import '../providers/growth_provider.dart';

class GrowthChartScreen extends ConsumerStatefulWidget {
  const GrowthChartScreen({super.key});
  @override
  ConsumerState<GrowthChartScreen> createState() => _GrowthChartScreenState();
}

class _GrowthChartScreenState extends ConsumerState<GrowthChartScreen> {
  int _filterIdx = 0;
  final _filters = ['3 Bln', '6 Bln', 'Semua'];
  // Track selected spot per chart type agar tidak saling mempengaruhi
  final Map<String, int?> _selectedSpots = {
    'wfa': null, // BB/Umur
    'lhfa': null, // PB/Umur
    'wfl': null, // BB/PB
  };

  @override
  Widget build(BuildContext context) {
    final selectedChild = ref.watch(selectedChildProvider);

    if (selectedChild == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go(Routes.dashboard);
      });
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 1,
          shadowColor: const Color(0x1AF06292),
          surfaceTintColor: Colors.white,
          automaticallyImplyLeading: false,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.primary),
            onPressed: () => context.pop(),
          ),
          title: Text(
            'Grafik Pertumbuhan',
            style: AppTypography.headlineMedium.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(height: 1, color: const Color(0xFFFCE4EC)),
          ),
        ),
        body: _buildLoadingSkeleton(),
      );
    }

    final childDetailAsync = ref.watch(childDetailProvider(selectedChild));
    final growthHistoryAsync = ref.watch(growthHistoryProvider(selectedChild));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: const Color(0x1AF06292),
        surfaceTintColor: Colors.white,
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.primary),
          onPressed: () => context.canPop() ? context.pop() : context.go(Routes.childDashboard(selectedChild)),
        ),
        title: Text(
          'Grafik Pertumbuhan',
          style: AppTypography.headlineMedium.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFFFCE4EC)),
        ),
      ),

      body: childDetailAsync.when(
        loading: () => _buildLoadingSkeleton(),
        error: (error, stack) => _buildError(context, error.toString()),
        data: (child) {
          if (child == null) {
            return _buildEmpty(context);
          }

          return growthHistoryAsync.when(
            loading: () => _buildLoadingSkeleton(),
            error: (error, stack) => _buildError(context, error.toString()),
            data: (records) {
              if (records.isEmpty) {
                return _buildEmpty(context);
              }

              return _buildContent(context, child, records);
            },
          );
        },
      ),
    );
  }

  List<dynamic> _filterRecords(List<dynamic> records) {
    final now = DateTime.now();
    switch (_filterIdx) {
      case 0:
        return records
            .where((r) => now.difference(r.measuredAt).inDays <= 90)
            .toList();
      case 1:
        return records
            .where((r) => now.difference(r.measuredAt).inDays <= 180)
            .toList();
      default:
        return records;
    }
  }

  Widget _buildLoadingSkeleton() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Column(
        children: const [
          SkeletonCard(height: 50),
          SizedBox(height: AppSpacing.xl),
          Row(
            children: [
              Expanded(child: SkeletonCard(height: 120)),
              SizedBox(width: AppSpacing.md),
              Expanded(child: SkeletonCard(height: 120)),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          SkeletonCard(height: 80),
          SizedBox(height: AppSpacing.xl),
          SkeletonCard(height: 350),
          SizedBox(height: AppSpacing.xl),
          SkeletonCard(height: 350),
        ],
      ),
    );
  }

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
                onPressed: () {
                  final childId = ref.read(selectedChildProvider);
                  if (childId != null) {
                    context.go(Routes.childDashboard(childId));
                  } else {
                    context.go(Routes.dashboard);
                  }
                },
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
                Icons.show_chart_rounded,
                size: 40,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Belum Ada Data Grafik',
              style: AppTypography.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Input data pertumbuhan anak terlebih dahulu untuk melihat grafik',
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
                onPressed: () => context.push(Routes.growthInput),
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

  Widget _buildContent(
    BuildContext context,
    dynamic child,
    List<dynamic> records,
  ) {
    // Sort ASC berdasarkan measuredAt untuk chart (terlama → terbaru)
    final sortedRecords = List.from(records)
      ..sort((a, b) => a.measuredAt.compareTo(b.measuredAt));

    final latestRecord = sortedRecords.isNotEmpty ? sortedRecords.last : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStatusGrid(latestRecord, child),
          const SizedBox(height: AppSpacing.xl),

          _buildChartCard(
            title: 'Grafik BB/Umur',
            records: sortedRecords,
            isWeight: true,
            chartKey: 'wfa',
            yLabels: ['12kg', '10kg', '8kg', '6kg', '4kg'],
            xLabels: ['0m', '3m', '6m', '9m', '12m'],
            dataColor: AppColors.secondary,
            gender: child.gender,
            footerNote: sortedRecords.length >= 2
                ? _getGrowthNote(sortedRecords, true)
                : 'Tambahkan lebih banyak data untuk melihat tren pertumbuhan.',
            footerHighlight: sortedRecords.length >= 2
                ? _getGrowthHighlight(sortedRecords, true)
                : null,
          ),
          if (latestRecord != null)
            _buildStatusBannerBelow(
              zScore: latestRecord.zscoreWfa as double?,
              type: 'BB/U',
              interpretFn: _interpretBBU,
            ),
          const SizedBox(height: AppSpacing.xl),

          _buildChartCard(
            title: child.ageMonths < 24 ? 'Grafik PB/Umur' : 'Grafik TB/Umur',
            records: sortedRecords,
            isWeight: false,
            chartKey: 'lhfa',
            yLabels: ['90cm', '80cm', '70cm', '60cm', '50cm'],
            xLabels: ['0m', '3m', '6m', '9m', '12m'],
            dataColor: AppColors.primary,
            gender: child.gender,
            footerNote:
                sortedRecords.length >= 2
                    ? _getGrowthNote(sortedRecords, false)
                    : 'Tambahkan lebih banyak data untuk melihat tren pertumbuhan.',
            footerHighlight:
                sortedRecords.length >= 2
                    ? _getGrowthHighlight(sortedRecords, false)
                    : null,
          ),
          if (latestRecord != null)
            _buildStatusBannerBelow(
              zScore: latestRecord.zscoreLhfa as double?,
              type: child.ageMonths < 24 ? 'PB/U' : 'TB/U',
              interpretFn: _interpretTBU,
            ),
          const SizedBox(height: AppSpacing.xl),

          _buildBBTBChartCard(
            records: sortedRecords,
            gender: child.gender,
            ageMonths: child.ageMonths,
            footerNote: sortedRecords.length >= 2
                ? _getGrowthNote(sortedRecords, true)
                : 'Tambahkan lebih banyak data untuk melihat tren pertumbuhan.',
            footerHighlight: sortedRecords.length >= 2
                ? _getGrowthHighlight(sortedRecords, true)
                : null,
          ),
          if (latestRecord != null)
            _buildStatusBannerBelow(
              zScore: latestRecord.zscoreWfl as double?,
              type: child.ageMonths < 24 ? 'BB/PB' : 'BB/TB',
              interpretFn: _interpretBBTB,
            ),
          const SizedBox(height: AppSpacing.huge),
        ],
      ),
    );
  }

  double _calculateYInterval(double minY, double maxY, bool isWeight) {
    final range = maxY - minY;
    if (range <= 0) return isWeight ? 2 : 10;
    final idealLabels = 5;
    final rawInterval = range / idealLabels;
    final magnitude = _magnitude(rawInterval);
    final normalized = rawInterval / magnitude;
    double niceInterval;
    if (normalized <= 1) {
      niceInterval = magnitude;
    } else if (normalized <= 2) {
      niceInterval = 2 * magnitude;
    } else if (normalized <= 5) {
      niceInterval = 5 * magnitude;
    } else {
      niceInterval = 10 * magnitude;
    }
    return niceInterval < (isWeight ? 2.0 : 10.0)
        ? (isWeight ? 2.0 : 10.0)
        : niceInterval;
  }

  double _calculateYPosition(double yValue, double minY, double maxY, double chartHeight) {
    if (maxY == minY) return chartHeight / 2;
    final normalizedY = (yValue - minY) / (maxY - minY);
    return chartHeight - (normalizedY * chartHeight);
  }

  double _magnitude(double value) {
    if (value == 0) return 1;
    final abs = value.abs();
    int pow = 0;
    double v = abs;
    while (v >= 10) {
      v /= 10;
      pow++;
    }
    while (v < 1 && pow > -10) {
      v *= 10;
      pow--;
    }
    return _pow10(pow);
  }

  double _pow10(int exp) {
    double result = 1;
    final absExp = exp.abs();
    for (int i = 0; i < absExp; i++) {
      result *= 10;
    }
    return exp < 0 ? 1 / result : result;
  }

  String _getGrowthNote(List<dynamic> records, bool isWeight) {
    if (records.length < 2) return '';
    final latest = records.last;
    final previous = records[records.length - 2];
    final diff =
        isWeight
            ? latest.weightKg - previous.weightKg
            : latest.heightCm - previous.heightCm;
    final unit = isWeight ? 'kg' : 'cm';
    final type = isWeight
        ? 'Berat badan'
        : (latest.ageMonths < 24 ? 'Panjang badan' : 'Tinggi badan');

    if (diff > 0) {
      return '$type si kecil meningkat ${diff.toStringAsFixed(1)}$unit dari pengukuran sebelumnya.';
    } else if (diff < 0) {
      return '$type si kecil menurun ${(-diff).toStringAsFixed(1)}$unit dari pengukuran sebelumnya.';
    } else {
      return '$type si kecil stabil dari pengukuran sebelumnya.';
    }
  }

  String? _getGrowthHighlight(List<dynamic> records, bool isWeight) {
    if (records.length < 2) return null;
    final latest = records.last;
    final previous = records[records.length - 2];
    final diff =
        isWeight
            ? latest.weightKg - previous.weightKg
            : latest.heightCm - previous.heightCm;

    if (diff > 0) {
      return 'Bagus sekali!';
    } else if (diff < 0) {
      return 'Perlu perhatian';
    } else {
      return 'Stabil';
    }
  }

  Widget _buildStatusBannerBelow({
    required double? zScore,
    required String type,
    required _ZInfo Function(double?) interpretFn,
  }) {
    final info = interpretFn(zScore);
    if (zScore == null) return const SizedBox.shrink();

    final icon = _statusIcon(info.color);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 300;
        return Container(
          margin: const EdgeInsets.only(top: AppSpacing.md),
          padding: EdgeInsets.symmetric(
            horizontal: isNarrow ? AppSpacing.md : AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: info.color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: info.color.withValues(alpha: 0.25)),
          ),
          child: isNarrow
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: info.color.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(icon, color: info.color, size: 18),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          'Status $type',
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.textHint,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      info.label,
                      style: AppTypography.headlineSmall.copyWith(
                        color: info.color,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: info.color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      child: Text(
                        'Z = ${zScore.toStringAsFixed(2)}',
                        style: AppTypography.labelSmall.copyWith(
                          color: info.color,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                )
              : Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: info.color.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, color: info.color, size: 18),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Status $type',
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.textHint,
                              fontSize: 10,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            info.label,
                            style: AppTypography.headlineSmall.copyWith(
                              color: info.color,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: info.color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      child: Text(
                        'Z = ${zScore.toStringAsFixed(2)}',
                        style: AppTypography.labelSmall.copyWith(
                          color: info.color,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }

  IconData _statusIcon(Color color) {
    if (color == AppColors.success) return Icons.check_circle_rounded;
    if (color == AppColors.zScoreMinus3) return Icons.error_rounded;
    if (color == AppColors.zScoreMinus2) return Icons.warning_rounded;
    if (color == AppColors.warning) return Icons.info_rounded;
    if (color == AppColors.error) return Icons.dangerous_rounded;
    return Icons.info_outline_rounded;
  }

  Widget _buildRecommendationSection(dynamic latestRecord) {
    final ageMonths = latestRecord.ageMonths as int;
    final zWfa = latestRecord.zscoreWfa as double?;
    final engine = GrowmonDataEngine.instance;

    final nutritionEntry =
        engine.isInitialized ? engine.getNutritionForAge(ageMonths) : null;

    final stimEntry =
        engine.isInitialized ? engine.getStimulasiForAge(ageMonths) : null;

    final statusGuide =
        (engine.isInitialized && zWfa != null)
            ? engine.getStatusGuideFromZScore(zWfa)
            : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: Row(
            children: [
              const Icon(
                Icons.local_dining_rounded,
                color: AppColors.primary,
                size: 18,
              ),
              const SizedBox(width: 6),
              Text(
                'Rekomendasi Gizi & Stimulasi',
                style: AppTypography.headlineSmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),

        if (statusGuide != null) _buildStatusGuideCard(statusGuide),

        if (nutritionEntry != null) ...[
          const SizedBox(height: AppSpacing.md),
          _buildNutritionCard(nutritionEntry, ageMonths),
        ],

        if (stimEntry != null) ...[
          const SizedBox(height: AppSpacing.md),
          _buildStimulationCard(stimEntry),
        ],
      ],
    );
  }

  Widget _buildStatusGuideCard(GrowmonStatusGiziGuide guide) {
    final isNormal = guide.statusKey == 'gizi_baik';
    final cardColor = isNormal ? AppColors.success : AppColors.zScoreMinus2;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: cardColor.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: cardColor.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isNormal
                    ? Icons.verified_rounded
                    : Icons.medical_services_rounded,
                color: cardColor,
                size: 18,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  guide.label,
                  style: AppTypography.headlineSmall.copyWith(
                    color: cardColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ...guide.panduanMakan
              .take(5)
              .map(
                (tip) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '•  ',
                        style: TextStyle(
                          color: cardColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          tip,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textPrimary,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          if (guide.tindakLanjut != null && guide.tindakLanjut!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.priority_high_rounded,
                    color: AppColors.warning,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      guide.tindakLanjut!,
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.warning,
                        fontWeight: FontWeight.w600,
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

  Widget _buildNutritionCard(GrowmonNutritionEntry entry, int ageMonths) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.secondaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.restaurant_rounded,
                  color: AppColors.secondary,
                  size: 16,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Panduan Makan - ${entry.label}',
                      style: AppTypography.headlineSmall.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Usia ${entry.kelompokUsia}',
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.textHint,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(color: AppColors.divider),
          const SizedBox(height: AppSpacing.sm),
          ...entry.tips
              .take(5)
              .map(
                (tip) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('🍽  ', style: TextStyle(fontSize: 12)),
                      Expanded(
                        child: Text(
                          tip,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          if (entry.sumber != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Sumber: ${entry.sumber}',
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.textHint,
                fontStyle: FontStyle.italic,
                fontSize: 9,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStimulationCard(GrowmonStimulasiEntry entry) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.toys_rounded,
                  color: AppColors.primary,
                  size: 16,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Stimulasi - ${entry.label}',
                      style: AppTypography.headlineSmall.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Usia ${entry.kelompokUsia}',
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.textHint,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(color: AppColors.divider),
          const SizedBox(height: AppSpacing.sm),
          ...entry.stimulasi
              .take(8)
              .map(
                (tip) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('🧒  ', style: TextStyle(fontSize: 12)),
                      Expanded(
                        child: Text(
                          tip,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          if (entry.sumber != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Sumber: ${entry.sumber}',
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.textHint,
                fontStyle: FontStyle.italic,
                fontSize: 9,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(_filters.length, (i) {
          final active = i == _filterIdx;
          return Padding(
            padding: EdgeInsets.only(
              right: i < _filters.length - 1 ? AppSpacing.md : 0,
            ),
            child: GestureDetector(
              onTap: () => setState(() => _filterIdx = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: active ? AppColors.primaryContainer : Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  border: Border.all(
                    color: active ? AppColors.primary : AppColors.border,
                  ),
                ),
                child: Text(
                  _filters[i],
                  style: AppTypography.labelLarge.copyWith(
                    color: active ? AppColors.primary : AppColors.textSecondary,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildStatusGrid(dynamic latestRecord, dynamic child) {
    if (latestRecord == null) {
      return _StatusEmptyCard();
    }

    final bbZ = latestRecord.zscoreWfa as double?;
    final bbInfo = _interpretBBU(bbZ);

    final tbZ = latestRecord.zscoreLhfa as double?;
    final tbInfo = _interpretTBU(tbZ);

    final bbtbZ = latestRecord.zscoreWfl as double?;
    final bbtbInfo = _interpretBBTB(bbtbZ);
    final weight = latestRecord.weightKg as double;
    final height = latestRecord.heightCm as double;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: Row(
            children: [
              const Icon(
                Icons.bar_chart_rounded,
                color: AppColors.primary,
                size: 18,
              ),
              const SizedBox(width: 6),
              Text(
                'Interpretasi Status Gizi',
                style: AppTypography.headlineSmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _StatusCard(
                indicatorLabel: 'BB/Umur',
                indicatorDesc: 'Berat Badan menurut Umur',
                zscoreVal: bbZ,
                statusLabel: bbInfo.label,
                statusColor: bbInfo.color,
                icon: Icons.monitor_weight_outlined,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _StatusCard(
                indicatorLabel: child.ageMonths < 24 ? 'PB/Umur' : 'TB/Umur',
                indicatorDesc: child.ageMonths < 24 ? 'Panjang Badan menurut Umur' : 'Tinggi Badan menurut Umur',
                zscoreVal: tbZ,
                statusLabel: tbInfo.label,
                statusColor: tbInfo.color,
                icon: Icons.straighten_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        _StatusCardWide(
          indicatorLabel: child.ageMonths < 24 ? 'BB/PB' : 'BB/TB',
          indicatorDesc: child.ageMonths < 24 ? 'Berat Badan menurut Panjang Badan' : 'Berat Badan menurut Tinggi Badan',
          zscoreVal: bbtbZ,
          statusLabel: bbtbInfo.label,
          statusColor: bbtbInfo.color,
          weight: weight,
          height: height,
        ),
      ],
    );
  }

  _ZInfo _interpretBBU(double? z) {
    if (z == null) return _ZInfo('Belum Ada Data', AppColors.textHint);
    // Z < -3: Berat Badan Sangat Kurang
    if (z < -3) return _ZInfo('Berat Badan\nSangat Kurang', const Color(0xFFE11D48)); // Merah
    // Z >= -3 && Z < -2: Berat Badan Kurang
    if (z < -2) return _ZInfo('Berat Badan\nKurang', const Color(0xFFF57C00)); // Orange
    // Z >= -2 && Z <= 1: Berat Badan Normal
    if (z <= 1) return _ZInfo('Berat Badan\nNormal', const Color(0xFF4CAF50)); // Hijau
    // Z > 1: Risiko Berat Badan Lebih
    return _ZInfo('Risiko Berat\nBadan Lebih', const Color(0xFFF57C00)); // Orange
  }

  _ZInfo _interpretTBU(double? z) {
    if (z == null) return _ZInfo('Belum Ada Data', AppColors.textHint);
    // Z < -3: Sangat Pendek
    if (z < -3) return _ZInfo('Sangat Pendek', const Color(0xFFE11D48)); // Merah
    // Z >= -3 && Z < -2: Pendek (Stunted)
    if (z < -2) return _ZInfo('Pendek\n(Stunted)', const Color(0xFFF57C00)); // Orange
    // Z >= -2 && Z <= 3: Normal
    if (z <= 3) return _ZInfo('Normal', const Color(0xFF4CAF50)); // Hijau
    // Z > 3: Tinggi
    return _ZInfo('Tinggi', const Color(0xFF4CAF50)); // Hijau
  }

  _ZInfo _interpretBBTB(double? z) {
    if (z == null) return _ZInfo('Belum Ada Data', AppColors.textHint);
    // Z < -3: Gizi Buruk
    if (z < -3) return _ZInfo('Gizi Buruk', const Color(0xFFE11D48)); // Merah
    // Z >= -3 && Z < -2: Gizi Kurang
    if (z < -2) return _ZInfo('Gizi Kurang', const Color(0xFFF57C00)); // Orange
    // Z >= -2 && Z <= 1: Gizi Baik
    if (z <= 1) return _ZInfo('Gizi Baik', const Color(0xFF4CAF50)); // Hijau
    // Z > 1 && Z <= 2: Berisiko Gizi Lebih
    if (z <= 2) return _ZInfo('Berisiko\nGizi Lebih', const Color(0xFFF57C00)); // Orange
    // Z > 2 && Z <= 3: Gizi Lebih
    if (z <= 3) return _ZInfo('Gizi Lebih', const Color(0xFFE11D48)); // Merah
    // Z > 3: Obesitas
    return _ZInfo('Obesitas', const Color(0xFFE11D48)); // Merah
  }

  Widget _buildChartCard({
    required String title,
    required List<dynamic> records,
    required bool isWeight,
    required String chartKey,
    required List<String> yLabels,
    required List<String> xLabels,
    required Color dataColor,
    required String gender,
    String? footerNote,
    String? footerHighlight,
  }) {
    if (records.isEmpty) {
      return _buildEmptyChart(title);
    }

    final spots =
        records.asMap().entries.map<FlSpot>((e) {
          final val =
              isWeight
                  ? (e.value.weightKg as double)
                  : (e.value.heightCm as double);
          // Gunakan ageMonths dari record, bukan index
          return FlSpot(e.value.ageMonths.toDouble(), val);
        }).toList();

    final ages = records.map((r) => r.ageMonths as int).toList();
    final minAge = ages.reduce((a, b) => a < b ? a : b);
    final maxAge = ages.reduce((a, b) => a > b ? a : b);

    final refLines = _generateReferenceLines(
      records: records,
      minAge: minAge,
      maxAge: maxAge,
      isWeight: isWeight,
      gender: gender,
    );

    final allYValues = [
      ...spots.map((s) => s.y),
      ...refLines.expand((line) => line.spots.map((s) => s.y)),
    ];
    final maxY = allYValues.reduce((a, b) => a > b ? a : b) * 1.1;
    final minY = allYValues.reduce((a, b) => a < b ? a : b) * 0.9;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.headlineMedium.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(
                  '${records.length} data',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),

          SizedBox(
            height: 220,
            child: Stack(
              children: [
                LineChart(
                  LineChartData(
                    minY: minY,
                    maxY: maxY,
                    clipData: const FlClipData.all(),
                gridData: FlGridData(
                      show: true,
                      drawVerticalLine: true,
                      getDrawingHorizontalLine:
                          (_) => FlLine(
                            color: AppColors.divider,
                            strokeWidth: 1,
                            dashArray: [4, 4],
                          ),
                      getDrawingVerticalLine:
                          (_) => FlLine(
                            color: AppColors.divider,
                            strokeWidth: 1,
                            dashArray: [4, 4],
                          ),
                    ),
                    borderData: FlBorderData(
                      show: true,
                      border: Border(
                        left: BorderSide(color: AppColors.divider, width: 1.5),
                        bottom: BorderSide(color: AppColors.divider, width: 1.5),
                      ),
                    ),
                    titlesData: FlTitlesData(
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 52,
                          interval: _calculateYInterval(minY, maxY, isWeight),
                          getTitlesWidget:
                              (v, _) => Padding(
                                padding: const EdgeInsets.only(right: 4),
                                child: Text(
                                  isWeight
                                      ? '${v.toStringAsFixed(0)}kg'
                                      : '${v.toStringAsFixed(0)}cm',
                                  style: AppTypography.labelSmall.copyWith(
                                    color: AppColors.textHint,
                                    fontSize: 9,
                                  ),
                                ),
                              ),
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          interval: 1,
                          getTitlesWidget: (v, _) {
                            // v adalah ageMonths dari spots
                            final age = v.toInt();
                            // Cek apakah ada record dengan ageMonths ini
                            if (!records.any((r) => r.ageMonths == age)) {
                              return const SizedBox.shrink();
                            }
                            return Text(
                              '${age}b',
                              style: AppTypography.labelSmall.copyWith(
                                color: AppColors.textHint,
                                fontSize: 9,
                              ),
                            );
                          },
                        ),
                      ),
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                    ),
                lineTouchData: LineTouchData(
                      touchCallback: (event, response) {
                        if (event is FlTapUpEvent || event is FlPanEndEvent || event is FlLongPressEnd) {
                          setState(() => _selectedSpots[chartKey] = null);
                        }
                        // Deteksi titik yang diklik berdasarkan posisi X (ageMonths)
                        if (response != null && response.lineBarSpots != null && response.lineBarSpots!.isNotEmpty) {
                          final touchedSpot = response.lineBarSpots!.first;
                          if (event is FlTapDownEvent || event is FlPanDownEvent) {
                            final targetAge = touchedSpot.x.toInt();
                            final matchingIndex = records.indexWhere((r) => r.ageMonths == targetAge);
                            if (matchingIndex != -1) {
                              setState(() => _selectedSpots[chartKey] = matchingIndex);
                            }
                          }
                        }
                      },
                      touchTooltipData: LineTouchTooltipData(
                        getTooltipColor: (_) => AppColors.textPrimary,
                        tooltipRoundedRadius: 8,
                        fitInsideHorizontally: true,
                        fitInsideVertically: true,
                        getTooltipItems:
                            (spots) =>
                                spots.map((s) {
                                  if (s.barIndex != 0) return null;
                                  // Cari record yang sesuai dengan ageMonths
                                  final targetAge = s.x.toInt();
                                  final recordIdx = records.indexWhere((r) => r.ageMonths == targetAge);
                                  if (recordIdx == -1) return null;
                                  final record = records[recordIdx];
                                  final unit = isWeight ? 'kg' : 'cm';
                                  final age = record.ageMonths;
                                  final value = s.y.toStringAsFixed(1).replaceAll('.', ',');
                                  final date = record.measuredAt as DateTime;
                                  final dateStr = DateFormat('dd MMM', 'id_ID').format(date);
                                  return LineTooltipItem(
                                    '${age}b\n$value $unit\n($dateStr)',
                                    AppTypography.labelMediumSafe(Colors.white),
                                  );
                                }).toList(),
                      ),
                    ),
                lineBarsData: [
                      LineChartBarData(
                        spots: spots,
                        isCurved: true,
                        color: dataColor,
                        barWidth: 3.5,
                        dotData: FlDotData(
                          show: true,
                          getDotPainter:
                              (_, __, ___, i) => FlDotCirclePainter(
                                radius: i == spots.length - 1 ? 6 : 4,
                                color: dataColor,
                                strokeWidth: 2,
                                strokeColor: Colors.white,
                              ),
                        ),
                        belowBarData: BarAreaData(
                          show: true,
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              dataColor.withValues(alpha: 0.15),
                              dataColor.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                      ...refLines,
                    ],
                  ),
                ),
                // Label di luar sumbu Y saat titik diklik
                if (_selectedSpots[chartKey] != null && _selectedSpots[chartKey]! < spots.length)
                  Positioned(
                    left: -2,
                    top: _calculateYPosition(spots[_selectedSpots[chartKey]!].y, minY, maxY, 220) - 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: dataColor,
                        borderRadius: BorderRadius.circular(6),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        '${spots[_selectedSpots[chartKey]!].y.toStringAsFixed(1).replaceAll('.', ',')} ${isWeight ? 'kg' : 'cm'}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            children: [
              _legendItem(
                AppColors.zScoreMinus3,
                isWeight ? '-3SD (Sangat Kurang)' : '-3SD (Sangat Pendek)',
                dashed: true,
              ),
              _legendItem(
                AppColors.zScoreMinus2,
                isWeight ? '-2SD (Kurang)' : '-2SD (Pendek)',
                dashed: true,
              ),
              _legendItem(
                AppColors.zScoreMedian,
                isWeight ? 'Median (Normal)' : 'Median (Normal)',
                dashed: false,
              ),
              _legendItem(
                AppColors.zScorePlus2,
                isWeight ? '+2SD (Berat Lebih)' : '+2SD (Tinggi)',
                dashed: true,
              ),
              _legendItem(
                const Color(0xFFF48FB1),
                isWeight ? '+3SD (Berat Sangat Lebih)' : '+3SD (Sangat Tinggi)',
                dashed: true,
              ),
              _legendItem(dataColor, 'Data Anak', dashed: false, thick: true),
            ],
          ),

          if (footerNote != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Icon(
                      isWeight
                          ? Icons.monitor_weight_outlined
                          : Icons.straighten_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          footerNote,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        if (footerHighlight != null)
                          Text(
                            footerHighlight,
                            style: AppTypography.labelSmall.copyWith(
                              color: const Color(0xFF007152),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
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

  Widget _buildBBTBChartCard({
    required List<dynamic> records,
    required String gender,
    required int ageMonths,
    String? footerNote,
    String? footerHighlight,
  }) {
    if (records.isEmpty) return _buildEmptyChart(ageMonths < 24 ? 'Grafik BB/PB' : 'Grafik BB/TB');
    const dataColor = Color(0xFF5C6BC0);

    final spots = records.asMap().entries.map<FlSpot>((e) {
      return FlSpot(e.value.ageMonths.toDouble(), e.value.weightKg as double);
    }).toList();

    final refLines = _generateBBTBReferenceLines(records: records, gender: gender);

    final allY = [
      ...spots.map((s) => s.y),
      ...refLines.expand((l) => l.spots.map((s) => s.y)),
    ];
    final maxY = allY.reduce((a, b) => a > b ? a : b) * 1.1;
    final minY = allY.reduce((a, b) => a < b ? a : b) * 0.9;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(color: Color(0x0DAD2B57), blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  ageMonths < 24 ? 'Grafik BB/PB' : 'Grafik BB/TB',
                  style: AppTypography.headlineMedium.copyWith(color: AppColors.textPrimary),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEDE7F6),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(
                  '${records.length} data',
                  style: AppTypography.labelSmall.copyWith(
                    color: dataColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            height: 220,
            child: Stack(
              children: [
                LineChart(
                  LineChartData(
                    minY: minY,
                    maxY: maxY,
                    clipData: const FlClipData.all(),
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: true,
                      getDrawingHorizontalLine: (_) =>
                          FlLine(color: AppColors.divider, strokeWidth: 1, dashArray: [4, 4]),
                      getDrawingVerticalLine: (_) =>
                          FlLine(color: AppColors.divider, strokeWidth: 1, dashArray: [4, 4]),
                    ),
                    borderData: FlBorderData(
                      show: true,
                      border: Border(
                        left: BorderSide(color: AppColors.divider, width: 1.5),
                        bottom: BorderSide(color: AppColors.divider, width: 1.5),
                      ),
                    ),
                    titlesData: FlTitlesData(
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 52,
                          interval: _calculateYInterval(minY, maxY, true),
                          getTitlesWidget: (v, _) => Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: Text(
                              '${v.toStringAsFixed(0)}kg',
                              style: AppTypography.labelSmall.copyWith(
                                color: AppColors.textHint,
                                fontSize: 9,
                              ),
                            ),
                          ),
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          interval: 1,
                          getTitlesWidget: (v, _) {
                            final age = v.toInt();
                            final recordIdx = records.indexWhere((r) => r.ageMonths == age);
                            if (recordIdx == -1) return const SizedBox.shrink();
                            final h = records[recordIdx].heightCm as double;
                            return Text(
                              '${h.toStringAsFixed(0)}cm',
                              style: AppTypography.labelSmall.copyWith(
                                color: AppColors.textHint,
                                fontSize: 9,
                              ),
                            );
                          },
                        ),
                      ),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    lineTouchData: LineTouchData(
                      touchCallback: (event, response) {
                        // Deteksi titik yang diklik berdasarkan posisi X (ageMonths)
                        if (response != null && response.lineBarSpots != null && response.lineBarSpots!.isNotEmpty) {
                          final touchedSpot = response.lineBarSpots!.first;
                          if (event is FlTapDownEvent || event is FlPanDownEvent) {
                            final targetAge = touchedSpot.x.toInt();
                            final matchingIndex = records.indexWhere((r) => r.ageMonths == targetAge);
                            if (matchingIndex != -1) {
                              setState(() => _selectedSpots['wfl'] = matchingIndex);
                            }
                          }
                        }
                        if (event is FlTapUpEvent || event is FlPanEndEvent || event is FlLongPressEnd) {
                          setState(() => _selectedSpots['wfl'] = null);
                        }
                      },
                      touchTooltipData: LineTouchTooltipData(
                        getTooltipColor: (_) => AppColors.textPrimary,
                        tooltipRoundedRadius: 8,
                        fitInsideHorizontally: true,
                        fitInsideVertically: true,
                        getTooltipItems: (touchedSpots) => touchedSpots.map((s) {
                          if (s.barIndex != 0) return null;
                          // Cari record berdasarkan ageMonths
                          final targetAge = s.x.toInt();
                          final recordIdx = records.indexWhere((r) => r.ageMonths == targetAge);
                          if (recordIdx == -1) return null;
                          final record = records[recordIdx];
                          final h = record.heightCm as double;
                          final val = s.y.toStringAsFixed(1).replaceAll('.', ',');
                          final date = record.measuredAt as DateTime;
                          final dateStr = DateFormat('dd MMM', 'id_ID').format(date);
                          return LineTooltipItem(
                            '${h.toStringAsFixed(1)}cm\n$val kg\n($dateStr)',
                            AppTypography.labelMediumSafe(Colors.white),
                          );
                        }).toList(),
                      ),
                    ),
                    lineBarsData: [
                      LineChartBarData(
                        spots: spots,
                        isCurved: true,
                        color: dataColor,
                        barWidth: 3.5,
                        dotData: FlDotData(
                          show: true,
                          getDotPainter: (_, __, ___, i) => FlDotCirclePainter(
                            radius: i == spots.length - 1 ? 6 : 4,
                            color: dataColor,
                            strokeWidth: 2,
                            strokeColor: Colors.white,
                          ),
                        ),
                        belowBarData: BarAreaData(
                          show: true,
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              dataColor.withValues(alpha: 0.15),
                              dataColor.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                      ...refLines,
                    ],
                  ),
                ),
                // Label di luar sumbu Y saat titik diklik (BB/PB)
                if (_selectedSpots['wfl'] != null && _selectedSpots['wfl']! < spots.length)
                  Positioned(
                    left: -2,
                    top: _calculateYPosition(spots[_selectedSpots['wfl']!].y, minY, maxY, 220) - 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: dataColor,
                        borderRadius: BorderRadius.circular(6),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        '${spots[_selectedSpots['wfl']!].y.toStringAsFixed(1).replaceAll('.', ',')} kg',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            children: [
              _legendItem(AppColors.zScoreMinus3, '-3SD (Gizi Buruk)', dashed: true),
              _legendItem(AppColors.zScoreMinus2, '-2SD (Gizi Kurang)', dashed: true),
              _legendItem(AppColors.zScoreMedian, 'Median (Normal)', dashed: false),
              _legendItem(AppColors.zScorePlus2, '+2SD (Gizi Lebih)', dashed: true),
              _legendItem(const Color(0xFFF48FB1), '+3SD (Obesitas)', dashed: true),
              _legendItem(dataColor, 'Data Anak', dashed: false, thick: true),
            ],
          ),
          if (footerNote != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Icon(Icons.scale_rounded, color: dataColor, size: 20),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          footerNote,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        if (footerHighlight != null)
                          Text(
                            footerHighlight,
                            style: AppTypography.labelSmall.copyWith(
                              color: const Color(0xFF007152),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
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

  List<LineChartBarData> _generateBBTBReferenceLines({
    required List<dynamic> records,
    required String gender,
  }) {
    final zscore = ZScoreCalculator.instance;
    const sdKeys = ['minus3SD', 'minus2SD', 'median', 'plus2SD', 'plus3SD'];
    final colors = {
      'minus3SD': AppColors.zScoreMinus3,
      'minus2SD': AppColors.zScoreMinus2,
      'median': AppColors.zScoreMedian,
      'plus2SD': AppColors.zScorePlus2,
      'plus3SD': const Color(0xFFF48FB1),
    };
    final isFemale = gender.trim().toLowerCase().startsWith('p') || gender.trim().toLowerCase() == 'female';
    final genderCode = isFemale ? 'P' : 'L';

    final List<LineChartBarData> lines = [];
    for (final sdKey in sdKeys) {
      final spots = <FlSpot>[];
      for (int i = 0; i < records.length; i++) {
        final h = records[i].heightCm as double;
        final age = records[i].ageMonths as int;
        final val = zscore.getWflReferenceValue(h, genderCode, sdKey);
        if (val != null) spots.add(FlSpot(age.toDouble(), val));
      }
      if (spots.isNotEmpty) {
        lines.add(LineChartBarData(
          spots: spots,
          isCurved: true,
          color: colors[sdKey] ?? AppColors.textHint,
          barWidth: sdKey == 'median' ? 2 : 1.5,
          dotData: const FlDotData(show: false),
          dashArray: sdKey == 'median' ? null : [4, 4],
        ));
      }
    }
    return lines;
  }

  Widget _buildEmptyChart(String title) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: AppTypography.headlineMedium.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const Icon(
            Icons.show_chart_rounded,
            size: 48,
            color: AppColors.textHint,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Belum ada data untuk ditampilkan',
            style: AppTypography.bodySmall.copyWith(color: AppColors.textHint),
          ),
        ],
      ),
    );
  }

  List<LineChartBarData> _generateReferenceLines({
    required List<dynamic> records,
    required int minAge,
    required int maxAge,
    required bool isWeight,
    required String gender,
  }) {
    final engine = GrowmonDataEngine.instance;
    if (!engine.isInitialized) return [];

    final List<LineChartBarData> lines = [];
    final sdKeys = ['minus3SD', 'minus2SD', 'median', 'plus2SD', 'plus3SD'];
    final colors = {
      'minus3SD': AppColors.zScoreMinus3,
      'minus2SD': AppColors.zScoreMinus2,
      'median': AppColors.zScoreMedian,
      'plus2SD': AppColors.zScorePlus2,
      'plus3SD': const Color(0xFFF48FB1),
    };

    for (final sdKey in sdKeys) {
      final spots = <FlSpot>[];

      for (int i = 0; i < records.length; i++) {
        final age = records[i].ageMonths as int;
        final value = _getWHOValue(age, sdKey, isWeight, gender);
        if (value != null) {
          spots.add(FlSpot(age.toDouble(), value));
        }
      }

      if (spots.isNotEmpty) {
        lines.add(
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: colors[sdKey] ?? AppColors.textHint,
            barWidth: sdKey == 'median' ? 2 : 1.5,
            dotData: const FlDotData(show: false),
            dashArray: sdKey == 'median' ? null : [4, 4],
          ),
        );
      }
    }

    return lines;
  }

  double? _getWHOValue(
    int ageMonths,
    String sdKey,
    bool isWeight,
    String gender,
  ) {
    final engine = GrowmonDataEngine.instance;
    if (!engine.isInitialized) return null;

    try {
      final isFemale = gender.trim().toLowerCase().startsWith('p') || gender.trim().toLowerCase() == 'female';
      final genderKey = isFemale ? 'perempuan' : 'laki_laki';
      final typeKey = isWeight ? 'BB_per_U' : 'PB_per_U';

      final data =
          engine.rawData['standar_antropometri']?[genderKey]?[typeKey]?['data'];
      if (data == null) return null;

      for (final entry in data) {
        if (entry['umur_bulan'] == ageMonths) {
          return (entry[sdKey] as num?)?.toDouble();
        }
      }
    } catch (e) {
    }
    return null;
  }

  Widget _legendItem(
    Color color,
    String label, {
    bool dashed = false,
    bool thick = false,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: thick ? 16 : 12,
          height: thick ? 6 : 4,
          child:
              dashed
                  ? CustomPaint(painter: _DashPainter(color: color))
                  : DecoratedBox(
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppTypography.labelSmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

// NOTE: ChartLegendItem class removed - using _ZInfo instead (sesuai versi 1)

class _StatusEmptyCard extends StatelessWidget {
  const _StatusEmptyCard();
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: AppColors.textHint,
            size: 20,
          ),
          const SizedBox(width: AppSpacing.md),
          Text(
            'Belum ada data pengukuran. Input data terlebih dahulu.',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  final String indicatorLabel;
  final String indicatorDesc;
  final double? zscoreVal;
  final String statusLabel;
  final Color statusColor;
  final IconData icon;

  const _StatusCard({
    required this.indicatorLabel,
    required this.indicatorDesc,
    required this.zscoreVal,
    required this.statusLabel,
    required this.statusColor,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(
          color:
              zscoreVal == null
                  ? AppColors.border
                  : statusColor.withValues(alpha: 0.35),
          width: zscoreVal == null ? 1 : 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: statusColor.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: statusColor, size: 16),
              const SizedBox(width: 4),
              Text(
                indicatorLabel,
                style: AppTypography.labelMedium.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            indicatorDesc,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.textHint,
              fontSize: 9,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            statusLabel.replaceAll('\n', ' '),
            style: AppTypography.headlineLarge.copyWith(
              color: statusColor,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.full),
              border: Border.all(color: statusColor.withValues(alpha: 0.3)),
            ),
            child: Text(
              zscoreVal != null ? 'Z = ${zscoreVal!.toStringAsFixed(2)}' : 'Z = -',
              style: AppTypography.labelSmall.copyWith(
                color: statusColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusCardWide extends StatelessWidget {
  final String indicatorLabel;
  final String indicatorDesc;
  final double? zscoreVal;
  final String statusLabel;
  final Color statusColor;
  final double weight;
  final double height;

  const _StatusCardWide({
    required this.indicatorLabel,
    required this.indicatorDesc,
    required this.zscoreVal,
    required this.statusLabel,
    required this.statusColor,
    required this.weight,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(
          color:
              zscoreVal == null
                  ? AppColors.border
                  : statusColor.withValues(alpha: 0.35),
          width: zscoreVal == null ? 1 : 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: statusColor.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.scale_rounded, color: statusColor, size: 16),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        indicatorLabel,
                        style: AppTypography.labelMedium.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  indicatorDesc,
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.textHint,
                    fontSize: 9,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${weight.toStringAsFixed(1)} kg',
                        style: AppTypography.headlineSmall.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextSpan(
                        text: '  /  ${height.toStringAsFixed(1)} cm',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                zscoreVal != null
                    ? 'Z = ${zscoreVal!.toStringAsFixed(2)}'
                    : '– –',
                style: AppTypography.headlineLarge.copyWith(
                  color: zscoreVal != null ? statusColor : AppColors.textHint,
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: statusColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      statusLabel.replaceAll('\n', ' '),
                      style: AppTypography.labelSmall.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Helper class untuk info interpretasi Z-score (sesuai versi 1)
class _ZInfo {
  final String label;
  final Color color;
  const _ZInfo(this.label, this.color);
}

class _DashPainter extends CustomPainter {
  final Color color;
  const _DashPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = color
          ..strokeWidth = 1.5;
    double x = 0;
    while (x < size.width) {
      canvas.drawLine(
        Offset(x, size.height / 2),
        Offset((x + 4).clamp(0, size.width), size.height / 2),
        paint,
      );
      x += 8;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}