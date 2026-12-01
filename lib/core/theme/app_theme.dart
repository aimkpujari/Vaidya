import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Consistent 8-point spacing scale used across VAIDYA.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

/// Theme configuration supporting Light, Dark, and System modes
/// styled after the Cobalt-Cyan Liquid Floating Bar aesthetic.
abstract final class AppTheme {
  static const BorderRadius cardRadius = BorderRadius.all(Radius.circular(16));
  static const BorderRadius inputRadius = BorderRadius.all(Radius.circular(14));
  static const BorderRadius chipRadius = BorderRadius.all(Radius.circular(12));

  static ThemeData light() {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primaryNavy,
      onPrimary: Colors.white,
      secondary: AppColors.medicalTeal,
      onSecondary: Colors.white,
      tertiary: AppColors.liquidBrightCyan,
      onTertiary: Colors.white,
      error: AppColors.danger,
      onError: Colors.white,
      surface: AppColors.cardLight,
      onSurface: AppColors.primaryTextLight,
      surfaceContainerHighest: AppColors.surfaceSubtleLight,
      onSurfaceVariant: AppColors.secondaryTextLight,
      outline: AppColors.borderLight,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBg: AppColors.backgroundLight,
      cardBg: AppColors.cardLight,
      borderColor: AppColors.borderLight,
      primaryText: AppColors.primaryTextLight,
      secondaryText: AppColors.secondaryTextLight,
      inputFill: AppColors.cardLight,
      appBarBg: AppColors.primaryNavy,
      appBarFg: Colors.white,
    );
  }

  static ThemeData dark() {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.medicalTealDark,
      onPrimary: Color(0xFF061A2B),
      secondary: AppColors.medicalTealDark,
      onSecondary: Color(0xFF061A2B),
      tertiary: AppColors.secondaryNavy,
      onTertiary: Colors.white,
      error: Color(0xFFE56B6B),
      onError: Color(0xFF2B0B0B),
      surface: AppColors.cardDark,
      onSurface: AppColors.primaryTextDark,
      surfaceContainerHighest: AppColors.surfaceSubtleDark,
      onSurfaceVariant: AppColors.secondaryTextDark,
      outline: AppColors.borderDark,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBg: AppColors.backgroundDark,
      cardBg: AppColors.cardDark,
      borderColor: AppColors.borderDark,
      primaryText: AppColors.primaryTextDark,
      secondaryText: AppColors.secondaryTextDark,
      inputFill: AppColors.cardDark,
      appBarBg: AppColors.cardDark,
      appBarFg: AppColors.primaryTextDark,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required Color scaffoldBg,
    required Color cardBg,
    required Color borderColor,
    required Color primaryText,
    required Color secondaryText,
    required Color inputFill,
    required Color appBarBg,
    required Color appBarFg,
  }) {
    final isLight = colorScheme.brightness == Brightness.light;

    final baseText = TextTheme(
      headlineSmall: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: primaryText,
        letterSpacing: -0.3,
      ),
      titleLarge: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: primaryText,
        letterSpacing: -0.2,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: primaryText,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: primaryText,
      ),
      bodyLarge: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: primaryText,
        height: 1.45,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: primaryText,
        height: 1.4,
      ),
      bodySmall: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w400,
        color: secondaryText,
        height: 1.35,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: primaryText,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: secondaryText,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBg,
      textTheme: baseText,
      appBarTheme: AppBarTheme(
        backgroundColor: appBarBg,
        foregroundColor: appBarFg,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: appBarFg,
        ),
        iconTheme: IconThemeData(color: appBarFg),
      ),
      cardTheme: CardThemeData(
        color: cardBg,
        elevation: isLight ? 2 : 0,
        shadowColor: isLight
            ? AppColors.primaryNavy.withValues(alpha: 0.08)
            : Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: cardRadius,
          side: BorderSide(color: borderColor, width: 1),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: borderColor,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: BorderSide(color: borderColor, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: BorderSide(color: borderColor, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: BorderSide(color: colorScheme.secondary, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: const BorderSide(color: AppColors.danger, width: 1.4),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: inputRadius,
          borderSide: const BorderSide(color: AppColors.danger, width: 1.8),
        ),
        labelStyle: TextStyle(color: secondaryText, fontSize: 14),
        hintStyle: TextStyle(
          color: secondaryText.withValues(alpha: 0.7),
          fontSize: 14,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryNavy,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 48),
          elevation: 2,
          shadowColor: AppColors.primaryNavy.withValues(alpha: 0.25),
          shape: const RoundedRectangleBorder(borderRadius: inputRadius),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryText,
          minimumSize: const Size(0, 44),
          side: BorderSide(color: borderColor),
          shape: const RoundedRectangleBorder(borderRadius: inputRadius),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const RoundedRectangleBorder(borderRadius: chipRadius),
        side: BorderSide(color: borderColor),
        selectedColor: isLight
            ? AppColors.medicalTealSoft
            : AppColors.medicalTealSoftDark,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
