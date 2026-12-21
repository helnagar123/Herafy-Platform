import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/constants/app_constants.dart';
import 'package:flutter_application_1/core/utils/extensions.dart';

/// Accessible Light / Warm Dark mode toggle button sized to `>= 44×44px`.
class ThemeToggleButton extends StatelessWidget {
  /// Creates a [ThemeToggleButton].
  const ThemeToggleButton({
    super.key,
    required this.onToggle,
    this.onHeaderSurface = false,
  });

  /// Invoked when the user switches between Light Mode and Warm Dark Mode.
  final VoidCallback onToggle;

  /// Renders a subtle translucent pill when placed on top of [AuthArchHeader].
  final bool onHeaderSurface;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final colors = context.herafyColors;
    final tooltip = isDark ? 'تفعيل الوضع الفاتح' : 'تفعيل الوضع الداكن';

    return Tooltip(
      message: tooltip,
      child: Material(
        color: onHeaderSurface
            ? colors.onPrimary.withValues(alpha: 0.16)
            : colors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
        child: InkWell(
          key: const Key('theme_toggle_btn'),
          onTap: onToggle,
          borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
          child: SizedBox(
            width: 44,
            height: 44,
            child: AnimatedSwitcher(
              duration: AppConstants.animationDuration,
              transitionBuilder: (Widget child, Animation<double> animation) {
                return RotationTransition(
                  turns: Tween<double>(begin: 0.75, end: 1.0).animate(
                    CurvedAnimation(parent: animation, curve: Curves.easeOut),
                  ),
                  child: FadeTransition(opacity: animation, child: child),
                );
              },
              child: Icon(
                isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                key: ValueKey<bool>(isDark),
                size: 20,
                color: onHeaderSurface
                    ? colors.onPrimary
                    : colors.primaryAccent,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
