import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';

/// Kartu status kesehatan anak.
/// Gradient dan iconColor berubah sesuai status (normal/warning/severe).
/// Desain sesuai dengan versi 1 (Growmon App Before).
class StatusCard extends StatelessWidget {
  final IconData icon;
  final List<Color>? gradient; // Optional - jika null, gradient dinamis berdasarkan status
  final Color? iconColor; // Optional - jika null, iconColor dinamis berdasarkan status
  final String title;
  final String value;
  final String status;
  final bool isLoading;
  final VoidCallback onTap;

  const StatusCard({
    super.key,
    required this.icon,
    this.gradient,
    this.iconColor,
    required this.title,
    required this.value,
    required this.status,
    required this.isLoading,
    required this.onTap,
  });

  static const _goodStatuses = ['normal', 'good', 'tall'];
  static const _warningStatuses = [
    'underweight',
    'stunted',
    'wasted',
    'possibleOverweight',
    'overweight',
  ];
  static const _severeStatuses = [
    'severe',
    'severelyUnderweight',
    'obese',
    'over',
    'severelyWasted',
    'severelyStunted',
  ];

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

  IconData? get statusIndicatorIcon {
    if (_goodStatuses.contains(status)) return Icons.check_circle_rounded;
    if (_warningStatuses.contains(status)) return Icons.warning_rounded;
    if (_severeStatuses.contains(status)) return Icons.error_rounded;
    return null;
  }

  /// Indicator color dinamis berdasarkan status (sesuai versi 1)
  Color get statusIndicatorColor {
    if (_goodStatuses.contains(status)) return const Color(0xFF4CAF50); // Hijau
    if (_warningStatuses.contains(status)) return const Color(0xFFF57C00); // Orange
    if (_severeStatuses.contains(status)) return const Color(0xFFE11D48); // Merah
    return AppColors.textHint;
  }

  /// Mendapatkan label status berdasarkan title card
  /// BB/U: Berat Badan menurut Umur
  /// PB/U: Panjang/Tinggi Badan menurut Umur
  /// BB/PB: Berat Badan menurut Panjang/Tinggi Badan
  String get statusLabel {
    // Untuk BB/U (Berat Badan)
    if (title == 'BERAT BADAN') {
      return switch (status) {
        'severelyUnderweight' => 'Berat Badan Sangat Kurang', // Z < -3
        'underweight' => 'Berat Badan Kurang', // Z >= -3 && Z < -2
        'normal' => 'Berat Badan Normal', // Z >= -2 && Z <= 1
        'overweight' => 'Risiko Berat Badan Lebih', // Z > 1
        _ => '-',
      };
    }

    // Untuk PB/U atau TB/U (Tinggi Badan)
    if (title == 'PANJANG BADAN' || title == 'TINGGI BADAN') {
      return switch (status) {
        'severelyStunted' => 'Sangat Pendek', // Z < -3
        'stunted' => 'Pendek (Stunted)', // Z >= -3 && Z < -2
        'normal' => 'Normal', // Z >= -2 && Z <= 3
        'tall' => 'Tinggi', // Z > 3
        _ => '-',
      };
    }

    // Default: BB/PB atau BB/TB (Status Gizi)
    return switch (status) {
      'good' => 'Gizi Baik',
      'under' => 'Gizi Kurang',
      'severe' => 'Gizi Buruk',
      'over' => 'Gizi Lebih',
      'obese' => 'Obesitas',
      'normal' => 'Gizi Baik',
      'stunted' => 'Pendek (Stunted)',
      'severelyStunted' => 'Sangat Pendek',
      'tall' => 'Tinggi',
      'wasted' => 'Gizi Kurang',
      'severelyWasted' => 'Gizi Buruk',
      'severelyUnderweight' => 'Berat Badan Sangat Kurang',
      'underweight' => 'Berat Badan Kurang',
      'overweight' => 'Gizi Lebih',
      'possibleOverweight' => 'Berisiko Gizi Lebih',
      _ => '-',
    };
  }

  /// Badge color dinamis berdasarkan status (sesuai versi 1)
  Color get statusBadgeColor => switch (status) {
    'good' || 'normal' || 'tall' => const Color(0xFF4CAF50), // Hijau - Gizi baik
    'underweight' ||
    'stunted' ||
    'wasted' ||
    'possibleOverweight' ||
    'overweight' =>
      const Color(0xFFF57C00), // Orange - Gizi kurang / berisiko
    'over' ||
    'obese' ||
    'severe' ||
    'severelyWasted' ||
    'severelyStunted' ||
    'severelyUnderweight' =>
      const Color(0xFFE11D48), // Merah - Gizi lebih / buruk
    _ => AppColors.textHint,
  };

  @override
  Widget build(BuildContext context) {
    final effectiveGradient = gradient ?? statusGradient;
    final effectiveIconColor = iconColor ?? statusIconColor;
    final badgeColor = statusBadgeColor;
    final indicatorIcon = statusIndicatorIcon;
    final indicatorColor = statusIndicatorColor;

    // Responsive sizing
    final screenWidth = MediaQuery.of(context).size.width;
    final isNarrow = screenWidth < 350;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(isNarrow ? 12 : 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: effectiveGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(AppRadius.xl),
          boxShadow: [
            BoxShadow(
              color: effectiveIconColor.withValues(alpha: 0.2),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon saja, tanpa title di sampingnya (sesuai versi 1)
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(isNarrow ? 8 : 10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        icon,
                        color: effectiveIconColor,
                        size: isNarrow ? 18 : 22,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: isNarrow ? 12 : 16),
                // Title di bawah icon, TANPA Expanded (sesuai versi 1)
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: isNarrow ? 10 : 11,
                    fontWeight: FontWeight.w700,
                    color: effectiveIconColor.withValues(alpha: 0.7),
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: isNarrow ? 22 : 26,
                    fontWeight: FontWeight.w900,
                    color: effectiveIconColor,
                    letterSpacing: -0.5,
                  ),
                ),
                if (status != 'unknown' && statusLabel != '-') ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: badgeColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      statusLabel,
                      style: TextStyle(
                        fontSize: isNarrow ? 9 : 10,
                        fontWeight: FontWeight.w700,
                        color: badgeColor,
                      ),
                    ),
                  ),
                ],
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
                  child: Icon(
                    indicatorIcon,
                    color: Colors.white,
                    size: isNarrow ? 12 : 14,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
