import 'package:material_ui/material_ui.dart';

/// Shared typography tokens complementing [ThemeData.textTheme].
abstract final class AppTextStyles {
  /// Prominent display style for key numeric values and hero labels.
  static const TextStyle displayValue = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 1.2,
  );

  /// Section header title style.
  static const TextStyle sectionTitle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.3,
  );

  /// Standard body text style.
  static const TextStyle body = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.45,
  );

  /// Secondary caption and helper text style.
  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.35,
  );
}
