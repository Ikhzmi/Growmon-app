import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';

class SkeletonBox extends StatelessWidget {
  final double width;
  final double height;
  final double radius;
  final Color? baseColor;
  final Color? highlightColor;

  const SkeletonBox({
    super.key,
    required this.width,
    required this.height,
    this.radius = AppRadius.md,
    this.baseColor,
    this.highlightColor,
  });

  @override
  Widget build(BuildContext context) {
    final finalBase = baseColor ?? AppColors.surfaceAlt;
    final finalHighlight = highlightColor ?? Colors.white;

    return Shimmer.fromColors(
      baseColor: finalBase,
      highlightColor: finalHighlight,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: finalBase,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}

class SkeletonText extends StatelessWidget {
  final double width;
  final double height;

  const SkeletonText({
    super.key,
    required this.width,
    this.height = 14,
  });

  @override
  Widget build(BuildContext context) => SkeletonBox(
        width: width,
        height: height,
        radius: AppRadius.full,
      );
}

class SkeletonCard extends StatelessWidget {
  final double height;
  final double? width;

  const SkeletonCard({
    super.key,
    required this.height,
    this.width,
  });

  @override
  Widget build(BuildContext context) => SkeletonBox(
        width: width ?? double.infinity,
        height: height,
        radius: AppRadius.lg,
      );
}

class SkeletonAvatar extends StatelessWidget {
  final double size;

  const SkeletonAvatar({super.key, this.size = 48});

  @override
  Widget build(BuildContext context) => SkeletonBox(
        width: size,
        height: size,
        radius: AppRadius.full,
      );
}
