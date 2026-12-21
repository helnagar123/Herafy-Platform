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

/// Reset Password screen with Creative Arch Header, Curtain Reveal, and
/// Light / Warm Dark Mode support.
class ResetPasswordScreen extends StatefulWidget {
  /// Creates a [ResetPasswordScreen].
  const ResetPasswordScreen({
    super.key,
    required this.controller,
    this.onToggleTheme,
  });

  final AuthController controller;
  final VoidCallback? onToggleTheme;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _confirmFocusNode = FocusNode();

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _confirmFocusNode.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    widget.controller.clearError();
    if (!_formKey.currentState!.validate()) return;

    final succeeded = await widget.controller.resetPassword(
      _passwordController.text,
    );

    if (!mounted || !succeeded) return;
    context.go(AppRoutes.resetPasswordSuccess);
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
                  icon: Icons.lock_reset_outlined,
                  stepLabel: 'تحديث الأمان',
                  title: 'تعيين كلمة مرور جديدة',
                  subtitle: 'اختر كلمة مرور قوية مكونة من 8 أحرف على الأقل مع أرقام وحروف.',
                  onBack: isLoading ? null : () => context.go(AppRoutes.login),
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
                          child: CurtainReveal(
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
                                        key: const Key('reset_password_field'),
                                        label: 'كلمة المرور الجديدة',
                                        controller: _passwordController,
                                        isRequired: true,
                                        isPassword: true,
                                        forceLtr: true,
                                        enabled: !isLoading,
                                        hintText: '••••••••',
                                        helperText: '8 أحرف على الأقل تتضمن أرقاماً وحروفاً',
                                        prefixIcon: Icons.lock_outline,
                                        textInputAction: TextInputAction.next,
                                        autofillHints: const <String>[
                                          AutofillHints.newPassword,
                                        ],
                                        validator: Validators.newPassword,
                                        onChanged: (_) =>
                                            widget.controller.clearError(),
                                        onFieldSubmitted: (_) =>
                                            _confirmFocusNode.requestFocus(),
                                      ),
                                      const SizedBox(height: 16),
                                      AppTextField(
                                        key: const Key(
                                          'reset_confirm_password_field',
                                        ),
                                        label: 'تأكيد كلمة المرور الجديدة',
                                        controller: _confirmPasswordController,
                                        focusNode: _confirmFocusNode,
                                        isRequired: true,
                                        isPassword: true,
                                        forceLtr: true,
                                        enabled: !isLoading,
                                        hintText: '••••••••',
                                        prefixIcon: Icons.lock_outline,
                                        textInputAction: TextInputAction.done,
                                        validator: (String? value) =>
                                            Validators.confirmPassword(
                                              value,
                                              _passwordController.text,
                                            ),
                                        onChanged: (_) =>
                                            widget.controller.clearError(),
                                        onFieldSubmitted: (_) => _submit(),
                                      ),
                                      const SizedBox(height: 22),
                                      PrimaryButton(
                                        key: const Key('reset_submit_btn'),
                                        label: 'حفظ كلمة المرور الجديدة',
                                        loadingLabel: 'جاري الحفظ...',
                                        isLoading: isLoading,
                                        onPressed: _submit,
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
