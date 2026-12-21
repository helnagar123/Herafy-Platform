/// Centralized route path constants shared across the app shell and features.
///
/// Kept free of any imports from `features/` to preserve strict `core/` isolation.
abstract final class AppRoutes {
  /// Initial startup & session restoration screen.
  static const String splash = '/splash';

  /// Authentication routes (guest-accessible).
  static const String login = '/login';
  static const String register = '/register';
  static const String otpVerification = '/otp-verification';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';
  static const String resetPasswordSuccess = '/reset-password-success';

  /// Role-specific protected shell destinations.
  static const String clientHome = '/client';
  static const String providerHome = '/provider';
  static const String adminUnsupported = '/admin-unsupported';
}
