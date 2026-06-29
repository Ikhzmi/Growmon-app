import 'package:flutter/material.dart';
import '../../../../../core/theme/app_typography.dart';

/// Bullet warna + label kecil, untuk legend chart.
class LegendDot extends StatelessWidget {
  final String label;
  final Color color;

  const LegendDot({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 4),
        Text(label, style: AppTypography.labelSmall),
      ],
    );
  }
}
