import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../../core/theme/app_spacing.dart';
import 'hero_skeleton.dart';

/// Skeleton loading untuk body halaman dashboard.
class BodySkeleton extends StatelessWidget {
  final bool showHero;
  const BodySkeleton({super.key, this.showHero = false});

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    physics: const AlwaysScrollableScrollPhysics(
      parent: BouncingScrollPhysics(),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showHero) const HeroSkeleton(),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 24, AppSpacing.lg, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Shimmer.fromColors(
                baseColor: const Color(0xFFE8D0DC),
                highlightColor: Colors.white,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionHeader(),
                    const SizedBox(height: 14),
                    _childCardSkeleton(),
                    const SizedBox(height: 12),
                    _childCardSkeleton(),
                    const SizedBox(height: 12),
                    _addChildSkeleton(),
                    const SizedBox(height: 32),
                    _sectionHeader(),
                    const SizedBox(height: 14),
                    _tipsCardSkeleton(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _sectionHeader() => Row(
    children: [
      Container(width: 3, height: 16, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4))),
      const SizedBox(width: 8),
      Container(width: 60, height: 12, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4))),
    ],
  );

  Widget _childCardSkeleton() => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
    child: Row(
      children: [
        Container(width: 56, height: 56, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(width: 140, height: 18, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6))),
              const SizedBox(height: 8),
              Container(width: 80, height: 14, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6))),
            ],
          ),
        ),
        const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 28),
      ],
    ),
  );

  Widget _addChildSkeleton() => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
    child: const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.add_circle_outline, color: Colors.white, size: 22),
        SizedBox(width: 8),
        SizedBox(width: 80, height: 14),
      ],
    ),
  );

  Widget _tipsCardSkeleton() => Container(
    height: 160,
    decoration: BoxDecoration(
      color: const Color(0xFF1A0A12),
      borderRadius: BorderRadius.circular(20),
      boxShadow: [BoxShadow(color: const Color(0xFF880E4F).withValues(alpha: 0.25), blurRadius: 20, offset: const Offset(0, 8))],
    ),
    padding: const EdgeInsets.all(18),
    child: Shimmer.fromColors(
      baseColor: Colors.white.withValues(alpha: 0.12),
      highlightColor: Colors.white.withValues(alpha: 0.28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(width: 50, height: 14, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(100))),
            const Spacer(),
            Container(width: 40, height: 10, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4))),
          ]),
          const SizedBox(height: 16),
          Container(width: 180, height: 18, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6))),
          const SizedBox(height: 8),
          Container(width: 240, height: 12, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6))),
          const SizedBox(height: 6),
          Container(width: 200, height: 12, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6))),
        ],
      ),
    ),
  );
}