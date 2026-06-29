import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';

/// Section header dengan accent bar vertikal (kecil, untuk dashboard).
class SectionHeader extends StatelessWidget {
  final String label;
  final Color accentColor;

  const SectionHeader({super.key, required this.label, required this.accentColor});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 3,
        height: 16,
        decoration: BoxDecoration(
          color: accentColor,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
      const SizedBox(width: 8),
      Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: AppColors.textSecondary,
          letterSpacing: 1.1,
        ),
      ),
    ],
  );
}
