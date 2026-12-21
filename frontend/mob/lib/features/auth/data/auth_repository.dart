import 'package:flutter_application_1/core/constants/api_endpoints.dart';
import 'package:flutter_application_1/core/services/api_client.dart';
import 'package:flutter_application_1/features/auth/models/auth_requests.dart';
import 'package:flutter_application_1/features/auth/models/auth_session.dart';
import 'package:flutter_application_1/features/auth/models/auth_user.dart';

/// Explicit Backend Auth API endpoint paths matching `Herafy.API`.
class AuthEndpointConfig {
  /// Creates an [AuthEndpointConfig].
  const AuthEndpointConfig({
    required this.loginPath,
    required this.mePath,
    required this.registerPath,
    required this.confirmEmailPath,
    required this.resendConfirmationPath,
    required this.forgotPasswordPath,
    required this.verifyResetCodePath,
    required this.resetPasswordPath,
  });

  /// Authoritative `Herafy.API` Module 1 endpoints verified against Backend controllers.
  static const AuthEndpointConfig herafy = AuthEndpointConfig(
    loginPath: ApiEndpoints.authLogin,
    mePath: ApiEndpoints.authMe,
    registerPath: ApiEndpoints.authRegister,
    confirmEmailPath: ApiEndpoints.authConfirmEmail,
    resendConfirmationPath: ApiEndpoints.authResendConfirmation,
    forgotPasswordPath: ApiEndpoints.authForgotPassword,
    verifyResetCodePath: ApiEndpoints.authVerifyResetCode,
    resetPasswordPath: ApiEndpoints.authResetPassword,
  );

  final String loginPath;
  final String mePath;
  final String registerPath;
  final String confirmEmailPath;
  final String resendConfirmationPath;
  final String forgotPasswordPath;
  final String verifyResetCodePath;
  final String resetPasswordPath;
}

/// Abstract authentication repository boundary isolating `AuthController` from
/// backend transport and DTO details.
abstract interface class AuthRepository {
  /// Authenticates a user with email and password (`POST /api/auth/login`).
  Future<AuthSession> login(LoginRequest request);

  /// Fetches the authenticated user's authoritative identity (`GET /api/auth/me`).
  Future<AuthUser> getCurrentUser();

  /// Registers a new `Customer` or `Craftsman` account (`POST /api/auth/register`).
  Future<RegisterResponse> register(RegisterRequest request);

  /// Confirms a registered account's email with a 6-digit OTP (`POST /api/auth/confirm-email`).
  Future<String> confirmEmail(ConfirmEmailRequest request);

  /// Resends the 6-digit email confirmation OTP (`POST /api/auth/resend-confirmation`).
  Future<String> resendConfirmation(ResendConfirmationRequest request);

  /// Requests a 6-digit password reset email OTP (`POST /api/auth/forgot-password`).
  Future<String> requestPasswordReset(ForgotPasswordRequest request);

  /// Verifies a 6-digit password reset OTP without consuming it
  /// (`POST /api/auth/verify-reset-code`).
  Future<String> verifyResetCode(VerifyResetCodeRequest request);

  /// Verifies the reset OTP and sets a new password (`POST /api/auth/reset-password`).
  Future<String> resetPassword(ResetPasswordRequest request);
}

/// Remote [AuthRepository] implementation backed by [ApiClient] and `Herafy.API`.
class RemoteAuthRepository implements AuthRepository {
  /// Creates a [RemoteAuthRepository].
  ///
  /// Defaults to [AuthEndpointConfig.herafy] pointing to the verified `Herafy.API`
  /// Module 1 endpoints. Pass `endpoints: null` explicitly only when testing
  /// unconfigured boundary behavior.
  const RemoteAuthRepository({
    required this._apiClient,
    this._endpoints = AuthEndpointConfig.herafy,
  });

  final ApiClient _apiClient;
  final AuthEndpointConfig? _endpoints;

  AuthEndpointConfig _requireEndpoints() {
    final config = _endpoints;
    if (config == null) {
      throw const ApiException(
        'لم يتم ربط نقاط نهاية المصادقة بالـ Backend بعد.',
        type: ApiErrorType.notConfigured,
      );
    }
    return config;
  }

  @override
  Future<AuthSession> login(LoginRequest request) async {
    final endpoints = _requireEndpoints();
    final json = await _apiClient.post(
      endpoints.loginPath,
      body: request.toJson(),
    );
    return AuthSession.fromJson(json);
  }

  @override
  Future<AuthUser> getCurrentUser() async {
    final endpoints = _requireEndpoints();
    final json = await _apiClient.get(endpoints.mePath);
    return AuthUser.fromJson(json);
  }

  @override
  Future<RegisterResponse> register(RegisterRequest request) async {
    final endpoints = _requireEndpoints();
    final json = await _apiClient.post(
      endpoints.registerPath,
      body: request.toJson(),
    );
    return RegisterResponse.fromJson(json);
  }

  @override
  Future<String> confirmEmail(ConfirmEmailRequest request) async {
    final endpoints = _requireEndpoints();
    final json = await _apiClient.post(
      endpoints.confirmEmailPath,
      body: request.toJson(),
    );
    return (json['message'] ?? '').toString();
  }

  @override
  Future<String> resendConfirmation(ResendConfirmationRequest request) async {
    final endpoints = _requireEndpoints();
    final json = await _apiClient.post(
      endpoints.resendConfirmationPath,
      body: request.toJson(),
    );
    return (json['message'] ?? '').toString();
  }

  @override
  Future<String> requestPasswordReset(ForgotPasswordRequest request) async {
    final endpoints = _requireEndpoints();
    final json = await _apiClient.post(
      endpoints.forgotPasswordPath,
      body: request.toJson(),
    );
    return (json['message'] ?? '').toString();
  }

  @override
  Future<String> verifyResetCode(VerifyResetCodeRequest request) async {
    final endpoints = _requireEndpoints();
    final json = await _apiClient.post(
      endpoints.verifyResetCodePath,
      body: request.toJson(),
    );
    return (json['message'] ?? '').toString();
  }

  @override
  Future<String> resetPassword(ResetPasswordRequest request) async {
    final endpoints = _requireEndpoints();
    final json = await _apiClient.post(
      endpoints.resetPasswordPath,
      body: request.toJson(),
    );
    return (json['message'] ?? '').toString();
  }
}
