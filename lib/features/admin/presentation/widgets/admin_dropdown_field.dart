import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/theme/app_spacing.dart';

/// Dropdown field simple dengan style skeleton-ready untuk admin.
///
/// Pakai [AppColors.skeleton] sebagai background default.
class AdminDropdownField extends StatelessWidget {
  const AdminDropdownField({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.skeleton,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          icon: const Icon(Icons.arrow_drop_down, size: 20),
          style: AppTypography.bodySmall.copyWith(color: AppColors.textPrimary),
          items: items
              .map((String item) => DropdownMenuItem<String>(
                    value: item,
                    child: Text(item, style: AppTypography.bodySmall.copyWith(color: AppColors.textPrimary)),
                  ))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}