import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/skeleton_loader.dart';
import '../../../../shared/widgets/status_chip.dart';
import '../../../../shared/models/growth_data_model.dart';
import '../../../../core/utils/zscore_calculator.dart';
import '../../../growth/presentation/providers/growth_provider.dart';
import '../../../onboarding/presentation/providers/onboarding_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class GrowthHistoryScreen extends ConsumerStatefulWidget {
  final String childId;

  const GrowthHistoryScreen({super.key, required this.childId});

  @override
  ConsumerState<GrowthHistoryScreen> createState() =>
      _GrowthHistoryScreenState();
}

class _GrowthHistoryScreenState extends ConsumerState<GrowthHistoryScreen> {
  @override
  Widget build(BuildContext context) {
    final recordsAsync = ref.watch(growthHistoryProvider(widget.childId));
    final childDetailAsync = ref.watch(childDetailProvider(widget.childId));
    final child = childDetailAsync.valueOrNull;
    final gender = child?.gender;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.primary,
          ),
          onPressed:
              () =>
                  context.canPop()
                      ? context.pop()
                      : context.go(Routes.childDashboard(widget.childId)),
        ),
        title: Text(
          'Riwayat Pertumbuhan',
          style: AppTypography.headlineMedium.copyWith(
            color: AppColors.primary,
          ),
        ),
        centerTitle: true,
      ),
      body: recordsAsync.when(
        data: (records) {
          // Sort descending by measuredAt (terbaru ke terlama), then by id descending (terbaru diinput ke terlama)
          final sortedRecords = List<GrowthDataModel>.from(records)
            ..sort((a, b) {
              final dateComp = b.measuredAt.compareTo(a.measuredAt);
              if (dateComp != 0) return dateComp;
              return b.id.compareTo(a.id);
            });

          if (sortedRecords.isEmpty) {
            return _buildEmptyState();
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: sortedRecords.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final record = sortedRecords[index];
              return _buildRecordCard(record, gender, child?.birthDate);
            },
          );
        },
        loading:
            () => Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  SkeletonCard(height: 100),
                  const SizedBox(height: 12),
                  SkeletonCard(height: 100),
                  const SizedBox(height: 12),
                  SkeletonCard(height: 100),
                ],
              ),
            ),
        error: (error, _) => Center(child: Text('Error: $error')),
      ),
    );
  }

  void _editRecord(GrowthDataModel record) {
    context.push(
      Routes.growthInput,
      extra: {'recordId': record.id, 'existingData': record},
    );
  }

  Future<void> _deleteRecord(GrowthDataModel record) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Row(
              children: [
                Icon(
                  Icons.delete_outline_rounded,
                  color: Color(0xFF880E4F),
                  size: 28,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Hapus Data Pengukuran?',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
                  ),
                ),
              ],
            ),
            content: Text(
              'Apakah Anda yakin ingin menghapus data pengukuran pada ${DateFormat('dd MMMM yyyy').format(record.measuredAt)}?',
              style: const TextStyle(fontSize: 15),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF880E4F),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Hapus'),
              ),
            ],
          ),
    );

    if (confirm == true) {
      final auth = ref.read(authStateProvider);
      final uid = auth.asData?.value?.uid;

      if (uid != null) {
        await ref
            .read(growthNotifierProvider.notifier)
            .deleteRecord(
              parentUid: uid,
              childId: widget.childId,
              recordId: record.id,
            );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Data berhasil dihapus'),
              backgroundColor: AppColors.success,
            ),
          );
        }
      }
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history_rounded,
            size: 64,
            color: AppColors.textHint.withValues(alpha: 0.4),
          ),
          const SizedBox(height: 16),
          Text(
            'Belum ada data pengukuran',
            style: AppTypography.bodyLarge.copyWith(color: AppColors.textHint),
          ),
          const SizedBox(height: 8),
          Text(
            'Input data pertumbuhan untuk melihat riwayat',
            style: AppTypography.bodySmall.copyWith(color: AppColors.textHint),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordCard(
    GrowthDataModel record,
    String? gender,
    DateTime? birthDate,
  ) {
    // Hitung umur anak saat tanggal pengukuran (bukan umur saat ini)
    int ageAtMeasurement;
    if (birthDate != null) {
      ageAtMeasurement = _calculateAgeInMonths(birthDate, record.measuredAt);
    } else {
      ageAtMeasurement = record.ageMonths;
    }

    double? zscoreWfa = record.zscoreWfa;
    double? zscoreLhfa = record.zscoreLhfa;
    double? zscoreWfl = record.zscoreWfl;

    if (gender != null) {
      // Hitung ulang z-score berdasarkan umur saat pengukuran
      zscoreWfa ??= ZScoreCalculator.instance.calculateZScore(
        indicator: 'BB_per_U',
        gender: gender,
        ageMonths: ageAtMeasurement,
        value: record.weightKg,
      );

      zscoreLhfa ??= ZScoreCalculator.instance.calculateZScore(
        indicator: 'PB_per_U',
        gender: gender,
        ageMonths: ageAtMeasurement,
        value: record.heightCm,
      );

      zscoreWfl ??= ZScoreCalculator.instance.calculateZScoreWeightForHeight(
        gender: gender,
        weightKg: record.weightKg,
        heightCm: record.heightCm,
      );
    }

    String statusBBLabel = 'BB: -';
    ChipStatus statusBBChip = ChipStatus.neutral;

    String statusTBLabel = 'TB: -';
    ChipStatus statusTBChip = ChipStatus.neutral;

    String statusGiziLabel = 'Gizi: -';
    ChipStatus statusGiziChip = ChipStatus.neutral;

    if (zscoreWfa != null) {
      final resBB = ZScoreCalculator.instance.interpretWeightForAge(zscoreWfa);
      statusBBLabel = 'BB: ${_mapNutritionalStatusToLabel(resBB.status)}';
      statusBBChip = _mapNutritionalStatusToChip(resBB.status);
    } else if (record.nutritionalStatus != null &&
        record.nutritionalStatus!.isNotEmpty) {
      statusBBLabel =
          'BB: ${nutritionStatusLabel(record.nutritionalStatus ?? '')}';
      statusBBChip = nutritionStatusToChip(record.nutritionalStatus ?? '');
    }

    if (zscoreLhfa != null) {
      final resTB = ZScoreCalculator.instance.interpretHeightForAge(zscoreLhfa);
      final prefix = ageAtMeasurement >= 24 ? 'TB' : 'PB';
      statusTBLabel = '$prefix: ${_mapNutritionalStatusToLabel(resTB.status)}';
      statusTBChip = _mapNutritionalStatusToChip(resTB.status);
    }

    if (zscoreWfl != null) {
      final resGizi = ZScoreCalculator.instance.interpretWeightForHeight(
        zscoreWfl,
      );
      statusGiziLabel = 'Gizi: ${_mapNutritionalStatusToLabel(resGizi.status)}';
      statusGiziChip = _mapNutritionalStatusToChip(resGizi.status);
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  DateFormat('dd MMM yyyy').format(record.measuredAt),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () => _editRecord(record),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.edit_rounded,
                        size: 18,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => _deleteRecord(record),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.delete_rounded,
                        size: 18,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Flexible(
                child: StatusChip(
                  label: statusGiziLabel,
                  status: statusGiziChip,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          Row(
            children: [
              Expanded(
                child: _MeasurementItem(
                  icon: Icons.monitor_weight_outlined,
                  label: 'Berat',
                  value: '${record.weightKg} kg',
                  color: AppColors.secondary,
                ),
              ),
              Container(width: 1, height: 40, color: AppColors.divider),
              Expanded(
                child: _MeasurementItem(
                  icon: Icons.trending_up_rounded,
                  label: 'Z-Score BB',
                  value: record.zscoreWfa?.toStringAsFixed(1) ?? '-',
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: AppColors.divider, height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _MeasurementItem(
                  icon: Icons.straighten_rounded,
                  label: ageAtMeasurement >= 24 ? 'Tinggi' : 'Panjang',
                  value: '${record.heightCm} cm',
                  color: AppColors.primary,
                ),
              ),
              Container(width: 1, height: 40, color: AppColors.divider),
              Expanded(
                child: _MeasurementItem(
                  icon: Icons.trending_up_rounded,
                  label: ageAtMeasurement >= 24 ? 'Z-Score TB' : 'Z-Score PB',
                  value: record.zscoreLhfa?.toStringAsFixed(1) ?? '-',
                  color: AppColors.primary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: StatusChip(label: statusBBLabel, status: statusBBChip),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatusChip(label: statusTBLabel, status: statusTBChip),
              ),
            ],
          ),

          if (record.headCircCm != null) ...[
            const SizedBox(height: 12),
            const Divider(color: AppColors.divider),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.circle_outlined,
                  size: 14,
                  color: AppColors.textHint,
                ),
                const SizedBox(width: 6),
                Text(
                  'Lingkar Kepala: ${record.headCircCm} cm',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textHint,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  ChipStatus _mapNutritionalStatusToChip(NutritionalStatus status) {
    return switch (status) {
      NutritionalStatus.normal ||
      NutritionalStatus.tallStature => ChipStatus.good,
      NutritionalStatus.underweight ||
      NutritionalStatus.overweightRisk ||
      NutritionalStatus.possibleOverweight ||
      NutritionalStatus.stunted => ChipStatus.warning,
      NutritionalStatus.severelyUnderweight ||
      NutritionalStatus.overweight ||
      NutritionalStatus.obese ||
      NutritionalStatus.severelyStunted ||
      NutritionalStatus.severelyWasted ||
      NutritionalStatus.wasted => ChipStatus.danger,
    };
  }

  String _mapNutritionalStatusToLabel(NutritionalStatus status) {
    return switch (status) {
      NutritionalStatus.severelyUnderweight => 'Sangat Kurang',
      NutritionalStatus.underweight => 'Kurang',
      NutritionalStatus.normal => 'Normal',
      NutritionalStatus.overweightRisk => 'Risiko Lebih',
      NutritionalStatus.overweight => 'Lebih',
      NutritionalStatus.obese => 'Obesitas',
      NutritionalStatus.severelyStunted => 'Sangat Pendek',
      NutritionalStatus.stunted => 'Pendek',
      NutritionalStatus.tallStature => 'Tinggi',
      NutritionalStatus.severelyWasted => 'Sangat Kurang',
      NutritionalStatus.wasted => 'Kurang',
      NutritionalStatus.possibleOverweight => 'Risiko Lebih',
    };
  }

  /// Hitung umur dalam bulan berdasarkan tanggal lahir dan tanggal pengukuran
  int _calculateAgeInMonths(DateTime birthDate, DateTime measurementDate) {
    int years = measurementDate.year - birthDate.year;
    int months = measurementDate.month - birthDate.month;

    if (measurementDate.day < birthDate.day) {
      months--;
    }

    if (months < 0) {
      years--;
      months += 12;
    }

    return years * 12 + months;
  }
}

class _MeasurementItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _MeasurementItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 10, color: AppColors.textHint)),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      ],
    );
  }
}
