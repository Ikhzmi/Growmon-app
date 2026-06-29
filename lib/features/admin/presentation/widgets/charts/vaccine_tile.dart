import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_typography.dart';
import '../models/vaccine_info.dart';

/// Widget tile untuk menampilkan informasi imunisasi tunggal.
class VaccineTile extends StatelessWidget {
  final VaccineInfo vaccine;
  final bool isGiven;

  const VaccineTile({
    super.key,
    required this.vaccine,
    required this.isGiven,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: vaccine.color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(vaccine.icon, color: vaccine.color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  vaccine.name,
                  style: AppTypography.labelMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  vaccine.disease,
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: isGiven
                      ? AppColors.success.withValues(alpha: 0.15)
                      : AppColors.textHint.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isGiven
                        ? AppColors.success
                        : AppColors.textHint,
                    width: 1.5,
                  ),
                ),
                child: Center(
                  child: Text(
                    isGiven ? '✓' : '✗',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isGiven
                          ? AppColors.success
                          : AppColors.textHint,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                isGiven ? 'Sudah' : 'Belum',
                style: AppTypography.labelSmall.copyWith(
                  color: isGiven
                      ? AppColors.success
                      : AppColors.textHint,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
