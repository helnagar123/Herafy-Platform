import 'package:flutter_application_1/features/auth/models/auth_error.dart';
import 'package:flutter_application_1/features/auth/models/auth_requests.dart';
import 'package:flutter_application_1/features/auth/models/auth_session.dart';
import 'package:flutter_application_1/features/auth/models/user_role.dart';

/// Top-level authentication lifecycle status.
enum AuthStatus {
  /// App has not started restoring local session yet.
  initial,

  /// App is reading secure storage to restore an existing session.
  restoring,

  /// No active authenticated session.
  unauthenticated,

  /// User is authenticated with a valid [AuthSession].
  authenticated,
}

/// Immutable state container exposed by `AuthController`.
class AuthState {
  /// Creates an [AuthState].
  const AuthState({
    this.status = AuthStatus.initial,
    this.session,
    this.isLoading = false,
    this.pendingVerification,
    this.otpResendSecondsRemaining = 0,
    this.passwordResetPhone,
    this.passwordResetToken,
    this.passwordResetCompleted = false,
    this.failure,
  });

  /// High-level session status.
  final AuthStatus status;

  /// Active authenticated session, or `null` when unauthenticated.
  final AuthSession? session;

  /// True while an auth request (login, register, OTP, reset) is in flight.
  final bool isLoading;

  /// Active OTP challenge when waiting for SMS verification.
  final PendingOtpVerification? pendingVerification;

  /// Remaining seconds before OTP resend is re-enabled (`0` means enabled).
  final int otpResendSecondsRemaining;

  /// Phone number authorized to set a new password after OTP verification.
  final String? passwordResetPhone;

  /// Backend-issued reset token after password-reset OTP verification.
  final String? passwordResetToken;

  /// True immediately after a password reset completes until user returns to Login.
  final bool passwordResetCompleted;

  /// Latest user-facing authentication failure, if any.
  final AuthFailure? failure;

  /// Convenience getter for the authenticated user's top-level role.
  UserRole? get currentRole => session?.user.role;

  /// Whether a session is active.
  bool get isAuthenticated =>
      status == AuthStatus.authenticated && session != null;

  /// Whether an OTP verification challenge is currently active.
  bool get hasPendingOtp => pendingVerification != null;

  /// Whether the user has passed password-reset OTP and can set a new password.
  bool get canResetPassword =>
      passwordResetPhone != null &&
      passwordResetPhone!.isNotEmpty &&
      passwordResetToken != null &&
      passwordResetToken!.isNotEmpty;

  /// Returns a copy with selectively updated fields.
  AuthState copyWith({
    AuthStatus? status,
    AuthSession? session,
    bool clearSession = false,
    bool? isLoading,
    PendingOtpVerification? pendingVerification,
    bool clearPendingVerification = false,
    int? otpResendSecondsRemaining,
    String? passwordResetPhone,
    String? passwordResetToken,
    bool clearPasswordReset = false,
    bool? passwordResetCompleted,
    AuthFailure? failure,
    bool clearFailure = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      session: clearSession ? null : (session ?? this.session),
      isLoading: isLoading ?? this.isLoading,
      pendingVerification: clearPendingVerification
          ? null
          : (pendingVerification ?? this.pendingVerification),
      otpResendSecondsRemaining:
          otpResendSecondsRemaining ?? this.otpResendSecondsRemaining,
      passwordResetPhone: clearPasswordReset
          ? null
          : (passwordResetPhone ?? this.passwordResetPhone),
      passwordResetToken: clearPasswordReset
          ? null
          : (passwordResetToken ?? this.passwordResetToken),
      passwordResetCompleted:
          passwordResetCompleted ?? this.passwordResetCompleted,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AuthState &&
        other.status == status &&
        other.session == session &&
        other.isLoading == isLoading &&
        other.pendingVerification == pendingVerification &&
        other.otpResendSecondsRemaining == otpResendSecondsRemaining &&
        other.passwordResetPhone == passwordResetPhone &&
        other.passwordResetToken == passwordResetToken &&
        other.passwordResetCompleted == passwordResetCompleted &&
        other.failure == failure;
  }

  @override
  int get hashCode => Object.hash(
    status,
    session,
    isLoading,
    pendingVerification,
    otpResendSecondsRemaining,
    passwordResetPhone,
    passwordResetToken,
    passwordResetCompleted,
    failure,
  );
}
