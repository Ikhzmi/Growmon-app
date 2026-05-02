import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_spacing.dart';

enum AppCardVariant { standard, colored, status }

class AppCard extends StatelessWidget {
  final Widget child;
  final AppCardVariant _variant;
  final Color? headerColor;
  final String? title;
  final IconData? headerIcon;
  final Color? statusColor;
  final EdgeInsets? padding;
  final VoidCallback? onTap;
  final bool elevated;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.elevated = false,
  })  : _variant = AppCardVariant.standard,
        headerColor = null,
        title = null,
        headerIcon = null,
        statusColor = null;

  const AppCard.colored({
    super.key,
    required this.child,
    this.headerColor = AppColors.primaryContainer,
    this.title,
    this.headerIcon,
    this.padding,
    this.onTap,
    this.elevated = false,
  })  : _variant = AppCardVariant.colored,
        statusColor = null;

  const AppCard.status({
    super.key,
    required this.child,
    this.statusColor = AppColors.success,
    this.title,
    this.padding,
    this.onTap,
    this.elevated = false,
  })  : _variant = AppCardVariant.status,
        headerColor = null,
        headerIcon = null;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.xl), // 20dp spec
          boxShadow: elevated ? AppShadows.elevated : AppShadows.card,
          border: _variant == AppCardVariant.status
              ? Border(left: BorderSide(color: statusColor ?? AppColors.success, width: 4))
              : Border.all(color: AppColors.border.withValues(alpha: 0.5), width: 0.8),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_variant == AppCardVariant.colored) ...[
              Container(
                width: double.infinity,
                color: headerColor ?? AppColors.primaryContainer,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                child: Row(
                  children: [
                    if (headerIcon != null) ...[
                      Icon(headerIcon, color: AppColors.primaryDark, size: 20),
                      const SizedBox(width: AppSpacing.sm),
                    ],
                    if (title != null)
                      Text(title!,
                          style: AppTypography.headlineSmall.copyWith(color: AppColors.primaryDark)),
                  ],
                ),
              ),
            ],
            Padding(
              padding: padding ?? AppSpacing.cardPadding,
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}
