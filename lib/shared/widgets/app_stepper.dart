import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_spacing.dart';

class AppStepper extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final List<String>? labels;

  const AppStepper({
    super.key,
    required this.currentStep,
    required this.totalSteps,
    this.labels,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(totalSteps * 2 - 1, (index) {
        if (index.isOdd) {
          // Connector line
          final stepIndex = index ~/ 2;
          final isDone = stepIndex < currentStep;
          return Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 2,
              color: isDone ? AppColors.primary : AppColors.divider,
            ),
          );
        }

        final stepIndex = index ~/ 2;
        final isDone = stepIndex < currentStep;
        final isActive = stepIndex == currentStep;

        return Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isDone
                    ? AppColors.primary
                    : isActive
                        ? AppColors.primaryContainer
                        : AppColors.surfaceAlt,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDone || isActive ? AppColors.primary : AppColors.border,
                  width: 2,
                ),
              ),
              child: Center(
                child: isDone
                    ? const Icon(Icons.check_rounded, color: Colors.white, size: 16)
                    : Text(
                        '${stepIndex + 1}',
                        style: AppTypography.labelMedium.copyWith(
                          color: isActive ? AppColors.primary : AppColors.textHint,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
            if (labels != null && stepIndex < labels!.length) ...[
              const SizedBox(height: AppSpacing.xs),
              SizedBox(
                width: 72,
                child: Text(
                  labels![stepIndex],
                  style: AppTypography.labelSmall.copyWith(
                    color: isActive ? AppColors.primary : AppColors.textHint,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        );
      }),
    );
  }
}
