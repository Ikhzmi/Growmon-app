import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';
import 'app_typography.dart';
import 'app_spacing.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme(
          brightness:               Brightness.light,
          primary:                  AppColors.primary,
          onPrimary:                AppColors.textOnPrimary,
          primaryContainer:         AppColors.primaryContainer,
          onPrimaryContainer:       AppColors.primaryDark,
          secondary:                AppColors.secondary,
          onSecondary:              Colors.white,
          secondaryContainer:       AppColors.secondaryContainer,
          onSecondaryContainer:     const Color(0xFF003A34),
          tertiary:                 AppColors.accent,
          onTertiary:               Colors.white,
          tertiaryContainer:        AppColors.accentContainer,
          onTertiaryContainer:      AppColors.primaryDark,
          error:                    AppColors.error,
          onError:                  Colors.white,
          errorContainer:           const Color(0xFFFFEDED),
          onErrorContainer:         AppColors.error,
          surface:                  AppColors.surface,
          onSurface:                AppColors.textPrimary,
          surfaceContainerHighest:  AppColors.surfaceAlt,
          onSurfaceVariant:         AppColors.textSecondary,
          outline:                  AppColors.border,
          outlineVariant:           AppColors.divider,
          shadow:                   Colors.black,
          scrim:                    Colors.black,
          inverseSurface:           AppColors.textPrimary,
          onInverseSurface:         AppColors.background,
          inversePrimary:           AppColors.primaryLight,
        ),
        scaffoldBackgroundColor: AppColors.background,
        textTheme: GoogleFonts.plusJakartaSansTextTheme().copyWith(
          displayLarge:   AppTypography.displayLarge.copyWith(color: AppColors.textPrimary),
          displayMedium:  AppTypography.displayMedium.copyWith(color: AppColors.textPrimary),
          headlineLarge:  AppTypography.headlineLarge.copyWith(color: AppColors.textPrimary),
          headlineMedium: AppTypography.headlineMedium.copyWith(color: AppColors.textPrimary),
          headlineSmall:  AppTypography.headlineSmall.copyWith(color: AppColors.textPrimary),
          bodyLarge:      AppTypography.bodyLarge.copyWith(color: AppColors.textPrimary),
          bodyMedium:     AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary),
          bodySmall:      AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
          labelLarge:     AppTypography.labelLarge.copyWith(color: AppColors.textPrimary),
          labelMedium:    AppTypography.labelMedium.copyWith(color: AppColors.textSecondary),
          labelSmall:     AppTypography.labelSmall.copyWith(color: AppColors.textHint),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor:        Colors.transparent,
          elevation:              0,
          scrolledUnderElevation: 0,
          centerTitle:            false,
          systemOverlayStyle:     SystemUiOverlayStyle.dark,
          titleTextStyle:         AppTypography.headlineMedium.copyWith(color: AppColors.textPrimary),
          iconTheme:              const IconThemeData(color: AppColors.textPrimary),
        ),
        cardTheme: CardThemeData(
          color:     AppColors.surface,
          elevation: 0,
          shape:     RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xl)),
          margin:    EdgeInsets.zero,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled:    true,
          fillColor: AppColors.surfaceAlt,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            borderSide:   BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            borderSide:   const BorderSide(color: AppColors.border, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            borderSide:   const BorderSide(color: AppColors.primary, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            borderSide:   const BorderSide(color: AppColors.error, width: 1.5),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            borderSide:   const BorderSide(color: AppColors.error, width: 2),
          ),
          hintStyle:      AppTypography.bodyMedium.copyWith(color: AppColors.textHint),
          labelStyle:     AppTypography.labelLarge.copyWith(color: AppColors.textSecondary),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation:       0,
            minimumSize:     const Size(double.infinity, 56),
            shape:           RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
            textStyle:       AppTypography.labelLarge,
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            side:            const BorderSide(color: AppColors.primary, width: 1.5),
            minimumSize:     const Size(double.infinity, 56),
            shape:           RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
            textStyle:       AppTypography.labelLarge,
          ),
        ),
        chipTheme: ChipThemeData(
          backgroundColor: AppColors.primaryContainer,
          selectedColor:   AppColors.primary,
          labelStyle:      AppTypography.labelMedium,
          padding:         const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
          shape:           RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.full)),
          side:            BorderSide.none,
        ),
        dividerTheme: const DividerThemeData(color: AppColors.divider, space: 1, thickness: 1),
        snackBarTheme: SnackBarThemeData(
          backgroundColor:  AppColors.textPrimary,
          contentTextStyle: AppTypography.bodyMedium.copyWith(color: Colors.white),
          shape:            RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
          behavior:         SnackBarBehavior.floating,
        ),
        bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: AppColors.surface,
          shape:           RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xxl)),
          ),
        ),
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color:            AppColors.primary,
          linearTrackColor: AppColors.primaryContainer,
        ),
      );
}