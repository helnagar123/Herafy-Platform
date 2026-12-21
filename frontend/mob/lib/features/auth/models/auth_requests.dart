import 'package:flutter_application_1/features/auth/models/auth_session.dart';
import 'package:flutter_application_1/features/auth/models/user_role.dart';

/// Context indicating why an SMS OTP verification step was initiated.
enum OtpPurpose {
  registration,
  passwordReset;

  String toJson() => switch (this) {
    OtpPurpose.registration => 'Registration',
    OtpPurpose.passwordReset => 'PasswordReset',
  };
}

/// Active OTP verification challenge tracked in [AuthState].
class PendingOtpVerification {
  /// Creates a [PendingOtpVerification].
  const PendingOtpVerification({
    required this.phone,
    required this.purpose,
    this.role,
  });

  /// Normalized 11-digit Egyptian phone number receiving the SMS code.
  final String phone;

  /// Whether this OTP verifies a new account or a password reset.
  final OtpPurpose purpose;

  /// Selected top-level role when [purpose] is [OtpPurpose.registration].
  final UserRole? role;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PendingOtpVerification &&
        other.phone == phone &&
        other.purpose == purpose &&
        other.role == role;
  }

  @override
  int get hashCode => Object.hash(phone, purpose, role);
}

/// Login request input (Egyptian phone + password).
class LoginRequest {
  /// Creates a [LoginRequest].
  const LoginRequest({required this.phone, required this.password});

  final String phone;
  final String password;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'phoneNumber': phone,
    'password': password,
  };
}

/// Registration request input (Client or Service Provider + phone + password).
class RegisterRequest {
  /// Creates a [RegisterRequest].
  const RegisterRequest({
    required this.role,
    required this.phone,
    required this.password,
  });

  /// Must be [UserRole.client] or [UserRole.serviceProvider].
  final UserRole role;
  final String phone;
  final String password;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'role': role.toJson(),
    'phoneNumber': phone,
    'password': password,
  };
}

/// OTP verification submission input.
class OtpVerifyRequest {
  /// Creates an [OtpVerifyRequest].
  const OtpVerifyRequest({
    required this.phone,
    required this.code,
    required this.purpose,
  });

  final String phone;
  final String code;
  final OtpPurpose purpose;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'phoneNumber': phone,
    'otpCode': code,
    'purpose': purpose.toJson(),
  };
}

/// OTP resend request input.
class ResendOtpRequest {
  /// Creates a [ResendOtpRequest].
  const ResendOtpRequest({required this.phone, required this.purpose});

  final String phone;
  final OtpPurpose purpose;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'phoneNumber': phone,
    'purpose': purpose.toJson(),
  };
}

/// Forgot password initiation input.
class ForgotPasswordRequest {
  /// Creates a [ForgotPasswordRequest].
  const ForgotPasswordRequest({required this.phone});

  final String phone;

  Map<String, dynamic> toJson() => <String, dynamic>{'phoneNumber': phone};
}

/// Password reset submission input (after OTP verification).
class ResetPasswordRequest {
  /// Creates a [ResetPasswordRequest].
  const ResetPasswordRequest({
    required this.phone,
    required this.resetToken,
    required this.newPassword,
  });

  final String phone;
  final String resetToken;
  final String newPassword;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'phoneNumber': phone,
    'resetToken': resetToken,
    'newPassword': newPassword,
  };
}

/// Result returned by repository authentication operations.
class AuthOperationResult {
  /// Creates an [AuthOperationResult].
  const AuthOperationResult({
    this.session,
    this.requiresOtp = false,
    this.resetToken,
  });

  /// Active session if authentication completed.
  final AuthSession? session;

  /// True when the backend requires SMS OTP confirmation before login completes.
  final bool requiresOtp;

  /// Short-lived token issued after password-reset OTP verification.
  final String? resetToken;
}
