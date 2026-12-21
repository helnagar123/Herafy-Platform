import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/core/widgets/app_alert_banner.dart';
import 'package:flutter_application_1/features/auth/models/auth_error.dart';

/// Maps an [AuthFailure] into the matching Herafy [AppAlertBanner] with
/// prototype-approved recovery actions.
class AuthFailureBanner extends StatelessWidget {
  /// Creates an [AuthFailureBanner].
  const AuthFailureBanner({
    super.key,
    required this.failure,
    this.onRetry,
    this.onVerifyPhone,
    this.onResendOtp,
    this.onDismissSessionExpired,
  });

  /// Active authentication failure to display.
  final AuthFailure failure;

  /// Callback for retry actions (`invalidCredentials` / `networkError`).
  final VoidCallback? onRetry;

  /// Callback for `phoneNotVerified` recovery action (`إرسال رمز التحقق`).
  final VoidCallback? onVerifyPhone;

  /// Callback for `otpExpired` recovery action (`إعادة إرسال الرمز`).
  final VoidCallback? onResendOtp;

  /// Callback for `sessionExpired` notice action (`تسجيل الدخول`).
  final VoidCallback? onDismissSessionExpired;

  @override
  Widget build(BuildContext context) {
    final tone = failure.isWarningTone
        ? AppAlertTone.warning
        : AppAlertTone.error;

    IconData? icon;
    String? actionLabel;
    IconData? actionIcon;
    VoidCallback? onAction;
    var actionIsPrimary = false;

    switch (failure.kind) {
      case AuthErrorKind.invalidCredentials:
        actionLabel = onRetry != null ? 'إعادة المحاولة' : null;
        onAction = onRetry;
      case AuthErrorKind.phoneNotVerified:
        actionLabel = onVerifyPhone != null ? 'إرسال رمز التحقق' : null;
        onAction = onVerifyPhone;
        actionIsPrimary = true;
      case AuthErrorKind.otpExpired:
        actionLabel = onResendOtp != null ? 'إعادة إرسال الرمز' : null;
        onAction = onResendOtp;
        actionIsPrimary = true;
      case AuthErrorKind.networkError:
        icon = Icons.wifi_off_outlined;
        actionLabel = onRetry != null ? 'إعادة المحاولة' : null;
        actionIcon = Icons.refresh;
        onAction = onRetry;
      case AuthErrorKind.sessionExpired:
        actionLabel = onDismissSessionExpired != null ? 'تسجيل الدخول' : null;
        onAction = onDismissSessionExpired;
        actionIsPrimary = true;
      case AuthErrorKind.otpInvalid:
      case AuthErrorKind.rateLimited:
      case AuthErrorKind.accountBanned:
      case AuthErrorKind.backendContractPending:
      case AuthErrorKind.generic:
        break;
    }

    return AppAlertBanner(
      title: failure.title,
      message: failure.message,
      tone: tone,
      icon: icon,
      actionLabel: actionLabel,
      actionIcon: actionIcon,
      onAction: onAction,
      actionIsPrimary: actionIsPrimary,
    );
  }
}
