import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/constants/app_constants.dart';
import 'package:flutter_application_1/core/routing/app_routes.dart';
import 'package:flutter_application_1/core/theme/app_text_styles.dart';
import 'package:flutter_application_1/core/utils/extensions.dart';
import 'package:flutter_application_1/core/widgets/curtain_transition.dart';
import 'package:flutter_application_1/core/widgets/primary_button.dart';
import 'package:flutter_application_1/features/auth/controllers/auth_controller.dart';

/// Password Change Success confirmation screen with Curtain Reveal and
/// Light / Warm Dark Mode support.
class PasswordResetSuccessScreen extends StatelessWidget {
  /// Creates a [PasswordResetSuccessScreen].
  const PasswordResetSuccessScreen({super.key, required this.controller});

  final AuthController controller;

  void _goToLogin(BuildContext context) {
    controller.acknowledgePasswordResetSuccess();
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.herafyColors;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Center(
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
                        Container(
                          width: 60,
                          height: 60,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: colors.successBg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: colors.success.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Icon(
                            Icons.check_circle_outline,
                            color: colors.success,
                            size: 32,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'تم تغيير كلمة المرور بنجاح',
                          style: AppTextStyles.heading2.copyWith(
                            color: colors.textPrimary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'يمكنك الآن تسجيل الدخول باستخدام بريدك الإلكتروني وكلمة المرور الجديدة.',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: colors.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        PrimaryButton(
                          key: const Key('reset_success_login_btn'),
                          label: 'الانتقال إلى تسجيل الدخول',
                          onPressed: () => _goToLogin(context),
                        ),
                      ],
                    ),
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
