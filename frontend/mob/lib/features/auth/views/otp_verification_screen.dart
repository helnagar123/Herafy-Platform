import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/constants/app_constants.dart';
import 'package:flutter_application_1/core/routing/app_routes.dart';
import 'package:flutter_application_1/core/theme/app_text_styles.dart';
import 'package:flutter_application_1/core/utils/extensions.dart';
import 'package:flutter_application_1/core/utils/validators.dart';
import 'package:flutter_application_1/core/widgets/curtain_transition.dart';
import 'package:flutter_application_1/core/widgets/primary_button.dart';
import 'package:flutter_application_1/features/auth/controllers/auth_controller.dart';
import 'package:flutter_application_1/features/auth/models/auth_error.dart';
import 'package:flutter_application_1/features/auth/widgets/auth_failure_banner.dart';
import 'package:flutter_application_1/features/auth/widgets/auth_header.dart';
import 'package:flutter_application_1/features/auth/widgets/otp_code_input.dart';

/// Email OTP Confirmation screen aligned with `POST /api/auth/confirm-email`
/// and `POST /api/auth/resend-confirmation`, featuring waving-box `Pinput`,
/// Creative Arch Header, and Light / Warm Dark Mode support.
class OtpVerificationScreen extends StatefulWidget {
  /// Creates an [OtpVerificationScreen].
  const OtpVerificationScreen({
    super.key,
    required this.controller,
    this.onToggleTheme,
  });

  final AuthController controller;
  final VoidCallback? onToggleTheme;

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final _otpInputKey = GlobalKey<OtpCodeInputState>();
  String _code = '';
  String? _localValidationError;

  String _formatCountdown(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$secs';
  }

  Future<void> _submit([String? codeOverride]) async {
    final codeToVerify = codeOverride ?? _code;
    if (widget.controller.state.isLoading) return;
    widget.controller.clearError();
    final validationError = Validators.otpCode(codeToVerify);
    if (validationError != null) {
      setState(() {
        _localValidationError = validationError;
      });
      return;
    }

    setState(() {
      _code = codeToVerify;
      _localValidationError = null;
    });

    final succeeded = await widget.controller.verifyEmailOtp(codeToVerify);
    if (!mounted) return;
    if (!succeeded) {
      final kind = widget.controller.state.failure?.kind;
      if (kind == AuthErrorKind.otpInvalid ||
          kind == AuthErrorKind.otpExpired) {
        setState(() {
          _code = '';
        });
        _otpInputKey.currentState?.clear();
      }
      return;
    }
    context.go(AppRoutes.login);
  }

  void _handleCompleted(String value) {
    _code = value;
    _submit(value);
  }

  Future<void> _resend() async {
    setState(() {
      _localValidationError = null;
      _code = '';
    });
    _otpInputKey.currentState?.clear();
    await widget.controller.resendConfirmationOtp();
  }

  void _handleBack() {
    widget.controller.cancelPendingOtp();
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
        final pending = state.pendingVerification;
        final isLoading = state.isLoading;
        final failure = state.failure;
        final secondsRemaining = state.otpResendSecondsRemaining;
        final canResend = secondsRemaining == 0 && !isLoading;

        return PopScope(
          onPopInvokedWithResult: (bool didPop, Object? _) {
            if (didPop) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                widget.controller.cancelPendingOtp();
              });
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
                    icon: Icons.mark_email_read_outlined,
                    stepLabel: 'خطوة 2 من 2',
                    title: 'تأكيد البريد الإلكتروني',
                    onBack: isLoading ? null : _handleBack,
                    onToggleTheme: widget.onToggleTheme,
                    subtitleWidget: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'أرسلنا رمز تحقق مكون من ${AppConstants.otpLength} أرقام إلى بريدك الإلكتروني:',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: colors.onPrimary.withValues(alpha: 0.9),
                          ),
                        ),
                        if (pending != null) ...[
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
                                pending.email,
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
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      if (failure != null) ...[
                                        AuthFailureBanner(
                                          failure: failure,
                                          onResendOtp: canResend
                                              ? _resend
                                              : null,
                                          onRetry: _submit,
                                        ),
                                        const SizedBox(height: 16),
                                      ],
                                      OtpCodeInput(
                                        key: _otpInputKey,
                                        enabled: !isLoading,
                                        hasError:
                                            failure != null ||
                                            _localValidationError != null,
                                        errorText: _localValidationError,
                                        onChanged: (String value) {
                                          if (value.isNotEmpty) {
                                            widget.controller.clearError();
                                          }
                                          setState(() {
                                            _code = value;
                                            if (_localValidationError != null) {
                                              _localValidationError = null;
                                            }
                                          });
                                        },
                                        onCompleted: _handleCompleted,
                                      ),
                                      const SizedBox(height: 16),
                                      Wrap(
                                        alignment: WrapAlignment.spaceBetween,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        spacing: 8,
                                        runSpacing: 4,
                                        children: [
                                          if (secondsRemaining > 0)
                                            Wrap(
                                              crossAxisAlignment:
                                                  WrapCrossAlignment.center,
                                              spacing: 4,
                                              runSpacing: 2,
                                              children: [
                                                Text(
                                                  'يمكنك إعادة الإرسال خلال',
                                                  style: AppTextStyles.caption
                                                      .copyWith(
                                                        color: colors
                                                            .textSecondary,
                                                      ),
                                                ),
                                                Directionality(
                                                  textDirection:
                                                      TextDirection.ltr,
                                                  child: Text(
                                                    _formatCountdown(
                                                      secondsRemaining,
                                                    ),
                                                    key: const Key(
                                                      'otp_countdown_text',
                                                    ),
                                                    style: AppTextStyles
                                                        .tabularNumber
                                                        .copyWith(
                                                          fontSize: 12.5,
                                                          color: colors
                                                              .textPrimary,
                                                        ),
                                                  ),
                                                ),
                                              ],
                                            )
                                          else
                                            Text(
                                              'يمكنك طلب رمز جديد الآن',
                                              key: const Key(
                                                'otp_expired_hint',
                                              ),
                                              style: AppTextStyles.caption
                                                  .copyWith(
                                                    color: colors.textSecondary,
                                                  ),
                                            ),
                                          TextButton(
                                            key: const Key('otp_resend_btn'),
                                            onPressed: canResend
                                                ? _resend
                                                : null,
                                            style: TextButton.styleFrom(
                                              foregroundColor:
                                                  colors.primaryAccent,
                                              disabledForegroundColor:
                                                  colors.textMuted,
                                            ),
                                            child: Text(
                                              'إعادة إرسال الرمز',
                                              style: TextStyle(
                                                decoration:
                                                    TextDecoration.underline,
                                                decorationColor: canResend
                                                    ? colors.primaryAccent
                                                    : colors.textMuted,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 18),
                                      PrimaryButton(
                                        key: const Key('otp_submit_btn'),
                                        label: 'تأكيد البريد الإلكتروني',
                                        loadingLabel: 'جاري التحقق...',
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
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
