import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/avatar_utils.dart';
import '../../../../../shared/models/child_model.dart';

/// Card vertikal untuk menampilkan data anak di dashboard.
class ChildVerticalCard extends StatelessWidget {
  final ChildModel child;
  final VoidCallback onTap;

  const ChildVerticalCard({
    super.key,
    required this.child,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.08), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primaryContainer, width: 1.5),
              ),
              child: ClipOval(
                child: child.photoUrl != null && child.photoUrl!.isNotEmpty
                    ? Image.network(child.photoUrl!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => AvatarUtils.childAvatar(ageMonths: child.ageMonths))
                    : AvatarUtils.childAvatar(ageMonths: child.ageMonths),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(child.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text('Usia ${child.ageMonths} bulan', style: TextStyle(fontSize: 14, color: AppColors.textHint)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: AppColors.textHint, size: 28),
          ],
        ),
      ),
    ),
  );
}