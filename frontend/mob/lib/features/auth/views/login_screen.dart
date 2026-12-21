import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/constants/app_constants.dart';
import 'package:flutter_application_1/core/routing/app_routes.dart';
import 'package:flutter_application_1/core/theme/app_text_styles.dart';
import 'package:flutter_application_1/core/utils/extensions.dart';
import 'package:flutter_application_1/core/utils/validators.dart';
import 'package:flutter_application_1/core/widgets/app_alert_banner.dart';
import 'package:flutter_application_1/core/widgets/app_text_field.dart';
import 'package:flutter_application_1/core/widgets/curtain_transition.dart';
import 'package:flutter_application_1/core/widgets/primary_button.dart';
import 'package:flutter_application_1/features/auth/controllers/auth_controller.dart';
import 'package:flutter_application_1/features/auth/widgets/auth_failure_banner.dart';
import 'package:flutter_application_1/features/auth/widgets/auth_header.dart';

/// Authentication Login screen aligned with `POST /api/auth/login` (email +
/// password), Creative Arch Header, Curtain Reveal, and Light / Warm Dark Mode.
class LoginScreen extends StatefulWidget {
  /// Creates a [LoginScreen].
  const LoginScreen({super.key, required this.controller, this.onToggleTheme});

  final AuthController controller;
  final VoidCallback? onToggleTheme;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  String? _lastAppliedPrefill;

  @override
  void initState() {
    super.initState();
    _applyPrefilledEmail();
    widget.controller.addListener(_applyPrefilledEmail);
  }

  void _applyPrefilledEmail() {
    final prefilled = widget.controller.state.prefilledEmail;
    if (prefilled != null &&
        prefilled.isNotEmpty &&
        prefilled != _lastAppliedPrefill &&
        _emailController.text.trim().isEmpty) {
      _emailController.text = prefilled;
      _lastAppliedPrefill = prefilled;
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_applyPrefilledEmail);
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    widget.controller.clearError();
    if (!_formKey.currentState!.validate()) return;

    await widget.controller.login(
      email: _emailController.text,
      password: _passwordController.text,
    );
  }

  Future<void> _handleVerifyEmail(String email) async {
    final initiated = await widget.controller.initiateEmailVerification(email);
    if (!mounted || !initiated) return;
    context.push(AppRoutes.otpVerification);
  }

  void _goToForgotPassword() {
    widget.controller.clearError();
    widget.controller.clearInfoMessage();
    context.push(AppRoutes.forgotPassword);
  }

  void _goToRegister() {
    widget.controller.clearError();
    widget.controller.clearInfoMessage();
    context.push(AppRoutes.register);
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
        final infoMessage = state.infoMessage;

        return Scaffold(
          backgroundColor: colors.background,
          body: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AuthHeader(
                  showLogo: true,
                  stepLabel: 'دخول آمن',
                  title: 'تسجيل الدخول إلى حرفي',
                  subtitle: 'سجّل الدخول باستخدام بريدك الإلكتروني المسجل وكلمة المرور للوصول إلى حسابك.',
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
                                delay: const Duration(milliseconds: 100),
                                child: Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(20),
                                    child: Form(
                                      key: _formKey,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          if (infoMessage != null &&
                                              failure == null) ...[
                                            AppAlertBanner(
                                              key: const Key(
                                                'login_info_banner',
                                              ),
                                              title:
                                                  'تم تأكيد البريد الإلكتروني',
                                              message: infoMessage,
                                              tone: AppAlertTone.success,
                                            ),
                                            const SizedBox(height: 16),
                                          ],
                                          if (failure != null) ...[
                                            AuthFailureBanner(
                                              failure: failure,
                                              onRetry: () {
                                                widget.controller.clearError();
                                                _emailFocusNode.requestFocus();
                                              },
                                              onVerifyEmail:
                                                  failure.emailForAction != null
                                                  ? () => _handleVerifyEmail(
                                                      failure.emailForAction!,
                                                    )
                                                  : null,
                                              onDismissSessionExpired:
                                                  widget.controller.clearError,
                                            ),
                                            const SizedBox(height: 16),
                                          ],
                                          AppTextField(
                                            key: const Key('login_email_field'),
                                            label: 'البريد الإلكتروني',
                                            controller: _emailController,
                                            focusNode: _emailFocusNode,
                                            isRequired: true,
                                            forceLtr: true,
                                            enabled: !isLoading,
                                            hintText: 'name@example.com',
                                            prefixIcon: Icons.email_outlined,
                                            keyboardType:
                                                TextInputType.emailAddress,
                                            textInputAction:
                                                TextInputAction.next,
                                            autofillHints: const <String>[
                                              AutofillHints.email,
                                            ],
                                            errorText: failure?.firstFieldError(
                                              const <String>['email', 'Email'],
                                            ),
                                            validator: Validators.email,
                                            onChanged: (_) =>
                                                widget.controller.clearError(),
                                            onFieldSubmitted: (_) =>
                                                _passwordFocusNode
                                                    .requestFocus(),
                                          ),
                                          const SizedBox(height: 16),
                                          AppTextField(
                                            key: const Key(
                                              'login_password_field',
                                            ),
                                            label: 'كلمة المرور',
                                            controller: _passwordController,
                                            focusNode: _passwordFocusNode,
                                            isRequired: true,
                                            isPassword: true,
                                            forceLtr: true,
                                            enabled: !isLoading,
                                            hintText: '••••••••',
                                            prefixIcon: Icons.lock_outline,
                                            textInputAction:
                                                TextInputAction.done,
                                            autofillHints: const <String>[
                                              AutofillHints.password,
                                            ],
                                            errorText: failure?.firstFieldError(
                                              const <String>[
                                                'password',
                                                'Password',
                                              ],
                                            ),
                                            validator: Validators.loginPassword,
                                            onChanged: (_) =>
                                                widget.controller.clearError(),
                                            onFieldSubmitted: (_) => _submit(),
                                          ),
                                          const SizedBox(height: 6),
                                          Align(
                                            alignment:
                                                AlignmentDirectional.centerEnd,
                                            child: TextButton(
                                              key: const Key(
                                                'login_forgot_password_btn',
                                              ),
                                              onPressed: isLoading
                                                  ? null
                                                  : _goToForgotPassword,
                                              child: const Text(
                                                'نسيت كلمة المرور؟',
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 10),
                                          PrimaryButton(
                                            key: const Key('login_submit_btn'),
                                            label: 'تسجيل الدخول',
                                            loadingLabel:
                                                'جاري تسجيل الدخول...',
                                            isLoading: isLoading,
                                            onPressed: _submit,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              CurtainReveal(
                                delay: const Duration(milliseconds: 170),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colors.primaryTint,
                                    borderRadius: BorderRadius.circular(
                                      AppConstants.cardRadius,
                                    ),
                                    border: Border.all(
                                      color: colors.border,
                                      width: 1,
                                    ),
                                  ),
                                  child: Wrap(
                                    alignment: WrapAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    spacing: 6,
                                    children: [
                                      Text(
                                        'ليس لديك حساب بعد؟',
                                        style: AppTextStyles.bodyMedium
                                            .copyWith(
                                              color: colors.textSecondary,
                                            ),
                                      ),
                                      TextButton(
                                        key: const Key('login_register_btn'),
                                        onPressed: isLoading
                                            ? null
                                            : _goToRegister,
                                        child: const Text('إنشاء حساب جديد'),
                                      ),
                                    ],
                                  ),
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
