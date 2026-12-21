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
import 'package:flutter_application_1/features/auth/models/auth_error.dart';
import 'package:flutter_application_1/features/auth/widgets/auth_failure_banner.dart';
import 'package:flutter_application_1/features/auth/widgets/auth_header.dart';
import 'package:flutter_application_1/features/auth/widgets/otp_code_input.dart';
import 'package:flutter_application_1/features/auth/widgets/password_strength_indicator.dart';

/// Backend-verified 2-stage Password Reset screen:
///
/// - **Stage 1 (`!state.hasVerifiedResetCode`):** Shows ONLY the 6-digit
///   waving-box `Pinput` + 60s resend cooldown. Entering or pasting the 6th
///   digit automatically verifies the code against
///   `POST /api/auth/verify-reset-code`. Invalid, expired, or locked-out codes
///   remain on Stage 1 with an error banner and cleared boxes.
/// - **Stage 2 (`state.hasVerifiedResetCode`):** Unlocks ONLY after Backend
///   confirms the code (`200 OK`), displaying the live [PasswordStrengthIndicator]
///   and New Password / Confirm Password fields targeting
///   `POST /api/auth/reset-password`.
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
  final _passwordFormKey = GlobalKey<FormState>();
  final _otpInputKey = GlobalKey<OtpCodeInputState>();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _passwordFocusNode = FocusNode();
  final _confirmFocusNode = FocusNode();

  String _code = '';
  String? _localCodeError;

  String _formatCountdown(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$secs';
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _passwordFocusNode.dispose();
    _confirmFocusNode.dispose();
    super.dispose();
  }

  Future<void> _verifyCode(String value) async {
    if (widget.controller.state.isLoading) return;
    _code = value;
    widget.controller.clearError();

    final codeError = Validators.otpCode(value);
    if (codeError != null) {
      setState(() {
        _localCodeError = codeError;
      });
      return;
    }

    setState(() {
      _localCodeError = null;
    });

    final verified = await widget.controller.verifyResetCode(value);
    if (!mounted) return;

    if (!verified) {
      setState(() {
        _code = '';
      });
      _otpInputKey.currentState?.clear();
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _passwordFocusNode.requestFocus();
      }
    });
  }

  Future<void> _submitPassword() async {
    if (widget.controller.state.isLoading) return;
    widget.controller.clearError();
    if (!_passwordFormKey.currentState!.validate()) return;

    final succeeded = await widget.controller.resetPassword(
      newPassword: _passwordController.text,
      confirmPassword: _confirmPasswordController.text,
    );
    if (!mounted) return;

    if (!succeeded) {
      final kind = widget.controller.state.failure?.kind;
      if (kind == AuthErrorKind.otpInvalid ||
          kind == AuthErrorKind.otpExpired ||
          kind == AuthErrorKind.rateLimited) {
        setState(() {
          _code = '';
          _localCodeError = null;
        });
      }
      return;
    }

    context.go(AppRoutes.resetPasswordSuccess);
  }

  Future<void> _resendCode() async {
    setState(() {
      _localCodeError = null;
      _code = '';
    });
    _otpInputKey.currentState?.clear();
    await widget.controller.resendPasswordResetCode();
  }

  void _returnToCodeStage() {
    setState(() {
      _code = '';
      _localCodeError = null;
    });
    widget.controller.clearVerifiedResetCode();
  }

  void _handleBack() {
    if (widget.controller.state.hasVerifiedResetCode) {
      _returnToCodeStage();
      return;
    }
    widget.controller.cancelPasswordReset();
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
        final targetEmail = state.passwordResetEmail;
        final secondsRemaining = state.otpResendSecondsRemaining;
        final canResend = secondsRemaining == 0 && !isLoading;
        final isPasswordStage = state.hasVerifiedResetCode;
        final verifiedCode = state.verifiedResetCode ?? '';

        return PopScope(
          canPop: !isPasswordStage,
          onPopInvokedWithResult: (bool didPop, Object? _) {
            if (didPop) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                widget.controller.cancelPasswordReset();
              });
            } else if (isPasswordStage && !isLoading) {
              _returnToCodeStage();
            }
          },
          child: Scaffold(
            backgroundColor: colors.background,
            body: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AuthHeader(
                    icon: isPasswordStage
                        ? Icons.lock_reset_outlined
                        : Icons.mark_email_read_outlined,
                    stepLabel: isPasswordStage
                        ? 'الخطوة 2 من 2'
                        : 'الخطوة 1 من 2',
                    title: isPasswordStage
                        ? 'تعيين كلمة مرور جديدة'
                        : 'تأكيد رمز الاستعادة',
                    onBack: isLoading ? null : _handleBack,
                    onToggleTheme: widget.onToggleTheme,
                    subtitleWidget: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isPasswordStage
                              ? 'تم التحقق من الرمز بنجاح. اختر كلمة مرور جديدة لحسابك:'
                              : 'أدخل رمز التحقق المكون من 6 أرقام المرسل إلى بريدك الإلكتروني:',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: colors.onPrimary.withValues(alpha: 0.9),
                          ),
                        ),
                        if (targetEmail != null && targetEmail.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                targetEmail,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.caption.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: colors.onPrimary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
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
                                  child: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 260),
                                    switchInCurve: Curves.easeOutCubic,
                                    switchOutCurve: Curves.easeInCubic,
                                    transitionBuilder:
                                        (
                                          Widget child,
                                          Animation<double> animation,
                                        ) {
                                          return FadeTransition(
                                            opacity: animation,
                                            child: SlideTransition(
                                              position: Tween<Offset>(
                                                begin: const Offset(0, 0.04),
                                                end: Offset.zero,
                                              ).animate(animation),
                                              child: child,
                                            ),
                                          );
                                        },
                                    child: isPasswordStage
                                        ? _buildPasswordStage(
                                            context: context,
                                            isLoading: isLoading,
                                            failure: failure,
                                            verifiedCode: verifiedCode,
                                          )
                                        : _buildOtpStage(
                                            context: context,
                                            isLoading: isLoading,
                                            failure: failure,
                                            secondsRemaining: secondsRemaining,
                                            canResend: canResend,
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
          ),
        );
      },
    );
  }

  Widget _buildOtpStage({
    required BuildContext context,
    required bool isLoading,
    required AuthFailure? failure,
    required int secondsRemaining,
    required bool canResend,
  }) {
    final colors = context.herafyColors;

    return Column(
      key: const Key('reset_stage_otp'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (failure != null) ...[
          AuthFailureBanner(
            failure: failure,
            onResendOtp: canResend ? _resendCode : null,
            onRetry: () => _verifyCode(_code),
          ),
          const SizedBox(height: 16),
        ],
        Text.rich(
          TextSpan(
            text: 'رمز التحقق (6 أرقام)',
            style: AppTextStyles.label.copyWith(
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
            children: [
              TextSpan(
                text: ' *',
                style: TextStyle(color: colors.error),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        OtpCodeInput(
          key: _otpInputKey,
          enabled: !isLoading,
          hasError: _localCodeError != null || failure != null,
          errorText: _localCodeError,
          onChanged: (String value) {
            if (value.isNotEmpty) {
              widget.controller.clearError();
            }
            setState(() {
              _code = value;
              if (_localCodeError != null) {
                _localCodeError = null;
              }
            });
          },
          onCompleted: _verifyCode,
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            if (secondsRemaining > 0)
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 4,
                children: [
                  Text(
                    'إعادة الإرسال خلال',
                    style: AppTextStyles.caption.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      _formatCountdown(secondsRemaining),
                      key: const Key('reset_countdown_text'),
                      style: AppTextStyles.tabularNumber.copyWith(
                        fontSize: 12.5,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ],
              )
            else
              Text(
                'لم يصلك الرمز؟',
                style: AppTextStyles.caption.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            TextButton(
              key: const Key('reset_resend_btn'),
              onPressed: canResend ? _resendCode : null,
              style: TextButton.styleFrom(
                foregroundColor: colors.primaryAccent,
                disabledForegroundColor: colors.textMuted,
              ),
              child: const Text('إعادة إرسال الرمز'),
            ),
          ],
        ),
        const SizedBox(height: 20),
        PrimaryButton(
          key: const Key('reset_verify_code_btn'),
          label: 'التحقق من الرمز',
          loadingLabel: 'جاري التحقق...',
          isLoading: isLoading,
          onPressed: () => _verifyCode(_code),
        ),
      ],
    );
  }

  Widget _buildPasswordStage({
    required BuildContext context,
    required bool isLoading,
    required AuthFailure? failure,
    required String verifiedCode,
  }) {
    final colors = context.herafyColors;

    return KeyedSubtree(
      key: const Key('reset_stage_password'),
      child: Form(
        key: _passwordFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: colors.success.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: colors.success.withValues(alpha: 0.35),
                ),
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 6,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      Icon(
                        Icons.verified_outlined,
                        size: 18,
                        color: colors.success,
                      ),
                      Text(
                        'تم التحقق من الرمز',
                        style: AppTextStyles.caption.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colors.success,
                        ),
                      ),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          verifiedCode,
                          key: const Key('reset_verified_code_chip'),
                          style: AppTextStyles.tabularNumber.copyWith(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  TextButton(
                    key: const Key('reset_change_code_btn'),
                    onPressed: isLoading ? null : _returnToCodeStage,
                    style: TextButton.styleFrom(
                      foregroundColor: colors.primaryAccent,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: const Size(44, 34),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text('تعديل الرمز'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (failure != null) ...[
              AuthFailureBanner(failure: failure, onRetry: _submitPassword),
              const SizedBox(height: 16),
            ],
            AppTextField(
              key: const Key('reset_password_field'),
              label: 'كلمة المرور الجديدة',
              controller: _passwordController,
              focusNode: _passwordFocusNode,
              isRequired: true,
              isPassword: true,
              forceLtr: true,
              enabled: !isLoading,
              hintText: '••••••••',
              prefixIcon: Icons.lock_outline,
              textInputAction: TextInputAction.next,
              autofillHints: const <String>[AutofillHints.newPassword],
              errorText: failure?.firstFieldError(const <String>[
                'newPassword',
                'NewPassword',
              ]),
              validator: Validators.newPassword,
              onChanged: (_) => widget.controller.clearError(),
              onFieldSubmitted: (_) => _confirmFocusNode.requestFocus(),
            ),
            const SizedBox(height: 10),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _passwordController,
              builder: (context, value, _) {
                return PasswordStrengthIndicator(password: value.text);
              },
            ),
            const SizedBox(height: 16),
            AppTextField(
              key: const Key('reset_confirm_password_field'),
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
              errorText: failure?.firstFieldError(const <String>[
                'confirmPassword',
                'ConfirmPassword',
              ]),
              validator: (String? value) =>
                  Validators.confirmPassword(value, _passwordController.text),
              onChanged: (_) => widget.controller.clearError(),
              onFieldSubmitted: (_) => _submitPassword(),
            ),
            const SizedBox(height: 22),
            PrimaryButton(
              key: const Key('reset_submit_btn'),
              label: 'حفظ كلمة المرور الجديدة',
              loadingLabel: 'جاري الحفظ...',
              isLoading: isLoading,
              onPressed: _submitPassword,
            ),
          ],
        ),
      ),
    );
  }
}
