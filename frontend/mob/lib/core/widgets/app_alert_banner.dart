import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/constants/app_constants.dart';
import 'package:flutter_application_1/core/theme/app_text_styles.dart';
import 'package:flutter_application_1/core/utils/extensions.dart';
import 'package:flutter_application_1/core/widgets/primary_button.dart';

/// Semantic tone for [AppAlertBanner].
enum AppAlertTone { error, warning, success, info }

/// Reusable soft-tinted alert banner (`12px` radius, semantic icon + text,
/// optional inline action button) with downward drop-curtain entrance and
/// full Light / Warm Dark theme awareness.
class AppAlertBanner extends StatelessWidget {
  /// Creates an [AppAlertBanner].
  const AppAlertBanner({
    super.key,
    required this.title,
    this.message,
    this.tone = AppAlertTone.error,
    this.icon,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
    this.actionIsPrimary = false,
  });

  final String title;
  final String? message;
  final AppAlertTone tone;
  final IconData? icon;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;
  final bool actionIsPrimary;

  @override
  Widget build(BuildContext context) {
    final colors = context.herafyColors;
    final Color foregroundColor;
    final Color backgroundColor;
    final IconData defaultIcon;

    switch (tone) {
      case AppAlertTone.error:
        foregroundColor = colors.error;
        backgroundColor = colors.errorBg;
        defaultIcon = Icons.error_outline;
      case AppAlertTone.warning:
        foregroundColor = colors.warning;
        backgroundColor = colors.warningBg;
        defaultIcon = Icons.warning_amber_rounded;
      case AppAlertTone.success:
        foregroundColor = colors.success;
        backgroundColor = colors.successBg;
        defaultIcon = Icons.check_circle_outline;
      case AppAlertTone.info:
        foregroundColor = colors.info;
        backgroundColor = colors.infoBg;
        defaultIcon = Icons.info_outline;
    }

    final banner = Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(AppConstants.cardRadius),
          border: Border.all(
            color: foregroundColor.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(
                icon ?? defaultIcon,
                color: foregroundColor,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.label.copyWith(
                      color: foregroundColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  if (message != null && message!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      message!,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: colors.textPrimary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                  if (actionLabel != null && onAction != null) ...[
                    const SizedBox(height: 12),
                    PrimaryButton(
                      label: actionLabel!,
                      icon: actionIcon,
                      onPressed: onAction,
                      fullWidth: false,
                      variant: actionIsPrimary
                          ? PrimaryButtonVariant.primary
                          : PrimaryButtonVariant.outline,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );

    if (MediaQuery.disableAnimationsOf(context)) return banner;

    return banner
        .animate()
        .fadeIn(duration: 240.ms, curve: Curves.easeOutCubic)
        .slideY(
          begin: -0.14,
          end: 0,
          duration: 280.ms,
          curve: Curves.easeOutCubic,
        );
  }
}
