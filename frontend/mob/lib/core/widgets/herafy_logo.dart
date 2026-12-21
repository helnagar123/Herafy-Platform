import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/constants/app_constants.dart';
import 'package:flutter_application_1/core/theme/app_text_styles.dart';
import 'package:flutter_application_1/core/utils/extensions.dart';

/// Size presets for [HerafyLogo].
enum HerafyLogoSize { compact, medium, large }

/// Native Flutter implementation of the approved Herafy brand mark:
/// a geometric terracotta square containing the Arabic letter **ح**
/// beside the wordmark **حرفي**. Adapts cleanly to Light Mode, Warm Dark Mode,
/// and inverted arch headers (`onDarkHeader: true`).
class HerafyLogo extends StatelessWidget {
  /// Creates a [HerafyLogo].
  const HerafyLogo({
    super.key,
    this.size = HerafyLogoSize.medium,
    this.showWordmark = true,
    this.onDarkHeader = false,
  });

  /// Visual size preset.
  final HerafyLogoSize size;

  /// Whether to render the Arabic wordmark beside the terracotta emblem.
  final bool showWordmark;

  /// Uses high-contrast white/translucent styling when placed on [AuthArchHeader].
  final bool onDarkHeader;

  double get _boxSize => switch (size) {
    HerafyLogoSize.compact => 30,
    HerafyLogoSize.medium => 38,
    HerafyLogoSize.large => 52,
  };

  double get _letterFontSize => switch (size) {
    HerafyLogoSize.compact => 17,
    HerafyLogoSize.medium => 22,
    HerafyLogoSize.large => 30,
  };

  double get _wordmarkFontSize => switch (size) {
    HerafyLogoSize.compact => 18,
    HerafyLogoSize.medium => 23,
    HerafyLogoSize.large => 30,
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.herafyColors;
    final boxColor = onDarkHeader
        ? Colors.white.withValues(alpha: 0.16)
        : colors.primary;
    final boxBorder = onDarkHeader
        ? Border.all(color: Colors.white.withValues(alpha: 0.3), width: 1)
        : null;
    final wordmarkColor = onDarkHeader ? colors.onPrimary : colors.textPrimary;

    return Semantics(
      label: AppConstants.appName,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: _boxSize,
            height: _boxSize,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: boxColor,
              borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
              border: boxBorder,
            ),
            child: Text(
              'ح',
              style: TextStyle(
                color: colors.onPrimary,
                fontSize: _letterFontSize,
                fontWeight: FontWeight.w800,
                height: 1.0,
                fontFamilyFallback: AppTextStyles.headingFontFallback,
              ),
            ),
          ),
          if (showWordmark) ...[
            const SizedBox(width: 10),
            Text(
              AppConstants.appName,
              style: TextStyle(
                color: wordmarkColor,
                fontSize: _wordmarkFontSize,
                fontWeight: FontWeight.w800,
                height: 1.1,
                fontFamilyFallback: AppTextStyles.headingFontFallback,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
