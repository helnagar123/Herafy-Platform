import 'package:flutter_application_1/features/auth/models/user_role.dart';

/// Active email-confirmation OTP challenge tracked in [AuthState].
class PendingEmailVerification {
  /// Creates a [PendingEmailVerification].
  const PendingEmailVerification({required this.email, this.role});

  /// Normalized email address receiving the 6-digit confirmation OTP.
  final String email;

  /// Selected top-level role when initiated from registration.
  final UserRole? role;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PendingEmailVerification &&
        other.email == email &&
        other.role == role;
  }

  @override
  int get hashCode => Object.hash(email, role);
}

/// Login request input aligned with Backend `LoginRequest` (`POST /api/auth/login`).
class LoginRequest {
  /// Creates a [LoginRequest].
  const LoginRequest({required this.email, required this.password});

  final String email;
  final String password;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'email': email,
    'password': password,
  };
}

/// Registration request input aligned with Backend `RegisterDto` (`POST /api/auth/register`).
class RegisterRequest {
  /// Creates a [RegisterRequest].
  const RegisterRequest({
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.password,
    required this.role,
  });

  final String fullName;
  final String email;
  final String phoneNumber;
  final String password;

  /// Must be [UserRole.client] (`Customer`) or [UserRole.serviceProvider] (`Craftsman`).
  final UserRole role;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'fullName': fullName,
    'email': email,
    'phoneNumber': phoneNumber,
    'password': password,
    'role': role.toBackendRole(),
  };
}

/// Response returned by `POST /api/auth/register` (`RegisterResponseDto`).
class RegisterResponse {
  /// Creates a [RegisterResponse].
  const RegisterResponse({required this.message, required this.email});

  factory RegisterResponse.fromJson(Map<String, dynamic> json) {
    return RegisterResponse(
      message: (json['message'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
    );
  }

  final String message;
  final String email;
}

/// Email confirmation request aligned with Backend `ConfirmEmailDto` (`POST /api/auth/confirm-email`).
class ConfirmEmailRequest {
  /// Creates a [ConfirmEmailRequest].
  const ConfirmEmailRequest({required this.email, required this.code});

  final String email;
  final String code;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'email': email,
    'code': code,
  };
}

/// Confirmation code resend request aligned with Backend `ResendConfirmationDto`.
class ResendConfirmationRequest {
  /// Creates a [ResendConfirmationRequest].
  const ResendConfirmationRequest({required this.email});

  final String email;

  Map<String, dynamic> toJson() => <String, dynamic>{'email': email};
}

/// Forgot password initiation input aligned with Backend `ForgotPasswordDto`.
class ForgotPasswordRequest {
  /// Creates a [ForgotPasswordRequest].
  const ForgotPasswordRequest({required this.email});

  final String email;

  Map<String, dynamic> toJson() => <String, dynamic>{'email': email};
}

/// Password reset OTP pre-verification input aligned with Backend `VerifyResetCodeDto`
/// (`POST /api/auth/verify-reset-code`).
class VerifyResetCodeRequest {
  /// Creates a [VerifyResetCodeRequest].
  const VerifyResetCodeRequest({required this.email, required this.code});

  final String email;
  final String code;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'email': email,
    'code': code,
  };
}

/// Password reset submission aligned with Backend `ResetPasswordDto`.
class ResetPasswordRequest {
  /// Creates a [ResetPasswordRequest].
  const ResetPasswordRequest({
    required this.email,
    required this.code,
    required this.newPassword,
    required this.confirmPassword,
  });

  final String email;
  final String code;
  final String newPassword;
  final String confirmPassword;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'email': email,
    'code': code,
    'newPassword': newPassword,
    'confirmPassword': confirmPassword,
  };
}
