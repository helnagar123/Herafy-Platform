import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/constants/app_constants.dart';
import 'package:flutter_application_1/core/theme/app_text_styles.dart';
import 'package:flutter_application_1/core/utils/extensions.dart';
import 'package:flutter_application_1/core/widgets/curtain_transition.dart';
import 'package:flutter_application_1/core/widgets/herafy_logo.dart';
import 'package:flutter_application_1/core/widgets/theme_toggle_button.dart';

/// Paints a subtle architectural blueprint dot grid inside [AuthHeader].
class _ArchBlueprintPainter extends CustomPainter {
  const _ArchBlueprintPainter({required this.dotColor});

  final Color dotColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = dotColor;
    for (var y = 10.0; y < size.height; y += 18.0) {
      for (var x = 10.0; x < size.width; x += 18.0) {
        canvas.drawCircle(Offset(x, y), 1.1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ArchBlueprintPainter oldDelegate) =>
      oldDelegate.dotColor != dotColor;
}

/// Creative architectural curved header banner for authentication screens.
///
/// Adapts between Herafy Light terracotta (`#B65D3A`) and Warm Dark espresso
/// terracotta (`#2C1B14` with `#B65D3A` border), featuring compact [HerafyLogo],
/// optional step pill, optional back action, and Light/Dark toggle.
class AuthHeader extends StatelessWidget {
  /// Creates an [AuthHeader].
  const AuthHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.subtitleWidget,
    this.icon,
    this.stepLabel,
    this.showLogo = false,
    this.centered = false,
    this.onBack,
    this.onToggleTheme,
  });

  final String title;
  final String? subtitle;
  final Widget? subtitleWidget;
  final IconData? icon;
  final String? stepLabel;
  final bool showLogo;
  final bool centered;
  final VoidCallback? onBack;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final colors = context.herafyColors;
    final isDark = context.isDarkMode;
    final alignment = centered
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.start;
    final textAlign = centered ? TextAlign.center : TextAlign.start;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: colors.archHeaderBg,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
        border: isDark
            ? Border(
                bottom: BorderSide(
                  color: colors.archHeaderAccent.withValues(alpha: 0.45),
                  width: 1.5,
                ),
              )
            : null,
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
        child: CustomPaint(
          painter: _ArchBlueprintPainter(
            dotColor: Colors.white.withValues(alpha: isDark ? 0.08 : 0.14),
          ),
          child: SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppConstants.maxFormWidth + 40,
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppConstants.pagePadding,
                    12,
                    AppConstants.pagePadding,
                    40,
                  ),
                  child: Column(
                    crossAxisAlignment: alignment,
                    children: [
                      Row(
                        children: [
                          if (onBack != null) ...[
                            Material(
                              color: Colors.white.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(
                                AppConstants.buttonRadius,
                              ),
                              child: IconButton(
                                onPressed: onBack,
                                tooltip: 'رجوع',
                                color: colors.onPrimary,
                                constraints: const BoxConstraints(
                                  minWidth: 44,
                                  minHeight: 44,
                                ),
                                icon: const Icon(Icons.arrow_back, size: 20),
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                          if (showLogo)
                            const HerafyLogo(
                              size: HerafyLogoSize.compact,
                              onDarkHeader: true,
                            )
                          else if (icon != null)
                            Container(
                              width: 40,
                              height: 40,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.28),
                                ),
                              ),
                              child: Icon(
                                icon,
                                color: colors.onPrimary,
                                size: 22,
                              ),
                            ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: stepLabel != null && stepLabel!.isNotEmpty
                                  ? Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(
                                          alpha: 0.16,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Text(
                                        stepLabel!,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.caption.copyWith(
                                          color: colors.onPrimary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          ),
                          if (onToggleTheme != null) ...[
                            const SizedBox(width: 8),
                            ThemeToggleButton(
                              onToggle: onToggleTheme!,
                              onHeaderSurface: true,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 18),
                      CurtainReveal(
                        delay: const Duration(milliseconds: 40),
                        child: Text(
                          title,
                          style: AppTextStyles.heading1.copyWith(
                            fontSize: 23,
                            color: colors.onPrimary,
                          ),
                          textAlign: textAlign,
                        ),
                      ),
                      if (subtitleWidget != null) ...[
                        const SizedBox(height: 8),
                        CurtainReveal(
                          delay: const Duration(milliseconds: 90),
                          child: DefaultTextStyle.merge(
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: colors.onPrimary.withValues(alpha: 0.9),
                            ),
                            child: subtitleWidget!,
                          ),
                        ),
                      ] else if (subtitle != null && subtitle!.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        CurtainReveal(
                          delay: const Duration(milliseconds: 90),
                          child: Text(
                            subtitle!,
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: colors.onPrimary.withValues(alpha: 0.88),
                            ),
                            textAlign: textAlign,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
