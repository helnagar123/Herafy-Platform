/// Application-wide constants shared across features.
abstract final class AppConstants {
  /// Display name of the application.
  static const String appName = 'Harfy';

  /// Default screen and section padding in logical pixels.
  static const double defaultPadding = 16.0;

  /// Default corner radius for cards, buttons, and inputs.
  static const double defaultBorderRadius = 12.0;

  /// Standard animation duration for UI transitions.
  static const Duration animationDuration = Duration(milliseconds: 250);

  /// Default network request timeout duration.
  static const Duration requestTimeout = Duration(seconds: 30);
}
