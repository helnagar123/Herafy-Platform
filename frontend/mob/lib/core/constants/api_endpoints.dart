/// Centralized API base URL configuration and authoritative Backend Auth paths.
abstract final class ApiEndpoints {
  /// Configurable base API URL provided via `--dart-define=API_BASE_URL=...`.
  ///
  /// Defaults to the local ASP.NET Core development URL from `launchSettings.json`
  /// (`http://localhost:5094`). Android emulators targeting host localhost
  /// should pass `--dart-define=API_BASE_URL=http://10.0.2.2:5094`.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:5094',
  );

  /// Health check endpoint.
  static const String health = '/health';

  /// Module 1 — Authentication & Authorization (`Herafy.API`).
  static const String authRegister = '/api/auth/register';
  static const String authConfirmEmail = '/api/auth/confirm-email';
  static const String authResendConfirmation = '/api/auth/resend-confirmation';
  static const String authLogin = '/api/auth/login';
  static const String authMe = '/api/auth/me';
  static const String authForgotPassword = '/api/auth/forgot-password';
  static const String authVerifyResetCode = '/api/auth/verify-reset-code';
  static const String authResetPassword = '/api/auth/reset-password';
}
