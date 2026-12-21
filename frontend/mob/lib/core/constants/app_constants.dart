/// Application-wide constants shared across features.
abstract final class AppConstants {
  /// Arabic display name of the application.
  static const String appName = 'حرفي';

  /// Default screen and section padding in logical pixels.
  static const double defaultPadding = 16.0;

  /// Screen horizontal page margin.
  static const double pagePadding = 20.0;

  /// Maximum readable form width for larger mobile/tablet screens.
  static const double maxFormWidth = 480.0;

  /// Corner radius for buttons and form inputs (Design System: 8px).
  static const double buttonRadius = 8.0;

  /// Corner radius for cards and alert banners (Design System: 12px).
  static const double cardRadius = 12.0;

  /// Corner radius for badges and status tags (Design System: 6px).
  static const double badgeRadius = 6.0;

  /// Backward-compatible alias for default card corner radius.
  static const double defaultBorderRadius = cardRadius;

  /// Android bottom navigation bar height (Design System §11: 64px).
  static const double bottomNavHeight = 64.0;

  /// Minimum interactive touch target dimension (Design System §11: >= 44px).
  static const double minTouchTarget = 48.0;

  /// Standard animation duration for subtle UI state transitions.
  static const Duration animationDuration = Duration(milliseconds: 220);

  /// Duration for the architectural Curtain-Drop ("الستارة") transition.
  static const Duration curtainDuration = Duration(milliseconds: 520);

  /// Default network request timeout duration.
  static const Duration requestTimeout = Duration(seconds: 30);

  /// Expected number of digits in an SMS OTP code (configurable pending backend contract).
  static const int otpLength = 6;

  /// Cooldown before the user can request another SMS OTP code.
  static const int otpResendCooldownSeconds = 60;

  /// UX-level minimum password length (backend remains authoritative).
  static const int minPasswordLength = 8;

  /// Secure storage key for the persisted authentication session payload.
  static const String authSessionStorageKey = 'herafy_auth_session_v1';

  /// Storage key for the persisted light/dark theme preference.
  static const String themeModeStorageKey = 'herafy_theme_mode_v1';
}
