import 'package:flutter/material.dart';

/// Design tokens — Warna (Soft Pink Edition)
/// Sumber: design.md → Design Tokens → Color Palette
class AppColors {
  AppColors._();

  // Primary — Soft Pink
  static const Color primary = Color(0xFFF06292);
  static const Color primaryLight = Color(0xFFF48FB1);
  static const Color primaryDark = Color(0xFFE91E8C);
  static const Color primaryContainer = Color(0xFFFCE4EC);

  // Secondary — Teal
  static const Color secondary = Color(0xFF06D6A0);
  static const Color secondaryLight = Color(0xFF5DE8C3);
  static const Color secondaryContainer = Color(0xFFE6FBF6);

  // Accent — Deep Rose
  static const Color accent = Color(0xFFAD1457);
  static const Color accentContainer = Color(0xFFFCE4EC);

  // Semantic
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFF06292);
  static const Color error = Color(0xFFE91E8C);
  static const Color info = Color(0xFF06D6A0);

  // Neutral (warm pinkish undertone)
  static const Color background = Color(0xFFFFF8FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFFFF0F5);
  static const Color divider = Color(0xFFF5D0DC);
  static const Color border = Color(0xFFEDB8CC);

  // Text
  static const Color textPrimary = Color(0xFF2C1A22);
  static const Color textSecondary = Color(0xFF5A3B48);
  static const Color textHint = Color(0xFF9E7D89);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Z-Score Reference Lines (grafik WHO)
  static const Color zScoreMinus3 = Color(0xFFE91E8C);
  static const Color zScoreMinus2 = Color(0xFFF06292);
  static const Color zScoreMedian = Color(0xFF4CAF50);
  static const Color zScorePlus2 = Color(0xFFF06292);
  static const Color zScorePlus3 = Color(0xFFE91E8C);
  static const Color zScoreData = Color(0xFF06D6A0);
}
