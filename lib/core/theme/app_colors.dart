import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color primary          = Color(0xFF880E4F);
  static const Color primaryLight     = Color(0xFFFF6B95);
  static const Color primaryDark      = Color(0xFF880E4F);
  static const Color primaryContainer = Color(0xFFFFE4EC);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFFFFB1C2), Color(0xFFE91E8C), Color(0xFF880E4F)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient primaryGradientH = LinearGradient(
    colors: [Color(0xFFE91E8C), Color(0xFF880E4F)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const Color secondary          = Color(0xFF006B5F);
  static const Color secondaryLight     = Color(0xFF4DB6AC);
  static const Color secondaryContainer = Color(0xFFE0F2EF);

  static const Color accent          = Color(0xFF880E4F);
  static const Color accentContainer = Color(0xFFFFE4EC);

  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFF06292);
  static const Color error   = Color(0xFFE91E8C);
  static const Color info    = Color(0xFF06D6A0);

  static const Color background = Color(0xFFFCF9F8);
  static const Color surface    = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFFFF0F5);
  static const Color skeleton   = Color(0xFFE8D0DC);
  static const Color divider    = Color(0xFFF2D6E0);
  static const Color border     = Color(0xFFE8C4D0);

  static const Color textPrimary   = Color(0xFF1A0A10);
  static const Color textSecondary = Color(0xFF5C3347);
  static const Color textHint      = Color(0xFFA07080);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  static const Color puskesmaColor  = Color(0xFF1565C0);
  static const Color puskesmaBg      = Color(0xFFE3F2FD);
  static const Color posyanduColor  = Color(0xFF00897B);
  static const Color posyanduBg      = Color(0xFFE0F2F1);

  static const Color zScoreMinus3 = Color(0xFFDC2626);
  static const Color zScoreMinus2 = Color(0xFFEA580C);
  static const Color zScoreMedian = Color(0xFF006B5F);
  static const Color zScorePlus2  = Color(0xFF1E40AF);
  static const Color zScorePlus3  = Color(0xFFDC2626);
  static const Color zScoreData   = Color(0xFF006B5F);

  // Status-specific palette (formerly _RT / _D private classes in screens)
  // Digunakan oleh result_screen, child_dashboard_screen, dll.
  static const Color cream       = Color(0xFFFDF6F0);
  static const Color blush       = Color(0xFFF9EDE8);
  static const Color sage        = Color(0xFFD4E4D0);
  static const Color sageMid     = Color(0xFF7EAD78);
  static const Color sageDark    = Color(0xFF3D7A37);
  static const Color amber       = Color(0xFFF7E4BE);
  static const Color amberMid    = Color(0xFFE8C46A);
  static const Color amberDark   = Color(0xFFE8B04A);
  static const Color purple      = Color(0xFFE8D4F0);
  static const Color purpleDark  = Color(0xFF9B59B6);
  static const Color blue        = Color(0xFFD4E8F0);
  static const Color blueDark    = Color(0xFF3498DB);
  static const Color navy        = Color(0xFF2C3550);
  static const Color navyLight   = Color(0xFF4A5578);
  static const Color ink         = Color(0xFF1A1F2E);
  static const Color inkLight    = Color(0xFF4A4F60);
  static const Color muted       = Color(0xFF9EA4B3);
  static const Color textLight   = Color(0xFF6B7280);
  static const Color bgScreen    = Color(0xFFF8F5F7);
  static const Color violet      = Color(0xFF9C27B0);
  static const Color violetSoft  = Color(0xFFF3E5F5);
  static const Color canvas      = Color(0xFFFAF5F8);
  static const Color errorRed    = Color(0xFFE53935);
  // Form-specific palette (formerly _C in child_form_screen, edit_child_screen)
  static const Color formBg        = Color(0xFFFFF8FA);
  static const Color formBorder    = Color(0xFFF0E2E7);
  static const Color formFieldBg   = Color(0xFFFAF4F6);
  static const Color primaryLight2 = Color(0xFFFFF0F3);
  static const Color primaryMid    = Color(0xFFFFD6DE);
  static const Color green         = Color(0xFF1B9E6E);
  static const Color greenBg       = Color(0xFFE6FAF3);
  static const Color textSec       = Color(0xFF705868);
  static const Color textHint2     = Color(0xFFB09AA4);
  // Auth-specific palette (formerly _crimson/_magenta in login/register screens)
  static const Color crimson      = Color(0xFF8B1A4A);
  static const Color crimsonMid   = Color(0xFFAD2060);
  static const Color magenta      = Color(0xFFD4246E);
  static const Color roseVivid    = Color(0xFFE8287A);
  static const Color roseAuthSoft = Color(0xFFFFF0F6);
  static const Color creamAuth    = Color(0xFFFAF9F7);
  static const Color textMed      = Color(0xFF6B3F52);
  static const Color fieldBorder  = Color(0xFFE8D5DC);
  static const Color divider2     = Color(0xFFEDE0E5);
  static const Color crimsonDeep  = Color(0xFF5C0F2D);
  static const Color disabledBg   = Color(0xFFF5F5F5);
  static const Color disabledBorder = Color(0xFFDDDDDD);
}