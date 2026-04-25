import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Growmon Typography — Plus Jakarta Sans
class AppTypography {
  AppTypography._();

  // ── Display ──────────────────────────────────────────────────────────────────
  static TextStyle get displayLarge => GoogleFonts.plusJakartaSans(
        fontSize: 32, fontWeight: FontWeight.w800, height: 1.15, letterSpacing: -0.8);

  static TextStyle get displayMedium => GoogleFonts.plusJakartaSans(
        fontSize: 26, fontWeight: FontWeight.w800, height: 1.2, letterSpacing: -0.5);

  static TextStyle get displaySmall => GoogleFonts.plusJakartaSans(
        fontSize: 22, fontWeight: FontWeight.w700, height: 1.25, letterSpacing: -0.3);

  // ── Headline ─────────────────────────────────────────────────────────────────
  static TextStyle get headlineLarge => GoogleFonts.plusJakartaSans(
        fontSize: 20, fontWeight: FontWeight.w700, height: 1.35);

  static TextStyle get headlineMedium => GoogleFonts.plusJakartaSans(
        fontSize: 18, fontWeight: FontWeight.w700, height: 1.35);

  static TextStyle get headlineSmall => GoogleFonts.plusJakartaSans(
        fontSize: 16, fontWeight: FontWeight.w600, height: 1.4);

  // ── Body ─────────────────────────────────────────────────────────────────────
  static TextStyle get bodyLarge => GoogleFonts.plusJakartaSans(
        fontSize: 16, fontWeight: FontWeight.w400, height: 1.55);

  static TextStyle get bodyMedium => GoogleFonts.plusJakartaSans(
        fontSize: 14, fontWeight: FontWeight.w400, height: 1.55);

  static TextStyle get bodySmall => GoogleFonts.plusJakartaSans(
        fontSize: 12, fontWeight: FontWeight.w400, height: 1.5);

  // ── Label ─────────────────────────────────────────────────────────────────────
  static TextStyle get labelLarge => GoogleFonts.plusJakartaSans(
        fontSize: 15, fontWeight: FontWeight.w600, height: 1.3);

  static TextStyle get labelMedium => GoogleFonts.plusJakartaSans(
        fontSize: 13, fontWeight: FontWeight.w600, height: 1.3);

  static TextStyle get labelSmall => GoogleFonts.plusJakartaSans(
        fontSize: 11, fontWeight: FontWeight.w600, height: 1.3, letterSpacing: 0.3);
}
