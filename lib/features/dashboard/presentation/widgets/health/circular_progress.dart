import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';

/// Circular progress indicator dengan persentase di tengah.
class CircularProgress extends StatelessWidget {
  final double progress;
  final double size;

  const CircularProgress({super.key, required this.progress, required this.size});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: Stack(
      children: [
        SizedBox(
          width: size,
          height: size,
          child: CircularProgressIndicator(
            value: 1,
            strokeWidth: 8,
            backgroundColor: AppColors.divider,
            valueColor: const AlwaysStoppedAnimation(AppColors.divider),
          ),
        ),
        SizedBox(
          width: size,
          height: size,
          child: CircularProgressIndicator(
            value: progress,
            strokeWidth: 8,
            backgroundColor: Colors.transparent,
            valueColor: AlwaysStoppedAnimation(
              progress >= 1.0 ? AppColors.sageDark : AppColors.primaryDark,
            ),
            strokeCap: StrokeCap.round,
          ),
        ),
        Center(
          child: Text(
            '${(progress * 100).toInt()}%',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.ink),
          ),
        ),
      ],
    ),
  );
}