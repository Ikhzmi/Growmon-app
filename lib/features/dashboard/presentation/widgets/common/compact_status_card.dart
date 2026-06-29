import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';

/// Compact status card dengan gradient dan badge status.
/// Gradient berubah sesuai status (normal/warning/severe).
/// Desain sesuai dengan versi 1 (Growmon App Before).
class CompactStatusCard extends StatelessWidget {
  final IconData icon;
  final List<Color>? gradient; // Optional - jika null, gradient dinamis berdasarkan status
  final Color? iconColor; // Optional - jika null, iconColor dinamis berdasarkan status
  final String title;
  final String status;
  final bool isLoading;
  final VoidCallback onTap;

  const CompactStatusCard({
    super.key,
    this.gradient,
    this.iconColor,
    required this.icon,
    required this.title,
    required this.status,
    required this.isLoading,
    required this.onTap,
  });

  static const _goodStatuses = ['normal', 'good', 'tall'];
  static const _warningStatuses = ['underweight', 'stunted', 'wasted', 'possibleOverweight', 'overweight'];
  static const _severeStatuses = ['severe', 'severelyUnderweight', 'obese', 'over', 'severelyWasted', 'severelyStunted'];

  /// Gradient dinamis berdasarkan status (sesuai versi 1)
  List<Color> get statusGradient {
    if (_goodStatuses.contains(status)) {
      return [const Color(0xFFE8F5E9), const Color(0xFFC8E6C9)]; // Hijau muda
    } else if (_warningStatuses.contains(status)) {
      return [const Color(0xFFFFF3E0), const Color(0xFFFFE0B2)]; // Orange muda
    } else if (_severeStatuses.contains(status)) {
      return [const Color(0xFFFFEBEE), const Color(0xFFFFCDD2)]; // Merah muda
    }
    return [const Color(0xFFF5F5F5), const Color(0xFFE0E0E0)]; // Abu-abu
  }

  /// Icon color dinamis berdasarkan status (sesuai versi 1)
  Color get statusIconColor {
    if (_goodStatuses.contains(status)) return const Color(0xFF4CAF50); // Hijau
    if (_warningStatuses.contains(status)) return const Color(0xFFF57C00); // Orange
    if (_severeStatuses.contains(status)) return const Color(0xFFE11D48); // Merah
    return AppColors.textHint;
  }

  /// Indicator color dinamis berdasarkan status (sesuai versi 1)
  Color get statusIndicatorColor {
    if (_goodStatuses.contains(status)) return const Color(0xFF4CAF50); // Hijau
    if (_warningStatuses.contains(status)) return const Color(0xFFF57C00); // Orange
    if (_severeStatuses.contains(status)) return const Color(0xFFE11D48); // Merah
    return AppColors.textHint;
  }

  IconData? get statusIndicatorIcon {
    if (_goodStatuses.contains(status)) return Icons.check_circle_rounded;
    if (_warningStatuses.contains(status)) return Icons.warning_rounded;
    if (_severeStatuses.contains(status)) return Icons.error_rounded;
    return null;
  }

  /// Mendapatkan label status berdasarkan title (untuk Status Gizi BB/PB)
  String get statusLabel {
    // Untuk CompactStatusCard (Status Gizi BB/PB atau BB/TB)
    return switch (status) {
      'normal' => 'Gizi Baik', // Z >= -2 && Z <= 1
      'wasted' => 'Gizi Kurang', // Z >= -3 && Z < -2
      'severelyWasted' => 'Gizi Buruk', // Z < -3
      'possibleOverweight' => 'Berisiko Gizi Lebih', // Z > 1 && Z <= 2
      'overweight' => 'Gizi Lebih', // Z > 2 && Z <= 3
      'obese' => 'Obesitas', // Z > 3
      // Fallback ke status umum jika tidak cocok
      'good' => 'Gizi Baik',
      'under' => 'Gizi Kurang',
      'severe' => 'Gizi Buruk',
      'over' => 'Gizi Lebih',
      'tall' => 'Tinggi',
      'stunted' => 'Pendek',
      'severelyStunted' => 'Sangat Pendek',
      'underweight' => 'Berat Badan Kurang',
      'severelyUnderweight' => 'Berat Badan Sangat Kurang',
      _ => '-',
    };
  }

  /// Badge color dinamis berdasarkan status (sesuai versi 1)
  Color get statusBadgeColor => switch (status) {
    'good' || 'normal' || 'tall' => const Color(0xFF4CAF50), // Hijau - Gizi baik
    'underweight' || 'stunted' || 'wasted' || 'possibleOverweight' || 'overweight' =>
      const Color(0xFFF57C00), // Orange - Gizi kurang / berisiko
    'over' || 'obese' || 'severe' || 'severelyWasted' || 'severelyStunted' || 'severelyUnderweight' =>
      const Color(0xFFE11D48), // Merah - Gizi lebih / buruk
    _ => AppColors.textHint,
  };

  @override
  Widget build(BuildContext context) {
    final currentGradient = gradient ?? statusGradient;
    final currentIconColor = iconColor ?? statusIconColor;
    final badgeColor = statusBadgeColor;
    final indicatorIcon = statusIndicatorIcon;
    final indicatorColor = statusIndicatorColor;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: currentGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(AppRadius.xl),
          boxShadow: [
            BoxShadow(
              color: currentIconColor.withValues(alpha: 0.2),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: currentIconColor, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: currentIconColor.withValues(alpha: 0.7),
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      if (status != 'unknown' && statusLabel != '-') ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: badgeColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            statusLabel,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: badgeColor,
                            ),
                          ),
                        ),
                      ] else ...[
                        const SizedBox(width: 8),
                        Text(
                          isLoading ? 'Memuat...' : '-',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: currentIconColor.withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (indicatorIcon != null)
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: indicatorColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(indicatorIcon, color: Colors.white, size: 14),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
