import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_spacing.dart';

enum AppButtonVariant { primary, secondary, outlined, ghost }

class AppButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final IconData? icon;
  final double? width;

  const AppButton._({
    required this.label,
    required this.variant,
    this.onPressed,
    this.isLoading = false,
    this.icon,
    this.width,
    super.key,
  });

  factory AppButton.primary({Key? key, required String label, VoidCallback? onPressed,
      bool isLoading = false, IconData? icon, double? width}) =>
      AppButton._(key: key, label: label, variant: AppButtonVariant.primary,
          onPressed: onPressed, isLoading: isLoading, icon: icon, width: width);

  factory AppButton.secondary({Key? key, required String label, VoidCallback? onPressed,
      bool isLoading = false, IconData? icon}) =>
      AppButton._(key: key, label: label, variant: AppButtonVariant.secondary,
          onPressed: onPressed, isLoading: isLoading, icon: icon);

  factory AppButton.outlined({Key? key, required String label, VoidCallback? onPressed,
      bool isLoading = false, IconData? icon}) =>
      AppButton._(key: key, label: label, variant: AppButtonVariant.outlined,
          onPressed: onPressed, isLoading: isLoading, icon: icon);

  factory AppButton.ghost({Key? key, required String label, VoidCallback? onPressed,
      IconData? icon}) =>
      AppButton._(key: key, label: label, variant: AppButtonVariant.ghost,
          onPressed: onPressed, icon: icon);

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> with SingleTickerProviderStateMixin {
  late final AnimationController _scaleCtrl;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _scaleCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 100),
        lowerBound: 0.96, upperBound: 1.0, value: 1.0);
    _scaleAnim = _scaleCtrl;
  }

  @override
  void dispose() {
    _scaleCtrl.dispose();
    super.dispose();
  }

  Color get _bgColor => switch (widget.variant) {
    AppButtonVariant.primary   => AppColors.primary,
    AppButtonVariant.secondary => AppColors.primaryContainer,
    AppButtonVariant.outlined  => Colors.transparent,
    AppButtonVariant.ghost     => Colors.transparent,
  };

  Color get _fgColor => switch (widget.variant) {
    AppButtonVariant.primary   => Colors.white,
    AppButtonVariant.secondary => AppColors.primaryDark,
    AppButtonVariant.outlined  => AppColors.primary,
    AppButtonVariant.ghost     => AppColors.primary,
  };

  List<BoxShadow> get _shadows => switch (widget.variant) {
    AppButtonVariant.primary => AppShadows.button,
    _ => [],
  };

  Border? get _border => switch (widget.variant) {
    AppButtonVariant.outlined => Border.all(color: AppColors.primary, width: 1.5),
    _ => null,
  };

  // Gradient only for primary
  Gradient? get _gradient => widget.variant == AppButtonVariant.primary
      ? AppColors.primaryGradientH
      : null;

  @override
  Widget build(BuildContext context) {
    final isDisabled = widget.onPressed == null && !widget.isLoading;

    return GestureDetector(
      onTapDown: (_) { if (!isDisabled) _scaleCtrl.reverse(); },
      onTapUp: (_) {
        _scaleCtrl.forward();
        if (!isDisabled && !widget.isLoading) {
          HapticFeedback.lightImpact();
          widget.onPressed?.call();
        }
      },
      onTapCancel: () => _scaleCtrl.forward(),
      child: AnimatedBuilder(
        animation: _scaleAnim,
        builder: (_, child) => Transform.scale(scale: _scaleAnim.value, child: child),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: widget.width ?? double.infinity,
          height: 56, // spec: 56dp
          decoration: BoxDecoration(
            color: isDisabled ? AppColors.border : (widget.variant == AppButtonVariant.primary ? null : _bgColor),
            gradient: isDisabled ? null : _gradient,
            borderRadius: BorderRadius.circular(AppRadius.md), // 14dp spec
            border: _border,
            boxShadow: isDisabled ? [] : _shadows,
          ),
          child: Center(
            child: widget.isLoading
                ? SizedBox(width: 22, height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5, color: _fgColor))
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(widget.icon, color: isDisabled ? AppColors.textHint : _fgColor, size: 20),
                        const SizedBox(width: AppSpacing.sm),
                      ],
                      Text(widget.label,
                          style: AppTypography.labelLarge.copyWith(
                              color: isDisabled ? AppColors.textHint : _fgColor,
                              fontWeight: FontWeight.w700)),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
