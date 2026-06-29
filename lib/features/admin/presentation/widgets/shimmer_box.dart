import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';

/// Kotak skeleton dengan efek shimmer (gradient animasi).
///
/// Pakai satu [AnimationController] bersama untuk semua shimmer dalam
/// satu layar agar animasi sinkron.
class ShimmerBox extends StatelessWidget {
  final AnimationController controller;
  final double width;
  final double height;
  final double borderRadius;
  final BoxShape shape;

  const ShimmerBox({
    super.key,
    required this.controller,
    required this.width,
    required this.height,
    this.borderRadius = 4,
    this.shape = BoxShape.rectangle,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            shape: shape,
            borderRadius: shape == BoxShape.circle ? null : BorderRadius.circular(borderRadius),
            gradient: LinearGradient(
              begin: Alignment(-1.0 + (2.0 * controller.value), 0),
              end: Alignment(1.0 + (2.0 * controller.value), 0),
              colors: [
                AppColors.skeleton.withValues(alpha: 0.5),
                AppColors.skeleton,
                AppColors.skeleton.withValues(alpha: 0.5),
              ],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
        );
      },
    );
  }
}
