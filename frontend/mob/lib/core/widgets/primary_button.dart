import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/constants/app_constants.dart';
import 'package:flutter_application_1/core/theme/app_text_styles.dart';
import 'package:flutter_application_1/core/utils/extensions.dart';

/// Visual style variants aligned with `HERAFY_DESIGN_SYSTEM.md` §9.
enum PrimaryButtonVariant { primary, secondary, outline, danger }

/// Reusable full-width action button with built-in loading state and
/// Light / Warm Dark theme awareness (`8px` radius, `>= 48px` height).
class PrimaryButton extends StatelessWidget {
  /// Creates a [PrimaryButton].
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.loadingLabel,
    this.icon,
    this.variant = PrimaryButtonVariant.primary,
    this.fullWidth = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final String? loadingLabel;
  final IconData? icon;
  final PrimaryButtonVariant variant;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final colors = context.herafyColors;
    final effectiveOnPressed = isLoading ? null : onPressed;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
    );

    final Color backgroundColor;
    final Color foregroundColor;
    final BorderSide? borderSide;

    switch (variant) {
      case PrimaryButtonVariant.primary:
        backgroundColor = colors.primary;
        foregroundColor = colors.onPrimary;
        borderSide = null;
      case PrimaryButtonVariant.secondary:
        backgroundColor = colors.primaryLight;
        foregroundColor = colors.primaryAccent;
        borderSide = null;
      case PrimaryButtonVariant.outline:
        backgroundColor = colors.surface;
        foregroundColor = colors.textPrimary;
        borderSide = BorderSide(color: colors.border, width: 1);
      case PrimaryButtonVariant.danger:
        backgroundColor = colors.error;
        foregroundColor = context.isDarkMode
            ? colors.background
            : colors.onPrimary;
        borderSide = null;
    }

    final child = isLoading
        ? Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: foregroundColor,
                ),
              ),
              if (loadingLabel != null && loadingLabel!.isNotEmpty) ...[
                const SizedBox(width: 10),
                Flexible(
                  child: Text(loadingLabel!, overflow: TextOverflow.ellipsis),
                ),
              ],
            ],
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18),
                const SizedBox(width: 8),
              ],
              Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
            ],
          );

    final style = FilledButton.styleFrom(
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      disabledBackgroundColor: backgroundColor.withValues(alpha: 0.5),
      disabledForegroundColor: foregroundColor.withValues(alpha: 0.85),
      elevation: 0,
      side: borderSide,
      minimumSize: Size(
        fullWidth ? double.infinity : 0,
        AppConstants.minTouchTarget,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      textStyle: AppTextStyles.button,
      shape: shape,
    );

    final button = FilledButton(
      onPressed: effectiveOnPressed,
      style: style,
      child: child,
    );

    if (!fullWidth) return button;
    return SizedBox(width: double.infinity, child: button);
  }
}
