import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/constants/app_constants.dart';
import 'package:flutter_application_1/core/routing/app_routes.dart';
import 'package:flutter_application_1/core/theme/app_text_styles.dart';
import 'package:flutter_application_1/core/utils/extensions.dart';
import 'package:flutter_application_1/core/utils/validators.dart';
import 'package:flutter_application_1/core/widgets/app_text_field.dart';
import 'package:flutter_application_1/core/widgets/curtain_transition.dart';
import 'package:flutter_application_1/core/widgets/primary_button.dart';
import 'package:flutter_application_1/features/auth/controllers/auth_controller.dart';
import 'package:flutter_application_1/features/auth/models/user_role.dart';
import 'package:flutter_application_1/features/auth/widgets/auth_failure_banner.dart';
import 'package:flutter_application_1/features/auth/widgets/auth_header.dart';
import 'package:flutter_application_1/features/auth/widgets/password_strength_indicator.dart';
import 'package:flutter_application_1/features/auth/widgets/role_selector.dart';

/// Account Registration screen aligned with `POST /api/auth/register`
/// (`fullName`, `email`, `phoneNumber`, `password`, `role: Customer|Craftsman`).
class RegisterScreen extends StatefulWidget {
  /// Creates a [RegisterScreen].
  const RegisterScreen({
    super.key,
    required this.controller,
    this.onToggleTheme,
  });

  final AuthController controller;
  final VoidCallback? onToggleTheme;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _emailFocusNode = FocusNode();
  final _phoneFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  final _confirmPasswordFocusNode = FocusNode();

  UserRole _selectedRole = UserRole.client;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _emailFocusNode.dispose();
    _phoneFocusNode.dispose();
    _passwordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    widget.controller.clearError();
    if (!_formKey.currentState!.validate()) return;

    final succeeded = await widget.controller.register(
      fullName: _fullNameController.text,
      email: _emailController.text,
      phoneNumber: _phoneController.text,
      password: _passwordController.text,
      role: _selectedRole,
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
                  showLogo: true,
                  stepLabel: 'خطوة 1 من 2',
                  title: 'إنشاء حساب جديد',
                  subtitle: 'اختر نوع الحساب وأكمل بياناتك. سيتم إرسال رمز تحقق إلى بريدك الإلكتروني.',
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
                                          RoleSelector(
                                            selectedRole: _selectedRole,
                                            enabled: !isLoading,
                                            onChanged: (UserRole role) {
                                              widget.controller.clearError();
                                              setState(() {
                                                _selectedRole = role;
                                              });
                                            },
                                          ),
                                          const SizedBox(height: 18),
                                          AppTextField(
                                            key: const Key(
                                              'register_fullname_field',
                                            ),
                                            label: 'الاسم الكامل',
                                            controller: _fullNameController,
                                            isRequired: true,
                                            enabled: !isLoading,
                                            hintText: 'أحمد حسن',
                                            prefixIcon: Icons.person_outline,
                                            keyboardType: TextInputType.name,
                                            textInputAction:
                                                TextInputAction.next,
                                            maxLength: 150,
                                            autofillHints: const <String>[
                                              AutofillHints.name,
                                            ],
                                            errorText: failure?.firstFieldError(
                                              const <String>[
                                                'fullName',
                                                'FullName',
                                              ],
                                            ),
                                            validator: Validators.fullName,
                                            onChanged: (_) =>
                                                widget.controller.clearError(),
                                            onFieldSubmitted: (_) =>
                                                _emailFocusNode.requestFocus(),
                                          ),
                                          const SizedBox(height: 16),
                                          AppTextField(
                                            key: const Key(
                                              'register_email_field',
                                            ),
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
                                                _phoneFocusNode.requestFocus(),
                                          ),
                                          const SizedBox(height: 16),
                                          AppTextField(
                                            key: const Key(
                                              'register_phone_field',
                                            ),
                                            label: 'رقم الهاتف المصري',
                                            controller: _phoneController,
                                            focusNode: _phoneFocusNode,
                                            isRequired: true,
                                            forceLtr: true,
                                            enabled: !isLoading,
                                            hintText: '01012345678',
                                            prefixIcon:
                                                Icons.smartphone_outlined,
                                            keyboardType: TextInputType.phone,
                                            textInputAction:
                                                TextInputAction.next,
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
                                                'PhoneNumber',
                                              ],
                                            ),
                                            validator: Validators.egyptianPhone,
                                            onChanged: (_) =>
                                                widget.controller.clearError(),
                                            onFieldSubmitted: (_) =>
                                                _passwordFocusNode
                                                    .requestFocus(),
                                          ),
                                          const SizedBox(height: 16),
                                          AppTextField(
                                            key: const Key(
                                              'register_password_field',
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
                                                TextInputAction.next,
                                            autofillHints: const <String>[
                                              AutofillHints.newPassword,
                                            ],
                                            errorText: failure?.firstFieldError(
                                              const <String>[
                                                'password',
                                                'Password',
                                              ],
                                            ),
                                            validator: Validators.newPassword,
                                            onChanged: (_) =>
                                                widget.controller.clearError(),
                                            onFieldSubmitted: (_) =>
                                                _confirmPasswordFocusNode
                                                    .requestFocus(),
                                          ),
                                          const SizedBox(height: 10),
                                          ValueListenableBuilder<
                                            TextEditingValue
                                          >(
                                            valueListenable:
                                                _passwordController,
                                            builder: (context, value, _) {
                                              return PasswordStrengthIndicator(
                                                password: value.text,
                                              );
                                            },
                                          ),
                                          const SizedBox(height: 16),
                                          AppTextField(
                                            key: const Key(
                                              'register_confirm_password_field',
                                            ),
                                            label: 'تأكيد كلمة المرور',
                                            controller:
                                                _confirmPasswordController,
                                            focusNode:
                                                _confirmPasswordFocusNode,
                                            isRequired: true,
                                            isPassword: true,
                                            forceLtr: true,
                                            enabled: !isLoading,
                                            hintText: '••••••••',
                                            prefixIcon: Icons.lock_outline,
                                            textInputAction:
                                                TextInputAction.done,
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
                                            key: const Key(
                                              'register_submit_btn',
                                            ),
                                            label: 'متابعة وتأكيد البريد الإلكتروني',
                                            loadingLabel:
                                                'جاري إنشاء الحساب...',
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
                              Wrap(
                                alignment: WrapAlignment.center,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 4,
                                children: [
                                  Text(
                                    'لديك حساب بالفعل؟',
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                  TextButton(
                                    key: const Key('register_login_btn'),
                                    onPressed: isLoading ? null : _backToLogin,
                                    child: const Text('تسجيل الدخول'),
                                  ),
                                ],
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
