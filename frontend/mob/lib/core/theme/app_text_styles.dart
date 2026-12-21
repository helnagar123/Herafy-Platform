import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/theme/app_colors.dart';

/// Shared typography tokens mapped directly from `HERAFY_DESIGN_SYSTEM.md` §4.
///
/// Uses system Arabic fallback fonts until `Tajawal` and `IBM Plex Sans Arabic`
/// font assets are bundled in the mobile repository.
abstract final class AppTextStyles {
  /// Preferred heading font family fallback order (ready for bundled assets).
  static const List<String> headingFontFallback = <String>[
    'Tajawal',
    'IBM Plex Sans Arabic',
  ];

  /// Preferred body font family fallback order (ready for bundled assets).
  static const List<String> bodyFontFallback = <String>[
    'IBM Plex Sans Arabic',
    'Tajawal',
  ];

  /// Display — 36px / ExtraBold 800.
  static const TextStyle display = TextStyle(
    fontSize: 36,
    fontWeight: FontWeight.w800,
    height: 1.25,
    color: AppColors.textPrimary,
    fontFamilyFallback: headingFontFallback,
  );

  /// Heading 1 — 28px / Bold 700.
  static const TextStyle heading1 = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1.3,
    color: AppColors.textPrimary,
    fontFamilyFallback: headingFontFallback,
  );

  /// Heading 2 — 22px / Bold 700.
  static const TextStyle heading2 = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 1.35,
    color: AppColors.textPrimary,
    fontFamilyFallback: headingFontFallback,
  );

  /// Heading 3 — 18px / SemiBold 600.
  static const TextStyle heading3 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: AppColors.textPrimary,
    fontFamilyFallback: headingFontFallback,
  );

  /// Body Large — 16px / Regular 400.
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.55,
    color: AppColors.textPrimary,
    fontFamilyFallback: bodyFontFallback,
  );

  /// Body Medium — 14px / Regular 400.
  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.55,
    color: AppColors.textPrimary,
    fontFamilyFallback: bodyFontFallback,
  );

  /// Body Small / Label — 13px / Medium 500.
  static const TextStyle label = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.45,
    color: AppColors.textPrimary,
    fontFamilyFallback: bodyFontFallback,
  );

  /// Caption / Tabular — 12px / Medium 500.
  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.4,
    color: AppColors.textSecondary,
    fontFamilyFallback: bodyFontFallback,
  );

  /// Tabular numeric style for phone numbers, OTP digits, and timers.
  static const TextStyle tabularNumber = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: AppColors.textPrimary,
    fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
    fontFamilyFallback: bodyFontFallback,
  );

  /// Button text label style.
  static const TextStyle button = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.25,
    fontFamilyFallback: bodyFontFallback,
  );

  // Backward-compatible aliases.
  static const TextStyle displayValue = display;
  static const TextStyle sectionTitle = heading3;
  static const TextStyle body = bodyMedium;
}
