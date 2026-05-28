import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Fallback font family jika Google Fonts gagal dimuat
const _fallbackFont = 'Roboto';

/// Growmon Typography — Plus Jakarta Sans
class AppTypography {
  AppTypography._();

  static TextStyle get displayLarge => GoogleFonts.plusJakartaSans(
        fontSize: 32, fontWeight: FontWeight.w800, height: 1.15,
        letterSpacing: -0.8, color: AppColors.textPrimary);

  static TextStyle get displayMedium => GoogleFonts.plusJakartaSans(
        fontSize: 26, fontWeight: FontWeight.w800, height: 1.2,
        letterSpacing: -0.5, color: AppColors.textPrimary);

  static TextStyle get displaySmall => GoogleFonts.plusJakartaSans(
        fontSize: 22, fontWeight: FontWeight.w700, height: 1.25,
        letterSpacing: -0.3, color: AppColors.textPrimary);

  static TextStyle get headlineLarge => GoogleFonts.plusJakartaSans(
        fontSize: 20, fontWeight: FontWeight.w700, height: 1.35,
        color: AppColors.textPrimary);

  static TextStyle get headlineMedium => GoogleFonts.plusJakartaSans(
        fontSize: 18, fontWeight: FontWeight.w700, height: 1.35,
        color: AppColors.textPrimary);

  static TextStyle get headlineSmall => GoogleFonts.plusJakartaSans(
        fontSize: 16, fontWeight: FontWeight.w600, height: 1.4,
        color: AppColors.textPrimary);

  static TextStyle get bodyLarge => GoogleFonts.plusJakartaSans(
        fontSize: 16, fontWeight: FontWeight.w400, height: 1.55,
        color: AppColors.textPrimary);

  static TextStyle get bodyMedium => GoogleFonts.plusJakartaSans(
        fontSize: 14, fontWeight: FontWeight.w400, height: 1.55,
        color: AppColors.textPrimary);

  static TextStyle get bodySmall => GoogleFonts.plusJakartaSans(
        fontSize: 12, fontWeight: FontWeight.w400, height: 1.5,
        color: AppColors.textSecondary);

  static TextStyle get labelLarge => GoogleFonts.plusJakartaSans(
        fontSize: 15, fontWeight: FontWeight.w600, height: 1.3,
        color: AppColors.textPrimary);

  static TextStyle get labelMedium => GoogleFonts.plusJakartaSans(
        fontSize: 13, fontWeight: FontWeight.w600, height: 1.3,
        color: AppColors.textSecondary);

  static TextStyle get labelSmall => GoogleFonts.plusJakartaSans(
        fontSize: 11, fontWeight: FontWeight.w600, height: 1.3,
        letterSpacing: 0.3, color: AppColors.textHint);

  /// Safe version untuk digunakan dengan fl_chart tooltip & axis titles
  /// google_fonts kadang error dengan custom widgets
  static TextStyle labelMediumSafe([Color? color]) => TextStyle(
        fontFamily: _fallbackFont,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        height: 1.3,
        color: color ?? AppColors.textSecondary,
      );

  static TextStyle labelSmallSafe([Color? color, double? fontSize, FontWeight? fontWeight]) => TextStyle(
        fontFamily: _fallbackFont,
        fontSize: fontSize ?? 11,
        fontWeight: fontWeight ?? FontWeight.w600,
        height: 1.3,
        letterSpacing: 0.3,
        color: color ?? AppColors.textHint,
      );

  static TextStyle labelLargeSafe([Color? color]) => TextStyle(
        fontFamily: _fallbackFont,
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.3,
        color: color ?? AppColors.textPrimary,
      );

  /// TextTheme lengkap untuk MaterialApp
  static TextTheme get textTheme =>
      GoogleFonts.plusJakartaSansTextTheme().copyWith(
        displayLarge:   displayLarge,
        displayMedium:  displayMedium,
        displaySmall:   displaySmall,
        headlineLarge:  headlineLarge,
        headlineMedium: headlineMedium,
        headlineSmall:  headlineSmall,
        bodyLarge:      bodyLarge,
        bodyMedium:     bodyMedium,
        bodySmall:      bodySmall,
        labelLarge:     labelLarge,
        labelMedium:    labelMedium,
        labelSmall:     labelSmall,
      );
}