import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_spacing.dart';

enum ChipStatus { good, warning, danger, info, neutral }

class StatusChip extends StatelessWidget {
  final String label;
  final ChipStatus status;

  const StatusChip({
    super.key,
    required this.label,
    required this.status,
  });

  Color get _bgColor => switch (status) {
        ChipStatus.good    => const Color(0xFFE8F5E9),    // light green
        ChipStatus.warning => const Color(0xFFFFF3E0),    // light orange
        ChipStatus.danger  => const Color(0xFFFFEBEE),    // light red
        ChipStatus.info    => const Color(0xFFE3F2FD),    // light blue
        ChipStatus.neutral => AppColors.surfaceAlt,
      };

  Color get _textColor => switch (status) {
        ChipStatus.good    => const Color(0xFF2E7D32),    // dark green
        ChipStatus.warning => const Color(0xFFE65100),    // dark orange
        ChipStatus.danger  => const Color(0xFFC62828),    // dark red
        ChipStatus.info    => AppColors.secondary,
        ChipStatus.neutral => AppColors.textSecondary,
      };

  IconData get _icon => switch (status) {
        ChipStatus.good    => Icons.check_circle_rounded,
        ChipStatus.warning => Icons.warning_amber_rounded,
        ChipStatus.danger  => Icons.error_rounded,
        ChipStatus.info    => Icons.info_rounded,
        ChipStatus.neutral => Icons.circle_outlined,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _bgColor,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon, color: _textColor, size: 12),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: AppTypography.labelSmall.copyWith(
                color: _textColor,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// Helper function untuk mapping dari string status gizi
ChipStatus nutritionStatusToChip(String status) => switch (status) {
      'good'         => ChipStatus.good,
      'under'         => ChipStatus.warning,
      'severe'        => ChipStatus.danger,
      'over'          => ChipStatus.warning,
      'obese'         => ChipStatus.danger,
      'stunted'       => ChipStatus.danger,
      'severelyStunted' => ChipStatus.danger,
      'wasted'        => ChipStatus.warning,
      'severelyWasted'=> ChipStatus.danger,
      _               => ChipStatus.neutral,
    };

String nutritionStatusLabel(String status) => switch (status) {
      'good'         => 'Baik',
      'under'        => 'Kurang',
      'severe'       => 'Buruk',
      'over'         => 'Lebih',
      'obese'        => 'Obesitas',
      'stunted'      => 'Pendek',
      'severelyStunted' => 'Sangat Pendek',
      'wasted'       => 'Kurang',
      'severelyWasted'=> 'Buruk',
      'normal'       => 'Normal',
      'tall'         => 'Tinggi',
      _              => '-',
    };
