import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Primary ─────────────────────────────────────────────────────────────────
  static const Color primary          = Color(0xFFAD2B57); 
  static const Color primaryLight     = Color(0xFFFF6B95); 
  static const Color primaryDark      = Color(0xFF8B1A3F); 
  static const Color primaryContainer = Color(0xFFFFE4EC); 

  // Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFFFFB1C2), Color(0xFFFF6B95), Color(0xFFAD2B57)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient primaryGradientH = LinearGradient(
    colors: [Color(0xFFFF6B95), Color(0xFFAD2B57)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  // ── Secondary — Teal/Success ────────────────────────────────────────────────
  static const Color secondary          = Color(0xFF006B5F); 
  static const Color secondaryLight     = Color(0xFF4DB6AC);
  static const Color secondaryContainer = Color(0xFFE0F2EF);

  // ── Accent ──────────────────────────────────────────────────────────────────
  static const Color accent          = Color(0xFFAD2B57);
  static const Color accentContainer = Color(0xFFFFE4EC);

  // ── Semantic ─────────────────────────────────────────────────────────────────
  static const Color success = Color(0xFF4CAF50); 
  static const Color warning = Color(0xFFF06292); 
  static const Color error   = Color(0xFFE91E8C); 
  static const Color info    = Color(0xFF06D6A0); 

  // ── Neutral ──────────────────────────────────────────────────────────────────
  static const Color background = Color(0xFFFCF9F8); 
  static const Color surface    = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFFFF0F5);
  static const Color skeleton   = Color(0xFFE8D0DC);
  static const Color divider    = Color(0xFFF2D6E0);
  static const Color border     = Color(0xFFE8C4D0);

  // ── Text ─────────────────────────────────────────────────────────────────────
  static const Color textPrimary   = Color(0xFF1A0A10);
  static const Color textSecondary = Color(0xFF5C3347);
  static const Color textHint      = Color(0xFFA07080);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // ── Healthcare Facility ───────────────────────────────────────────────────
  static const Color puskesmaColor  = Color(0xFF1565C0);
  static const Color puskesmaBg      = Color(0xFFE3F2FD);
  static const Color posyanduColor  = Color(0xFF00897B);
  static const Color posyanduBg      = Color(0xFFE0F2F1);

  // ── Z-Score WHO Chart ─────────────────────────────────────────────────────
  static const Color zScoreMinus3 = Color(0xFFDC2626);
  static const Color zScoreMinus2 = Color(0xFFAD2B57);
  static const Color zScoreMedian = Color(0xFF006B5F);
  static const Color zScorePlus2  = Color(0xFFAD2B57);
  static const Color zScorePlus3  = Color(0xFFDC2626);
  static const Color zScoreData   = Color(0xFF006B5F);
}