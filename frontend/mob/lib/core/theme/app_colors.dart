import 'package:material_ui/material_ui.dart';

/// Baseline static light semantic color tokens mapped from `HERAFY_DESIGN_SYSTEM.md` §3.1.
///
/// Prefer reading theme-aware colors via `context.herafyColors` ([HerafyColors])
/// so widgets automatically adapt between Light Mode and Warm Dark Mode.
abstract final class AppColors {
  // Brand / Primary actions (10% visual accent)
  static const Color primary = Color(0xFFB65D3A);
  static const Color primaryHover = Color(0xFF8F452C);
  static const Color primaryActive = Color(0xFF7A3923);
  static const Color primaryLight = Color(0xFFF5E9E3);
  static const Color primaryTint = Color(0xFFFBF5F1);
  static const Color onPrimary = Color(0xFFFFFFFF);

  // Neutral backgrounds & surfaces (60% background / 30% surfaces & borders)
  static const Color background = Color(0xFFFAF9F7);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF5F2EE);

  // Typography
  static const Color textPrimary = Color(0xFF292521);
  static const Color textSecondary = Color(0xFF77716B);
  static const Color textMuted = Color(0xFFA19A93);

  // Borders & Dividers (flat 1px separation, no heavy shadows)
  static const Color border = Color(0xFFEAE5DF);
  static const Color divider = Color(0xFFF0ECE7);

  // Semantic statuses
  static const Color success = Color(0xFF1F7A4C);
  static const Color successBg = Color(0xFFEEF7F2);

  static const Color warning = Color(0xFFB45309);
  static const Color warningBg = Color(0xFFFEF6E7);

  static const Color error = Color(0xFFB91C1C);
  static const Color errorBg = Color(0xFFFDECEC);

  static const Color info = Color(0xFF374151);
  static const Color infoBg = Color(0xFFF3F4F6);
}

/// Theme-aware semantic color extension supporting both Herafy Light Mode and
/// Herafy Warm Dark Mode (`design.md` §11.4).
@immutable
class HerafyColors extends ThemeExtension<HerafyColors> {
  /// Creates a [HerafyColors] palette.
  const HerafyColors({
    required this.primary,
    required this.primaryAccent,
    required this.primaryHover,
    required this.primaryActive,
    required this.primaryLight,
    required this.primaryTint,
    required this.onPrimary,
    required this.archHeaderBg,
    required this.archHeaderAccent,
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.border,
    required this.divider,
    required this.success,
    required this.successBg,
    required this.warning,
    required this.warningBg,
    required this.error,
    required this.errorBg,
    required this.info,
    required this.infoBg,
  });

  /// Official Herafy Light Mode semantic palette.
  static const HerafyColors light = HerafyColors(
    primary: AppColors.primary,
    primaryAccent: AppColors.primary,
    primaryHover: AppColors.primaryHover,
    primaryActive: AppColors.primaryActive,
    primaryLight: AppColors.primaryLight,
    primaryTint: AppColors.primaryTint,
    onPrimary: AppColors.onPrimary,
    archHeaderBg: AppColors.primary,
    archHeaderAccent: AppColors.primaryActive,
    background: AppColors.background,
    surface: AppColors.surface,
    surfaceMuted: AppColors.surfaceMuted,
    textPrimary: AppColors.textPrimary,
    textSecondary: AppColors.textSecondary,
    textMuted: AppColors.textMuted,
    border: AppColors.border,
    divider: AppColors.divider,
    success: AppColors.success,
    successBg: AppColors.successBg,
    warning: AppColors.warning,
    warningBg: AppColors.warningBg,
    error: AppColors.error,
    errorBg: AppColors.errorBg,
    info: AppColors.info,
    infoBg: AppColors.infoBg,
  );

  /// Approved Herafy Warm Dark Mode semantic palette (warm espresso-stone + terracotta).
  static const HerafyColors dark = HerafyColors(
    primary: Color(0xFFB65D3A),
    primaryAccent: Color(0xFFE08A68),
    primaryHover: Color(0xFF9E4E30),
    primaryActive: Color(0xFF843E24),
    primaryLight: Color(0xFF35231B),
    primaryTint: Color(0xFF291E19),
    onPrimary: Color(0xFFFFFFFF),
    archHeaderBg: Color(0xFF2C1B14),
    archHeaderAccent: Color(0xFFB65D3A),
    background: Color(0xFF171412),
    surface: Color(0xFF211D1A),
    surfaceMuted: Color(0xFF2C2622),
    textPrimary: Color(0xFFF5F1EC),
    textSecondary: Color(0xFFB7AEA6),
    textMuted: Color(0xFF8A8179),
    border: Color(0xFF3A322C),
    divider: Color(0xFF2E2823),
    success: Color(0xFF4ADE80),
    successBg: Color(0xFF14291E),
    warning: Color(0xFFFBBF24),
    warningBg: Color(0xFF2E210E),
    error: Color(0xFFF87171),
    errorBg: Color(0xFF331717),
    info: Color(0xFFCBD5E1),
    infoBg: Color(0xFF252930),
  );

  final Color primary;
  final Color primaryAccent;
  final Color primaryHover;
  final Color primaryActive;
  final Color primaryLight;
  final Color primaryTint;
  final Color onPrimary;
  final Color archHeaderBg;
  final Color archHeaderAccent;
  final Color background;
  final Color surface;
  final Color surfaceMuted;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color border;
  final Color divider;
  final Color success;
  final Color successBg;
  final Color warning;
  final Color warningBg;
  final Color error;
  final Color errorBg;
  final Color info;
  final Color infoBg;

  @override
  HerafyColors copyWith({
    Color? primary,
    Color? primaryAccent,
    Color? primaryHover,
    Color? primaryActive,
    Color? primaryLight,
    Color? primaryTint,
    Color? onPrimary,
    Color? archHeaderBg,
    Color? archHeaderAccent,
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? border,
    Color? divider,
    Color? success,
    Color? successBg,
    Color? warning,
    Color? warningBg,
    Color? error,
    Color? errorBg,
    Color? info,
    Color? infoBg,
  }) {
    return HerafyColors(
      primary: primary ?? this.primary,
      primaryAccent: primaryAccent ?? this.primaryAccent,
      primaryHover: primaryHover ?? this.primaryHover,
      primaryActive: primaryActive ?? this.primaryActive,
      primaryLight: primaryLight ?? this.primaryLight,
      primaryTint: primaryTint ?? this.primaryTint,
      onPrimary: onPrimary ?? this.onPrimary,
      archHeaderBg: archHeaderBg ?? this.archHeaderBg,
      archHeaderAccent: archHeaderAccent ?? this.archHeaderAccent,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      border: border ?? this.border,
      divider: divider ?? this.divider,
      success: success ?? this.success,
      successBg: successBg ?? this.successBg,
      warning: warning ?? this.warning,
      warningBg: warningBg ?? this.warningBg,
      error: error ?? this.error,
      errorBg: errorBg ?? this.errorBg,
      info: info ?? this.info,
      infoBg: infoBg ?? this.infoBg,
    );
  }

  @override
  HerafyColors lerp(ThemeExtension<HerafyColors>? other, double t) {
    if (other is! HerafyColors) return this;
    return HerafyColors(
      primary: Color.lerp(primary, other.primary, t) ?? primary,
      primaryAccent:
          Color.lerp(primaryAccent, other.primaryAccent, t) ?? primaryAccent,
      primaryHover:
          Color.lerp(primaryHover, other.primaryHover, t) ?? primaryHover,
      primaryActive:
          Color.lerp(primaryActive, other.primaryActive, t) ?? primaryActive,
      primaryLight:
          Color.lerp(primaryLight, other.primaryLight, t) ?? primaryLight,
      primaryTint: Color.lerp(primaryTint, other.primaryTint, t) ?? primaryTint,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t) ?? onPrimary,
      archHeaderBg:
          Color.lerp(archHeaderBg, other.archHeaderBg, t) ?? archHeaderBg,
      archHeaderAccent:
          Color.lerp(archHeaderAccent, other.archHeaderAccent, t) ??
          archHeaderAccent,
      background: Color.lerp(background, other.background, t) ?? background,
      surface: Color.lerp(surface, other.surface, t) ?? surface,
      surfaceMuted:
          Color.lerp(surfaceMuted, other.surfaceMuted, t) ?? surfaceMuted,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t) ?? textPrimary,
      textSecondary:
          Color.lerp(textSecondary, other.textSecondary, t) ?? textSecondary,
      textMuted: Color.lerp(textMuted, other.textMuted, t) ?? textMuted,
      border: Color.lerp(border, other.border, t) ?? border,
      divider: Color.lerp(divider, other.divider, t) ?? divider,
      success: Color.lerp(success, other.success, t) ?? success,
      successBg: Color.lerp(successBg, other.successBg, t) ?? successBg,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
      warningBg: Color.lerp(warningBg, other.warningBg, t) ?? warningBg,
      error: Color.lerp(error, other.error, t) ?? error,
      errorBg: Color.lerp(errorBg, other.errorBg, t) ?? errorBg,
      info: Color.lerp(info, other.info, t) ?? info,
      infoBg: Color.lerp(infoBg, other.infoBg, t) ?? infoBg,
    );
  }
}
