import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Growmon Typography — Plus Jakarta Sans
class AppTypography {
  AppTypography._();

  // ── Display ──────────────────────────────────────────────────────────────────
  static TextStyle get displayLarge => GoogleFonts.plusJakartaSans(
        fontSize: 32, fontWeight: FontWeight.w800, height: 1.15,
        letterSpacing: -0.8, color: AppColors.textPrimary);

  static TextStyle get displayMedium => GoogleFonts.plusJakartaSans(
        fontSize: 26, fontWeight: FontWeight.w800, height: 1.2,
        letterSpacing: -0.5, color: AppColors.textPrimary);

  static TextStyle get displaySmall => GoogleFonts.plusJakartaSans(
        fontSize: 22, fontWeight: FontWeight.w700, height: 1.25,
        letterSpacing: -0.3, color: AppColors.textPrimary);

  // ── Headline ─────────────────────────────────────────────────────────────────
  static TextStyle get headlineLarge => GoogleFonts.plusJakartaSans(
        fontSize: 20, fontWeight: FontWeight.w700, height: 1.35,
        color: AppColors.textPrimary);

  static TextStyle get headlineMedium => GoogleFonts.plusJakartaSans(
        fontSize: 18, fontWeight: FontWeight.w700, height: 1.35,
        color: AppColors.textPrimary);

  static TextStyle get headlineSmall => GoogleFonts.plusJakartaSans(
        fontSize: 16, fontWeight: FontWeight.w600, height: 1.4,
        color: AppColors.textPrimary);

  // ── Body ─────────────────────────────────────────────────────────────────────
  static TextStyle get bodyLarge => GoogleFonts.plusJakartaSans(
        fontSize: 16, fontWeight: FontWeight.w400, height: 1.55,
        color: AppColors.textPrimary);

  static TextStyle get bodyMedium => GoogleFonts.plusJakartaSans(
        fontSize: 14, fontWeight: FontWeight.w400, height: 1.55,
        color: AppColors.textPrimary);

  static TextStyle get bodySmall => GoogleFonts.plusJakartaSans(
        fontSize: 12, fontWeight: FontWeight.w400, height: 1.5,
        color: AppColors.textSecondary);

  // ── Label ─────────────────────────────────────────────────────────────────────
  static TextStyle get labelLarge => GoogleFonts.plusJakartaSans(
        fontSize: 15, fontWeight: FontWeight.w600, height: 1.3,
        color: AppColors.textPrimary);

  static TextStyle get labelMedium => GoogleFonts.plusJakartaSans(
        fontSize: 13, fontWeight: FontWeight.w600, height: 1.3,
        color: AppColors.textSecondary);

  static TextStyle get labelSmall => GoogleFonts.plusJakartaSans(
        fontSize: 11, fontWeight: FontWeight.w600, height: 1.3,
        letterSpacing: 0.3, color: AppColors.textHint);

  // ── TextTheme ─────────────────────────────────────────────────────────────────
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