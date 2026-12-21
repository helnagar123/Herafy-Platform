import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/constants/app_constants.dart';
import 'package:flutter_application_1/core/theme/app_colors.dart';
import 'package:flutter_application_1/core/theme/app_text_styles.dart';

/// Centralized Herafy Material 3 Light and Warm Dark theme configurations.
///
/// Both themes share identical architectural proportions, 1px borders,
/// `8px`/`12px`/`6px` radii, and terracotta accents while adapting contrast
/// semantically via [HerafyColors].
abstract final class AppTheme {
  /// Approved Light Theme (`#FAF9F7` / `#FFFFFF` / `#B65D3A`).
  static ThemeData get light =>
      _buildTheme(HerafyColors.light, Brightness.light);

  /// Approved Warm Dark Theme (`#171412` / `#211D1A` / `#B65D3A` + `#E08A68`).
  static ThemeData get dark => _buildTheme(HerafyColors.dark, Brightness.dark);

  static ThemeData _buildTheme(HerafyColors palette, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: palette.primary,
      onPrimary: palette.onPrimary,
      primaryContainer: palette.primaryLight,
      onPrimaryContainer: palette.primaryAccent,
      secondary: palette.primaryAccent,
      onSecondary: palette.onPrimary,
      secondaryContainer: palette.primaryTint,
      onSecondaryContainer: palette.textPrimary,
      tertiary: palette.info,
      onTertiary: palette.onPrimary,
      error: palette.error,
      onError: isDark ? const Color(0xFF171412) : palette.onPrimary,
      errorContainer: palette.errorBg,
      onErrorContainer: palette.error,
      surface: palette.surface,
      onSurface: palette.textPrimary,
      onSurfaceVariant: palette.textSecondary,
      surfaceContainerLowest: palette.surface,
      surfaceContainerLow: palette.background,
      surfaceContainer: palette.surfaceMuted,
      surfaceContainerHigh: palette.surfaceMuted,
      surfaceContainerHighest: palette.border,
      outline: palette.border,
      outlineVariant: palette.divider,
      shadow: Colors.transparent,
      scrim: const Color(0x66000000),
      inverseSurface: palette.textPrimary,
      onInverseSurface: palette.surface,
      inversePrimary: palette.primaryLight,
    );

    final controlRadius = BorderRadius.circular(AppConstants.buttonRadius);
    final cardRadius = BorderRadius.circular(AppConstants.cardRadius);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.background,
      dividerColor: palette.divider,
      extensions: <ThemeExtension<dynamic>>[palette],
      textTheme: TextTheme(
        displayLarge: AppTextStyles.display.copyWith(
          color: palette.textPrimary,
        ),
        headlineLarge: AppTextStyles.heading1.copyWith(
          color: palette.textPrimary,
        ),
        headlineMedium: AppTextStyles.heading2.copyWith(
          color: palette.textPrimary,
        ),
        headlineSmall: AppTextStyles.heading3.copyWith(
          color: palette.textPrimary,
        ),
        titleLarge: AppTextStyles.heading3.copyWith(color: palette.textPrimary),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          height: 1.4,
          color: palette.textPrimary,
          fontFamilyFallback: AppTextStyles.headingFontFallback,
        ),
        titleSmall: AppTextStyles.label.copyWith(color: palette.textPrimary),
        bodyLarge: AppTextStyles.bodyLarge.copyWith(color: palette.textPrimary),
        bodyMedium: AppTextStyles.bodyMedium.copyWith(
          color: palette.textPrimary,
        ),
        bodySmall: AppTextStyles.caption.copyWith(color: palette.textSecondary),
        labelLarge: AppTextStyles.button.copyWith(color: palette.onPrimary),
        labelMedium: AppTextStyles.label.copyWith(color: palette.textPrimary),
        labelSmall: AppTextStyles.caption.copyWith(
          color: palette.textSecondary,
        ),
      ),
      appBarTheme: AppBarThemeData(
        centerTitle: false,
        backgroundColor: palette.surface,
        foregroundColor: palette.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: AppTextStyles.heading3.copyWith(
          color: palette.textPrimary,
        ),
        shape: Border(bottom: BorderSide(color: palette.border, width: 1)),
      ),
      cardTheme: CardThemeData(
        color: palette.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: cardRadius,
          side: BorderSide(color: palette.border, width: 1),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: palette.divider,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: isDark ? palette.background : palette.surface,
        hintStyle: AppTextStyles.bodyMedium.copyWith(color: palette.textMuted),
        helperStyle: AppTextStyles.caption.copyWith(
          color: palette.textSecondary,
        ),
        errorStyle: AppTextStyles.caption.copyWith(color: palette.error),
        errorMaxLines: 3,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: controlRadius,
          borderSide: BorderSide(color: palette.border, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: controlRadius,
          borderSide: BorderSide(color: palette.border, width: 1),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: controlRadius,
          borderSide: BorderSide(color: palette.border, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: controlRadius,
          borderSide: BorderSide(color: palette.primaryAccent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: controlRadius,
          borderSide: BorderSide(color: palette.error, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: controlRadius,
          borderSide: BorderSide(color: palette.error, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: palette.primary,
          foregroundColor: palette.onPrimary,
          disabledBackgroundColor: palette.primary.withValues(alpha: 0.45),
          disabledForegroundColor: palette.onPrimary.withValues(alpha: 0.9),
          elevation: 0,
          minimumSize: const Size(0, AppConstants.minTouchTarget),
          textStyle: AppTextStyles.button,
          shape: RoundedRectangleBorder(borderRadius: controlRadius),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: palette.surface,
          foregroundColor: palette.textPrimary,
          elevation: 0,
          minimumSize: const Size(0, AppConstants.minTouchTarget),
          side: BorderSide(color: palette.border, width: 1),
          textStyle: AppTextStyles.button,
          shape: RoundedRectangleBorder(borderRadius: controlRadius),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: palette.primaryAccent,
          minimumSize: const Size(44, 44),
          textStyle: AppTextStyles.label.copyWith(fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(borderRadius: controlRadius),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: palette.textPrimary,
        contentTextStyle: AppTextStyles.bodyMedium.copyWith(
          color: palette.surface,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: controlRadius),
      ),
    );
  }
}
