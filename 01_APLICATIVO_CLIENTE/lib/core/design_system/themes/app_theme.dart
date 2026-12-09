import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

@immutable
class AppBrandTokens extends ThemeExtension<AppBrandTokens> {
  const AppBrandTokens({
    required this.primaryBlue,
    required this.actionBlue,
    required this.navy,
    required this.deepBlue,
    required this.luminousBlue,
    required this.secondaryBackground,
    required this.inputSurface,
    required this.textGray,
    required this.borderGray,
    required this.liveRed,
    required this.cardShadow,
  });

  final Color primaryBlue;
  final Color actionBlue;
  final Color navy;
  final Color deepBlue;
  final Color luminousBlue;
  final Color secondaryBackground;
  final Color inputSurface;
  final Color textGray;
  final Color borderGray;
  final Color liveRed;
  final Color cardShadow;

  static const AppBrandTokens light = AppBrandTokens(
    primaryBlue: AppColors.primaryBlue,
    actionBlue: AppColors.actionBlue,
    navy: AppColors.navy,
    deepBlue: AppColors.deepBlue,
    luminousBlue: AppColors.luminousBlue,
    secondaryBackground: AppColors.secondaryBackground,
    inputSurface: AppColors.inputSurface,
    textGray: AppColors.textGray,
    borderGray: AppColors.borderGray,
    liveRed: AppColors.liveRed,
    cardShadow: AppColors.cardShadow,
  );

  @override
  AppBrandTokens copyWith({
    Color? primaryBlue,
    Color? actionBlue,
    Color? navy,
    Color? deepBlue,
    Color? luminousBlue,
    Color? secondaryBackground,
    Color? inputSurface,
    Color? textGray,
    Color? borderGray,
    Color? liveRed,
    Color? cardShadow,
  }) {
    return AppBrandTokens(
      primaryBlue: primaryBlue ?? this.primaryBlue,
      actionBlue: actionBlue ?? this.actionBlue,
      navy: navy ?? this.navy,
      deepBlue: deepBlue ?? this.deepBlue,
      luminousBlue: luminousBlue ?? this.luminousBlue,
      secondaryBackground: secondaryBackground ?? this.secondaryBackground,
      inputSurface: inputSurface ?? this.inputSurface,
      textGray: textGray ?? this.textGray,
      borderGray: borderGray ?? this.borderGray,
      liveRed: liveRed ?? this.liveRed,
      cardShadow: cardShadow ?? this.cardShadow,
    );
  }

  @override
  AppBrandTokens lerp(covariant ThemeExtension<AppBrandTokens>? other, double t) {
    if (other is! AppBrandTokens) return this;
    return AppBrandTokens(
      primaryBlue: Color.lerp(primaryBlue, other.primaryBlue, t) ?? primaryBlue,
      actionBlue: Color.lerp(actionBlue, other.actionBlue, t) ?? actionBlue,
      navy: Color.lerp(navy, other.navy, t) ?? navy,
      deepBlue: Color.lerp(deepBlue, other.deepBlue, t) ?? deepBlue,
      luminousBlue:
          Color.lerp(luminousBlue, other.luminousBlue, t) ?? luminousBlue,
      secondaryBackground:
          Color.lerp(secondaryBackground, other.secondaryBackground, t) ??
              secondaryBackground,
      inputSurface:
          Color.lerp(inputSurface, other.inputSurface, t) ?? inputSurface,
      textGray: Color.lerp(textGray, other.textGray, t) ?? textGray,
      borderGray: Color.lerp(borderGray, other.borderGray, t) ?? borderGray,
      liveRed: Color.lerp(liveRed, other.liveRed, t) ?? liveRed,
      cardShadow: Color.lerp(cardShadow, other.cardShadow, t) ?? cardShadow,
    );
  }
}

abstract final class AppTheme {
  static Future<void> preloadFonts() async {
    try {
      await GoogleFonts.pendingFonts([
        GoogleFonts.inter(),
        GoogleFonts.inter(fontWeight: FontWeight.w500),
        GoogleFonts.inter(fontWeight: FontWeight.w600),
        GoogleFonts.inter(fontWeight: FontWeight.w700),
        GoogleFonts.manrope(fontWeight: FontWeight.w700),
        GoogleFonts.manrope(fontWeight: FontWeight.w800),
      ]);
    } catch (_) {
      // Fallback gracefully if offline during first launch.
    }
  }

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.white,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primaryBlue,
        onPrimary: AppColors.white,
        secondary: AppColors.actionBlue,
        onSecondary: AppColors.white,
        surface: AppColors.white,
        onSurface: AppColors.navy,
        surfaceContainerHighest: AppColors.secondaryBackground,
        outline: AppColors.borderGray,
        error: AppColors.error,
        onError: AppColors.white,
      ),
      textTheme: TextTheme(
        displayLarge: AppTypography.display,
        headlineLarge: AppTypography.heading1,
        headlineMedium: AppTypography.heading2,
        titleMedium: AppTypography.heading3,
        bodyLarge: AppTypography.bodyLarge,
        bodyMedium: AppTypography.body,
        bodySmall: AppTypography.bodySmall,
        labelLarge: AppTypography.button,
        labelSmall: AppTypography.caption,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppColors.primaryBlue,
        selectionColor: AppColors.primaryBlue.withValues(alpha: 0.2),
        selectionHandleColor: AppColors.primaryBlue,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.navy,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: AppTypography.heading2,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.borderGray,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.navy,
        contentTextStyle: AppTypography.body.copyWith(color: AppColors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
      extensions: const [AppBrandTokens.light],
    );
  }
}

extension BrandTokensContext on BuildContext {
  AppBrandTokens get brand =>
      Theme.of(this).extension<AppBrandTokens>() ?? AppBrandTokens.light;
}
