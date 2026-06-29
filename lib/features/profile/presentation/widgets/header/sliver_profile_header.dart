import 'package:flutter/material.dart';
import '../../../../../core/theme/app_typography.dart';
import 'profile_avatar.dart';
import 'verified_badge.dart';

/// Sliver app bar header untuk profile.
class SliverProfileHeader extends StatelessWidget {
  final String fullName;
  final String? photoUrl;
  final VoidCallback onEdit;

  const SliverProfileHeader({
    super.key,
    required this.fullName,
    required this.photoUrl,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 260,
      pinned: true,
      backgroundColor: const Color(0xFF880E4F),
      automaticallyImplyLeading: false,
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.pin,
        background: ClipRRect(
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(32),
            bottomRight: Radius.circular(32),
          ),
          child: Stack(
            children: [
              Container(
                decoration: const BoxDecoration(color: Color(0xFF880E4F)),
              ),
              Positioned(
                top: -30,
                right: -30,
                child: Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
              ),
              Positioned(
                bottom: 30,
                left: -20,
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.06),
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 48),
                      Center(
                        child: ProfileAvatar(photoUrl: photoUrl, size: 88),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Bunda ${fullName.isEmpty ? '-' : fullName}',
                        style: AppTypography.displayMedium.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      const VerifiedBadge(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      title: Text(
        'Profil Bunda',
        style: AppTypography.headlineMedium.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
      actions: [
        _IconButtonCircle(
          icon: Icons.edit_outlined,
          onTap: onEdit,
          tooltip: 'Edit Profil',
        ),
        const SizedBox(width: 8),
      ],
    );
  }
}

class _IconButtonCircle extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  const _IconButtonCircle({
    required this.icon,
    required this.onTap,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip ?? '',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.2),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
  }
}
