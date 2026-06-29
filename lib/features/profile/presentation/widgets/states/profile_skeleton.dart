import 'package:flutter/material.dart';
import '../../../../../shared/widgets/skeleton_loader.dart';

/// Skeleton loading untuk profile.
class ProfileSkeleton extends StatelessWidget {
  const ProfileSkeleton();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      child: const Column(
        children: [
          Center(child: SkeletonAvatar(size: 112)),
          SizedBox(height: 16),
          SkeletonText(width: 180),
          SizedBox(height: 32),
          SkeletonCard(height: 120),
          SizedBox(height: 20),
          SkeletonCard(height: 140),
          SizedBox(height: 20),
          SkeletonCard(height: 100),
        ],
      ),
    );
  }
}
