import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_spacing.dart';

class PillOption<T> {
  final T value;
  final String label;
  final IconData? icon;

  const PillOption({required this.value, required this.label, this.icon});
}

class AppPillSelector<T> extends StatelessWidget {
  final String? label;
  final List<PillOption<T>> options;
  final T? selected;
  final void Function(T) onChanged;

  const AppPillSelector({
    super.key,
    this.label,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: AppTypography.labelLarge.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        Row(
          children: options.asMap().entries.map((entry) {
            final opt = entry.value;
            final isSelected = opt.value == selected;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: entry.key < options.length - 1 ? AppSpacing.sm : 0),
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onChanged(opt.value);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 48,
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : AppColors.surfaceAlt,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(
                        color: isSelected ? AppColors.primary : Colors.transparent,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (opt.icon != null) ...[
                          Icon(
                            opt.icon,
                            size: 16,
                            color: isSelected ? Colors.white : AppColors.textSecondary,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                        ],
                        Text(
                          opt.label,
                          style: AppTypography.labelLarge.copyWith(
                            color: isSelected ? Colors.white : AppColors.textSecondary,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
