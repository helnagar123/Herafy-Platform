import 'package:flutter_application_1/core/services/api_client.dart';

/// Categorized authentication error scenarios aligned with the 7 approved
/// error states in the Herafy Auth Design Reference (`design.md` §7.2).
enum AuthErrorKind {
  invalidCredentials,
  phoneNotVerified,
  otpInvalid,
  otpExpired,
  rateLimited,
  accountBanned,
  networkError,
  sessionExpired,
  backendContractPending,
  generic,
}

/// Immutable authentication failure model mapped to user-safe Arabic copy.
class AuthFailure {
  /// Creates an [AuthFailure].
  const AuthFailure({
    required this.kind,
    required this.title,
    required this.message,
    this.fieldErrors = const <String, List<String>>{},
    this.phoneForAction,
  });

  /// Maps an [ApiException] into one of the approved Herafy [AuthFailure] states.
  factory AuthFailure.fromApiException(
    ApiException exception, {
    String? phoneForAction,
    bool isOtpContext = false,
  }) {
    final code = exception.errorCode?.trim().toUpperCase();

    if (exception.type == ApiErrorType.notConfigured) {
      return const AuthFailure(
        kind: AuthErrorKind.backendContractPending,
        title: 'خدمة المصادقة غير مرتبطة بالخادم بعد',
        message:
            'لم يتم نشر عقود ونقاط نهاية المصادقة في الـ Backend حتى الآن. '
            'تم تجهيز طبقة الاتصال لتفعيلها فور توفرها.',
      );
    }

    if (code == 'PHONE_NOT_VERIFIED' || code == 'UNVERIFIED_PHONE') {
      return AuthFailure.phoneNotVerified(phone: phoneForAction);
    }
    if (code == 'OTP_EXPIRED' || code == 'CODE_EXPIRED') {
      return const AuthFailure.otpExpired();
    }
    if (code == 'OTP_INVALID' || code == 'INVALID_OTP') {
      return const AuthFailure.otpInvalid();
    }
    if (code == 'ACCOUNT_BANNED' ||
        code == 'USER_BANNED' ||
        code == 'SUSPENDED') {
      return const AuthFailure.accountBanned();
    }
    if (code == 'SESSION_EXPIRED' || code == 'TOKEN_EXPIRED') {
      return const AuthFailure.sessionExpired();
    }
    if (code == 'RATE_LIMITED' ||
        code == 'TOO_MANY_ATTEMPTS' ||
        exception.type == ApiErrorType.rateLimited) {
      return const AuthFailure.rateLimited();
    }
    if (code == 'INVALID_CREDENTIALS') {
      return const AuthFailure.invalidCredentials();
    }

    switch (exception.type) {
      case ApiErrorType.network:
      case ApiErrorType.timeout:
        return const AuthFailure.networkError();
      case ApiErrorType.unauthorized:
        return isOtpContext
            ? const AuthFailure.otpInvalid()
            : const AuthFailure.invalidCredentials();
      case ApiErrorType.forbidden:
        return const AuthFailure.accountBanned();
      case ApiErrorType.validation:
        if (isOtpContext) {
          return AuthFailure(
            kind: AuthErrorKind.otpInvalid,
            title: 'رمز التحقق غير صحيح',
            message: exception.message.isNotEmpty
                ? exception.message
                : 'تأكد من كتابة الأرقام الستة المرسلة في الرسالة النصية.',
            fieldErrors: exception.fieldErrors,
          );
        }
        return AuthFailure(
          kind: AuthErrorKind.generic,
          title: 'تعذر إتمام الطلب',
          message: exception.message,
          fieldErrors: exception.fieldErrors,
        );
      case ApiErrorType.rateLimited:
        return const AuthFailure.rateLimited();
      case ApiErrorType.server:
      case ApiErrorType.unknown:
      case ApiErrorType.notConfigured:
        return AuthFailure(
          kind: AuthErrorKind.generic,
          title: 'تعذر إتمام الطلب',
          message: exception.message.isNotEmpty
              ? exception.message
              : 'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.',
          fieldErrors: exception.fieldErrors,
        );
    }
  }

  /// Approved Error State 1 — Invalid Credentials.
  const AuthFailure.invalidCredentials()
    : kind = AuthErrorKind.invalidCredentials,
      title = 'بيانات الدخول غير صحيحة',
      message = 'رقم الهاتف أو كلمة المرور غير مطابقة. تأكد من إدخال رقم الهاتف المصري المسجل (11 رقماً).',
      fieldErrors = const <String, List<String>>{},
      phoneForAction = null;

  /// Approved Error State 2 — Phone Not Verified.
  const AuthFailure.phoneNotVerified({String? phone})
    : kind = AuthErrorKind.phoneNotVerified,
      title = 'رقم الهاتف غير موثق بعد',
      message = 'لم يتم إكمال تأكيد رمز التحقق SMS لهذا الرقم. يجب تأكيد الهاتف قبل الدخول.',
      fieldErrors = const <String, List<String>>{},
      phoneForAction = phone;

  /// Approved OTP inline error — Wrong OTP Code.
  const AuthFailure.otpInvalid()
    : kind = AuthErrorKind.otpInvalid,
      title = 'رمز التحقق غير صحيح',
      message = 'تأكد من كتابة الأرقام الستة المرسلة في الرسالة النصية.',
      fieldErrors = const <String, List<String>>{},
      phoneForAction = null;

  /// Approved Error State 3 — Expired OTP.
  const AuthFailure.otpExpired()
    : kind = AuthErrorKind.otpExpired,
      title = 'انتهت صلاحية رمز التحقق (OTP)',
      message = 'الرمز المدخل انتهت صلاحيته. اطلب رمزاً جديداً للمتابعة.',
      fieldErrors = const <String, List<String>>{},
      phoneForAction = null;

  /// Approved Error State 4 — Rate Limit / Too Many Attempts.
  const AuthFailure.rateLimited()
    : kind = AuthErrorKind.rateLimited,
      title = 'تجاوزت الحد المسموح للمحاولات',
      message = 'تم إيقاف المحاولات مؤقتاً لحماية حسابك. يمكنك المحاولة لاحقاً أو استعادة كلمة المرور.',
      fieldErrors = const <String, List<String>>{},
      phoneForAction = null;

  /// Approved Error State 5 — Account Banned by Admin.
  const AuthFailure.accountBanned()
    : kind = AuthErrorKind.accountBanned,
      title = 'تم حظر الحساب من الإدارة',
      message = 'هذا الحساب موقوف حالياً لمخالفة شروط الاستخدام. تواصل مع الدعم الفني للاستفسار.',
      fieldErrors = const <String, List<String>>{},
      phoneForAction = null;

  /// Approved Error State 6 — Network Error.
  const AuthFailure.networkError()
    : kind = AuthErrorKind.networkError,
      title = 'انقطاع الاتصال بالشبكة',
      message = 'تعذر الوصول إلى خادم التحقق. تأكد من اتصالك بالإنترنت ثم أعد المحاولة.',
      fieldErrors = const <String, List<String>>{},
      phoneForAction = null;

  /// Approved Error State 7 — Session Expired.
  const AuthFailure.sessionExpired()
    : kind = AuthErrorKind.sessionExpired,
      title = 'انتهت جلسة العمل',
      message = 'لأسباب أمنية تم تسجيل خروجك بعد انتهاء الجلسة. يرجى تسجيل الدخول مرة أخرى.',
      fieldErrors = const <String, List<String>>{},
      phoneForAction = null;

  /// High-level failure category.
  final AuthErrorKind kind;

  /// Bold Arabic alert title.
  final String title;

  /// Supporting Arabic explanation.
  final String message;

  /// Optional per-field backend validation errors.
  final Map<String, List<String>> fieldErrors;

  /// Optional normalized phone number for recovery actions (e.g. send OTP).
  final String? phoneForAction;

  /// Whether this alert should render with warning tone rather than error tone.
  bool get isWarningTone =>
      kind == AuthErrorKind.phoneNotVerified ||
      kind == AuthErrorKind.networkError ||
      kind == AuthErrorKind.sessionExpired ||
      kind == AuthErrorKind.backendContractPending;

  /// Returns the first field error message matching any key in [fieldNames].
  String? firstFieldError(List<String> fieldNames) {
    for (final name in fieldNames) {
      final target = name.toLowerCase();
      for (final entry in fieldErrors.entries) {
        if (entry.key.toLowerCase() == target && entry.value.isNotEmpty) {
          return entry.value.first;
        }
      }
    }
    return null;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AuthFailure &&
        other.kind == kind &&
        other.title == title &&
        other.message == message &&
        other.phoneForAction == phoneForAction;
  }

  @override
  int get hashCode => Object.hash(kind, title, message, phoneForAction);

  @override
  String toString() => 'AuthFailure(kind: $kind, title: $title)';
}
