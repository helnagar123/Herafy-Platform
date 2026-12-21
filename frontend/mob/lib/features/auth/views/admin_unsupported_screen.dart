import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/constants/app_constants.dart';
import 'package:flutter_application_1/core/theme/app_text_styles.dart';
import 'package:flutter_application_1/core/utils/extensions.dart';
import 'package:flutter_application_1/core/widgets/curtain_transition.dart';
import 'package:flutter_application_1/core/widgets/herafy_logo.dart';
import 'package:flutter_application_1/core/widgets/primary_button.dart';
import 'package:flutter_application_1/core/widgets/theme_toggle_button.dart';
import 'package:flutter_application_1/features/auth/controllers/auth_controller.dart';

/// Dedicated mobile notice screen for `UserRole.administrator` accounts,
/// supporting Light / Warm Dark Mode and Curtain Reveal entrance.
class AdminUnsupportedScreen extends StatelessWidget {
  /// Creates an [AdminUnsupportedScreen].
  const AdminUnsupportedScreen({
    super.key,
    required this.controller,
    this.onToggleTheme,
  });

  final AuthController controller;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final colors = context.herafyColors;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Stack(
          children: [
            if (onToggleTheme != null)
              PositionedDirectional(
                top: 12,
                end: 16,
                child: ThemeToggleButton(onToggle: onToggleTheme!),
              ),
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppConstants.pagePadding),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppConstants.maxFormWidth,
                  ),
                  child: CurtainReveal(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const HerafyLogo(size: HerafyLogoSize.medium),
                            const SizedBox(height: 24),
                            Container(
                              width: 58,
                              height: 58,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: colors.errorBg,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: colors.error.withValues(alpha: 0.3),
                                ),
                              ),
                              child: Icon(
                                Icons.admin_panel_settings_outlined,
                                color: colors.error,
                                size: 30,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: colors.surfaceMuted,
                                borderRadius: BorderRadius.circular(
                                  AppConstants.badgeRadius,
                                ),
                              ),
                              child: Text(
                                '403 · صلاحية إدارة للويب فقط',
                                style: AppTextStyles.caption.copyWith(
                                  color: colors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'لوحة الإدارة متاحة على الويب فقط',
                              style: AppTextStyles.heading2.copyWith(
                                color: colors.textPrimary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'هذا الحساب يملك صلاحية مدير المنصة. لإدارة النظام والمستخدمين، يرجى تسجيل الدخول عبر لوحة الإدارة على المتصفح، أو تبديل الحساب للدخول كعميل أو مقدم خدمة.',
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: colors.textSecondary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 24),
                            PrimaryButton(
                              key: const Key('admin_logout_btn'),
                              label: 'تسجيل الخروج وتبديل الحساب',
                              icon: Icons.logout,
                              onPressed: controller.logout,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
