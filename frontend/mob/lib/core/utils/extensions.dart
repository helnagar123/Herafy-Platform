import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/theme/app_colors.dart';

/// Convenience extensions on [BuildContext] for theme, colors, media query, and UI feedback.
extension BuildContextExtensions on BuildContext {
  /// Shortcut to [Theme.of].
  ThemeData get theme => Theme.of(this);

  /// Shortcut to [ThemeData.colorScheme].
  ColorScheme get colorScheme => theme.colorScheme;

  /// Shortcut to theme-aware Herafy semantic colors ([HerafyColors]).
  HerafyColors get herafyColors =>
      theme.extension<HerafyColors>() ?? HerafyColors.light;

  /// Whether Warm Dark Mode is active in the current [Theme].
  bool get isDarkMode => theme.brightness == Brightness.dark;

  /// Shortcut to [ThemeData.textTheme].
  TextTheme get textTheme => theme.textTheme;

  /// Shortcut to [MediaQuery.sizeOf].
  Size get screenSize => MediaQuery.sizeOf(this);

  /// Displays a standard [SnackBar] message via [ScaffoldMessenger].
  void showSnackBar(
    String message, {
    Duration duration = const Duration(seconds: 3),
  }) {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), duration: duration));
  }
}

/// Convenience extensions on nullable [String] values.
extension NullableStringExtensions on String? {
  /// Returns true when the string is null, empty, or whitespace-only.
  bool get isNullOrBlank => this == null || this!.trim().isEmpty;
}
