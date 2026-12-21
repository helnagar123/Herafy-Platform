import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/constants/app_constants.dart';
import 'package:flutter_application_1/core/routing/app_routes.dart';
import 'package:flutter_application_1/core/utils/extensions.dart';
import 'package:flutter_application_1/core/utils/validators.dart';
import 'package:flutter_application_1/core/widgets/app_text_field.dart';
import 'package:flutter_application_1/core/widgets/curtain_transition.dart';
import 'package:flutter_application_1/core/widgets/primary_button.dart';
import 'package:flutter_application_1/features/auth/controllers/auth_controller.dart';
import 'package:flutter_application_1/features/auth/widgets/auth_failure_banner.dart';
import 'package:flutter_application_1/features/auth/widgets/auth_header.dart';

/// Forgot Password screen with Creative Arch Header, Curtain Reveal, and
/// Light / Warm Dark Mode support.
class ForgotPasswordScreen extends StatefulWidget {
  /// Creates a [ForgotPasswordScreen].
  const ForgotPasswordScreen({
    super.key,
    required this.controller,
    this.onToggleTheme,
  });

  final AuthController controller;
  final VoidCallback? onToggleTheme;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    widget.controller.clearError();
    if (!_formKey.currentState!.validate()) return;

    final succeeded = await widget.controller.requestPasswordReset(
      _phoneController.text,
    );

    if (!mounted || !succeeded) return;
    if (widget.controller.state.hasPendingOtp) {
      context.push(AppRoutes.otpVerification);
    }
  }

  void _backToLogin() {
    widget.controller.clearError();
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.herafyColors;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final state = widget.controller.state;
        final isLoading = state.isLoading;
        final failure = state.failure;

        return Scaffold(
          backgroundColor: colors.background,
          body: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AuthHeader(
                  icon: Icons.vpn_key_outlined,
                  stepLabel: 'استعادة الحساب',
                  title: 'استعادة كلمة المرور',
                  subtitle: 'أدخل رقم الهاتف المسجل في حسابك لإرسال رمز تحقق SMS وإعادة تعيين كلمة المرور.',
                  onBack: isLoading ? null : _backToLogin,
                  onToggleTheme: widget.onToggleTheme,
                ),
                Transform.translate(
                  offset: const Offset(0, -22),
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.pagePadding,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: AppConstants.maxFormWidth,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              CurtainReveal(
                                delay: const Duration(milliseconds: 90),
                                child: Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(20),
                                    child: Form(
                                      key: _formKey,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          if (failure != null) ...[
                                            AuthFailureBanner(
                                              failure: failure,
                                              onRetry: _submit,
                                            ),
                                            const SizedBox(height: 16),
                                          ],
                                          AppTextField(
                                            key: const Key(
                                              'forgot_phone_field',
                                            ),
                                            label: 'رقم الهاتف المسجل',
                                            controller: _phoneController,
                                            isRequired: true,
                                            forceLtr: true,
                                            enabled: !isLoading,
                                            hintText: '01012345678',
                                            prefixIcon: Icons.phone_outlined,
                                            keyboardType: TextInputType.phone,
                                            textInputAction:
                                                TextInputAction.done,
                                            maxLength: 11,
                                            inputFormatters: <TextInputFormatter>[
                                              FilteringTextInputFormatter.allow(
                                                RegExp(r'[0-9٠-٩۰-۹]'),
                                              ),
                                            ],
                                            autofillHints: const <String>[
                                              AutofillHints.telephoneNumber,
                                            ],
                                            errorText: failure?.firstFieldError(
                                              const <String>[
                                                'phone',
                                                'phoneNumber',
                                              ],
                                            ),
                                            validator: Validators.egyptianPhone,
                                            onChanged: (_) =>
                                                widget.controller.clearError(),
                                            onFieldSubmitted: (_) => _submit(),
                                          ),
                                          const SizedBox(height: 20),
                                          PrimaryButton(
                                            key: const Key('forgot_submit_btn'),
                                            label: 'إرسال رمز التحقق',
                                            loadingLabel: 'جاري الإرسال...',
                                            isLoading: isLoading,
                                            onPressed: _submit,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Center(
                                child: TextButton(
                                  key: const Key('forgot_back_login_btn'),
                                  onPressed: isLoading ? null : _backToLogin,
                                  style: TextButton.styleFrom(
                                    foregroundColor: colors.textSecondary,
                                  ),
                                  child: const Text('العودة لتسجيل الدخول'),
                                ),
                              ),
                            ],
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
      },
    );
  }
}
