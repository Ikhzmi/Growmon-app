import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import 'shimmer_box.dart';

/// Row skeleton dengan avatar bulat + 3 baris teks shimmer.
/// Pakai satu [AnimationController] (biasanya dari screen) untuk shimmer.
class SkeletonRow extends StatelessWidget {
  final AnimationController controller;

  const SkeletonRow({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.border, width: 0.5)),
      ),
      child: Row(
        children: [
          ShimmerBox(
            controller: controller,
            width: 36,
            height: 36,
            shape: BoxShape.circle,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: ShimmerBox(
                        controller: controller,
                        width: double.infinity,
                        height: 16,
                        borderRadius: 4,
                      ),
                    ),
                    const SizedBox(width: 24),
                    ShimmerBox(
                      controller: controller,
                      width: 14,
                      height: 16,
                      borderRadius: 4,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    ShimmerBox(
                      controller: controller,
                      width: 40,
                      height: 14,
                      borderRadius: 4,
                    ),
                    const SizedBox(width: 8),
                    ShimmerBox(
                      controller: controller,
                      width: 65,
                      height: 20,
                      borderRadius: 6,
                    ),
                    const SizedBox(width: 6),
                    ShimmerBox(
                      controller: controller,
                      width: 65,
                      height: 20,
                      borderRadius: 6,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}