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
  // Additional colors for status cards and gradients
  static const Color greenSoft = Color(0xFFE8F5E9);
  static const Color greenMid = Color(0xFFC8E6C9);
  static const Color orangeSoft  = Color(0xFFFFE5DC);
  static const Color orangeMid = Color(0xFFFFD6CC);
  static const Color blueSoft     = Color(0xFFD4E8F0);
  static const Color blueMid      = Color(0xFFB8E0F0);
  static const Color successSoft  = Color(0xFF69F0AE);
  static const Color warningSoft  = Color(0xFFFFA726);
  static const Color amberSoft   = Color(0xFFFFB74D);
  static const Color violetSoft2 = Color(0xFF667EEA);
  static const Color violetDark2  = Color(0xFF764BA2);
  // Z-score status colors
  static const Color zscoreRed = Color(0xFFFFE4E6);
  static const Color zscoreOrange = Color(0xFFFFF3E0);
  static const Color zscoreGreen  = Color(0xFFECFDF5);
  static const Color zscoreBlue = Color(0xFFEFF6FF);
  static const Color zscoreBlueSolid = Color(0xFF3B82F6);
  // KPSP interpretation colors
  static const Color kpspAppropriate = Color(0xFF247A48);
  static const Color kpspDoubtful   = Color(0xFFDEA805);
  static const Color kpspDeviation  = Color(0xFFB51D1D);
  // Vaccine colors
  static const Color vaccineBlue   = Color(0xFF4FC3F7);
  static const Color vaccineRed    = Color(0xFFE57373);
  static const Color vaccinePurple = Color(0xFF9575CD);
  static const Color vaccineOrange = Color(0xFFFF8A65);
  // Immunization card gradient
  static const Color immunGreen1 = Color(0xFF16A34A);
  static const Color immunGreen2 = Color(0xFF22C55E);
  // Growth category colors
  static const Color categoryGood = Color(0xFF2E7D32);
  static const Color categoryWarning = Color(0xFFEF6C00);
  static const Color categorySevere = Color(0xFFC62828);
  // Background colors
  static const Color bgLight = Color(0xFFF8F9FC);
  static const Color bgGray = Color(0xFFF3F4F6);
  static const Color bgWhite      = Color(0xFFFFFFFF);
  // KPSP legend colors
  static const Color kpspLegendGreen = Color(0xFF22C55E);
  static const Color kpspLegendYellow = Color(0xFFF59E0B);
  static const Color kpspLegendRed = Color(0xFFDC2626);
  // KPSP status gradients
  static const Color kpspYellowSoft = Color(0xFFFFFBEB);
  static const Color kpspRedSoft = Color(0xFFFEE2E2);
  // Form/shimmer colors
  static const Color shimmerBase = Color(0xFFCBEADF);
  static const Color shimmerHighlight = Color(0xFFE8D0DC);
  static const Color shadowSoft = Color(0x0DAD2B57);
  static const Color textGreen    = Color(0xFF0D6E4A);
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