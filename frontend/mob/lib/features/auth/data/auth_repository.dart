import 'package:flutter_application_1/core/services/api_client.dart';
import 'package:flutter_application_1/features/auth/models/auth_requests.dart';
import 'package:flutter_application_1/features/auth/models/auth_session.dart';

/// Explicit endpoint paths supplied once the Backend Auth API contract is published.
///
/// Kept injectable so zero backend paths are ever fabricated in frontend code.
class AuthEndpointConfig {
  /// Creates an [AuthEndpointConfig].
  const AuthEndpointConfig({
    required this.loginPath,
    required this.registerPath,
    required this.verifyOtpPath,
    required this.resendOtpPath,
    required this.forgotPasswordPath,
    required this.resetPasswordPath,
    required this.logoutPath,
  });

  final String loginPath;
  final String registerPath;
  final String verifyOtpPath;
  final String resendOtpPath;
  final String forgotPasswordPath;
  final String resetPasswordPath;
  final String logoutPath;
}

/// Abstract authentication repository boundary isolating `AuthController` from
/// backend transport and DTO details.
abstract interface class AuthRepository {
  /// Authenticates a user with Egyptian phone number and password.
  Future<AuthOperationResult> login(LoginRequest request);

  /// Registers a new Client or Service Provider account and triggers SMS OTP.
  Future<AuthOperationResult> register(RegisterRequest request);

  /// Verifies a 6-digit SMS OTP code for registration or password reset.
  Future<AuthOperationResult> verifyOtp(OtpVerifyRequest request);

  /// Requests a fresh SMS OTP code.
  Future<void> resendOtp(ResendOtpRequest request);

  /// Initiates the forgot-password SMS OTP challenge.
  Future<void> requestPasswordReset(ForgotPasswordRequest request);

  /// Submits a new password using the verified password-reset token.
  Future<void> resetPassword(ResetPasswordRequest request);

  /// Invalidates the current session on the backend, if supported.
  Future<void> logout({String? refreshToken});
}

/// Remote [AuthRepository] implementation backed by [ApiClient].
///
/// When [endpoints] is `null` (because the Backend Auth API contract has not
/// been published yet), every call throws a clear [ApiException] with
/// [ApiErrorType.notConfigured] instead of calling invented paths or faking
/// backend success.
class RemoteAuthRepository implements AuthRepository {
  /// Creates a [RemoteAuthRepository].
  const RemoteAuthRepository({required this._apiClient, this._endpoints});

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
  Future<AuthOperationResult> login(LoginRequest request) async {
    final endpoints = _requireEndpoints();
    final json = await _apiClient.post(
      endpoints.loginPath,
      body: request.toJson(),
    );
    return _parseAuthOperationResult(json);
  }

  @override
  Future<AuthOperationResult> register(RegisterRequest request) async {
    final endpoints = _requireEndpoints();
    final json = await _apiClient.post(
      endpoints.registerPath,
      body: request.toJson(),
    );
    return _parseAuthOperationResult(json, defaultRequiresOtp: true);
  }

  @override
  Future<AuthOperationResult> verifyOtp(OtpVerifyRequest request) async {
    final endpoints = _requireEndpoints();
    final json = await _apiClient.post(
      endpoints.verifyOtpPath,
      body: request.toJson(),
    );
    return _parseAuthOperationResult(json);
  }

  @override
  Future<void> resendOtp(ResendOtpRequest request) async {
    final endpoints = _requireEndpoints();
    await _apiClient.post(endpoints.resendOtpPath, body: request.toJson());
  }

  @override
  Future<void> requestPasswordReset(ForgotPasswordRequest request) async {
    final endpoints = _requireEndpoints();
    await _apiClient.post(endpoints.forgotPasswordPath, body: request.toJson());
  }

  @override
  Future<void> resetPassword(ResetPasswordRequest request) async {
    final endpoints = _requireEndpoints();
    await _apiClient.post(endpoints.resetPasswordPath, body: request.toJson());
  }

  @override
  Future<void> logout({String? refreshToken}) async {
    final config = _endpoints;
    if (config == null) return;
    await _apiClient.post(
      config.logoutPath,
      body: <String, dynamic>{'refreshToken': ?refreshToken},
    );
  }

  AuthOperationResult _parseAuthOperationResult(
    Map<String, dynamic> json, {
    bool defaultRequiresOtp = false,
  }) {
    final requiresOtp = json['requiresOtp'] as bool? ?? defaultRequiresOtp;
    final resetToken = json['resetToken'] as String?;

    AuthSession? session;
    if (json['accessToken'] != null || json['token'] != null) {
      session = AuthSession.fromJson(json);
    }

    return AuthOperationResult(
      session: session,
      requiresOtp: requiresOtp,
      resetToken: resetToken,
    );
  }
}
