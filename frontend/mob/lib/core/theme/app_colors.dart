import 'package:material_ui/material_ui.dart';

/// Application color tokens shared by light and dark themes.
abstract final class AppColors {
  /// Primary seed color used to generate the Material 3 [ColorScheme].
  static const Color seed = Color(0xFF6750A4);

  /// Semantic success accent color.
  static const Color success = Color(0xFF2E7D32);

  /// Semantic warning accent color.
  static const Color warning = Color(0xFFED6C02);

  /// Semantic error accent color.
  static const Color error = Color(0xFFB3261E);

  /// Light surface background color.
  static const Color lightBackground = Color(0xFFFEF7FF);

  /// Dark surface background color.
  static const Color darkBackground = Color(0xFF141218);
}
