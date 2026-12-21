import 'package:flutter_application_1/features/auth/models/auth_error.dart';
import 'package:flutter_application_1/features/auth/models/auth_requests.dart';
import 'package:flutter_application_1/features/auth/models/auth_session.dart';
import 'package:flutter_application_1/features/auth/models/user_role.dart';

/// Top-level authentication lifecycle status.
enum AuthStatus {
  /// App has not started restoring local session yet.
  initial,

  /// App is restoring and validating a persisted session via `GET /api/auth/me`.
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
    this.passwordResetEmail,
    this.verifiedResetCode,
    this.passwordResetCompleted = false,
    this.infoMessage,
    this.prefilledEmail,
    this.failure,
  });

  /// High-level session status.
  final AuthStatus status;

  /// Active authenticated session, or `null` when unauthenticated.
  final AuthSession? session;

  /// True while an auth request (login, register, confirm, reset) is in flight.
  final bool isLoading;

  /// Active email confirmation challenge when waiting for the 6-digit OTP.
  final PendingEmailVerification? pendingVerification;

  /// Remaining seconds before OTP resend is re-enabled (`0` means enabled).
  final int otpResendSecondsRemaining;

  /// Email address currently resetting its password via `ResetPasswordScreen`.
  final String? passwordResetEmail;

  /// 6-digit reset OTP verified against `POST /api/auth/verify-reset-code`.
  final String? verifiedResetCode;

  /// True immediately after a password reset completes until user returns to Login.
  final bool passwordResetCompleted;

  /// Positive confirmation banner displayed on Login (e.g. after email confirmation).
  final String? infoMessage;

  /// Optional email to pre-fill on Login after confirming email or resetting password.
  final String? prefilledEmail;

  /// Latest user-facing authentication failure, if any.
  final AuthFailure? failure;

  /// Convenience getter for the authenticated user's top-level role.
  UserRole? get currentRole => session?.user.role;

  /// Whether a session is active.
  bool get isAuthenticated =>
      status == AuthStatus.authenticated && session != null;

  /// Whether an email confirmation OTP challenge is currently active.
  bool get hasPendingOtp => pendingVerification != null;

  /// Whether the user has initiated password reset and can verify their OTP code.
  bool get canResetPassword =>
      passwordResetEmail != null && passwordResetEmail!.isNotEmpty;

  /// Whether the user's reset OTP has been verified by Backend and Stage 2 is unlocked.
  bool get hasVerifiedResetCode =>
      canResetPassword &&
      verifiedResetCode != null &&
      verifiedResetCode!.isNotEmpty;

  /// Returns a copy with selectively updated fields.
  AuthState copyWith({
    AuthStatus? status,
    AuthSession? session,
    bool clearSession = false,
    bool? isLoading,
    PendingEmailVerification? pendingVerification,
    bool clearPendingVerification = false,
    int? otpResendSecondsRemaining,
    String? passwordResetEmail,
    bool clearPasswordReset = false,
    String? verifiedResetCode,
    bool clearVerifiedResetCode = false,
    bool? passwordResetCompleted,
    String? infoMessage,
    bool clearInfoMessage = false,
    String? prefilledEmail,
    bool clearPrefilledEmail = false,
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
      passwordResetEmail: clearPasswordReset
          ? null
          : (passwordResetEmail ?? this.passwordResetEmail),
      verifiedResetCode: (clearPasswordReset || clearVerifiedResetCode)
          ? null
          : (verifiedResetCode ?? this.verifiedResetCode),
      passwordResetCompleted:
          passwordResetCompleted ?? this.passwordResetCompleted,
      infoMessage: clearInfoMessage ? null : (infoMessage ?? this.infoMessage),
      prefilledEmail: clearPrefilledEmail
          ? null
          : (prefilledEmail ?? this.prefilledEmail),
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
        other.passwordResetEmail == passwordResetEmail &&
        other.verifiedResetCode == verifiedResetCode &&
        other.passwordResetCompleted == passwordResetCompleted &&
        other.infoMessage == infoMessage &&
        other.prefilledEmail == prefilledEmail &&
        other.failure == failure;
  }

  @override
  int get hashCode => Object.hash(
    status,
    session,
    isLoading,
    pendingVerification,
    otpResendSecondsRemaining,
    passwordResetEmail,
    verifiedResetCode,
    passwordResetCompleted,
    infoMessage,
    prefilledEmail,
    failure,
  );
}
