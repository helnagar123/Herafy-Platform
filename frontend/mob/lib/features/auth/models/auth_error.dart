import 'package:flutter_application_1/core/services/api_client.dart';

/// Categorized authentication error scenarios mapped from real `Herafy.API`
/// `ProblemDetails` / `ValidationProblemDetails` responses and network states.
enum AuthErrorKind {
  invalidCredentials,
  emailNotVerified,
  conflict,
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
    this.emailForAction,
    this.retryAfterSeconds,
  });

  /// Maps an [ApiException] from `Herafy.API` into a user-friendly [AuthFailure].
  factory AuthFailure.fromApiException(
    ApiException exception, {
    String? emailForAction,
    bool isOtpContext = false,
    bool isResetContext = false,
  }) {
    final code = exception.errorCode?.trim().toLowerCase() ?? '';
    final detail = exception.message.trim().toLowerCase();

    if (exception.type == ApiErrorType.notConfigured) {
      return const AuthFailure(
        kind: AuthErrorKind.backendContractPending,
        title: 'خدمة المصادقة غير مرتبطة بالخادم بعد',
        message:
            'لم يتم ربط نقاط نهاية المصادقة بالخادم حتى الآن. '
            'يرجى مراجعة إعدادات الاتصال.',
      );
    }

    if (exception.type == ApiErrorType.network ||
        exception.type == ApiErrorType.timeout) {
      return const AuthFailure.networkError();
    }

    if (exception.type == ApiErrorType.conflict ||
        exception.statusCode == 409) {
      if (code.contains('email') || detail.contains('email')) {
        return const AuthFailure(
          kind: AuthErrorKind.conflict,
          title: 'البريد الإلكتروني مسجل بالفعل',
          message: 'يوجد حساب مسجل بهذا البريد الإلكتروني مسبقاً. يمكنك تسجيل الدخول أو استعادة كلمة المرور.',
        );
      }
      if (code.contains('phone') || detail.contains('phone')) {
        return const AuthFailure(
          kind: AuthErrorKind.conflict,
          title: 'رقم الهاتف مسجل بالفعل',
          message: 'يوجد حساب مسجل برقم الهاتف هذا مسبقاً. يرجى استخدام رقم آخر أو تسجيل الدخول.',
        );
      }
      return const AuthFailure(
        kind: AuthErrorKind.conflict,
        title: 'بيانات الحساب مسجلة بالفعل',
        message: 'البريد الإلكتروني أو رقم الهاتف مستخدم مسبقاً في حساب آخر.',
      );
    }

    if (exception.type == ApiErrorType.rateLimited ||
        exception.statusCode == 429 ||
        code.contains('too many')) {
      final isAttemptLockout =
          detail.contains('failed') ||
          detail.contains('attempts') ||
          code.contains('failed attempts');
      if (isAttemptLockout) {
        return const AuthFailure(
          kind: AuthErrorKind.rateLimited,
          title: 'تجاوزت الحد المسموح للمحاولات',
          message: 'تم إدخال رمز غير صحيح أكثر من الحد المسموح (5 محاولات). يرجى طلب رمز تحقق جديد.',
        );
      }
      final retry = exception.retryAfterSeconds;
      return AuthFailure.rateLimited(retryAfterSeconds: retry);
    }

    if (exception.type == ApiErrorType.unauthorized ||
        exception.statusCode == 401) {
      if (detail.contains('not confirmed') ||
          detail.contains('unconfirmed') ||
          code == 'email_not_verified') {
        return AuthFailure.emailNotVerified(email: emailForAction);
      }
      if (code == 'session_expired' || code == 'token_expired') {
        return const AuthFailure.sessionExpired();
      }
      return const AuthFailure.invalidCredentials();
    }

    if (exception.type == ApiErrorType.forbidden ||
        exception.statusCode == 403) {
      return const AuthFailure.accountBanned();
    }

    if (exception.type == ApiErrorType.validation ||
        exception.statusCode == 400 ||
        exception.statusCode == 422) {
      if (isOtpContext || isResetContext) {
        if (detail.contains('expired') && !detail.contains('invalid')) {
          return const AuthFailure.otpExpired();
        }
        if (detail.contains('invalid') ||
            detail.contains('code') ||
            code.contains('invalid or expired')) {
          return AuthFailure(
            kind: AuthErrorKind.otpInvalid,
            title: 'رمز التحقق غير صحيح أو منتهي الصلاحية',
            message: isResetContext
                ? 'تأكد من كتابة رمز إعادة التعيين المكون من 6 أرقام المرسل إلى بريدك الإلكتروني، أو اطلب رمزاً جديداً.'
                : 'تأكد من كتابة رمز التأكيد المكون من 6 أرقام المرسل إلى بريدك الإلكتروني، أو اطلب رمزاً جديداً.',
            fieldErrors: exception.fieldErrors,
          );
        }
      }

      if (detail.contains('no pending') || code.contains('no pending')) {
        return const AuthFailure(
          kind: AuthErrorKind.generic,
          title: 'لا يوجد حساب بانتظار التأكيد',
          message: 'هذا البريد الإلكتروني مؤكد بالفعل أو غير مسجل. يمكنك محاولة تسجيل الدخول مباشرة.',
        );
      }

      if (detail.contains('phone') || code.contains('invalid phone')) {
        return AuthFailure(
          kind: AuthErrorKind.generic,
          title: 'رقم الهاتف غير صحيح',
          message:
              'يرجى إدخال رقم هاتف مصري صحيح يبدأ بـ 010 أو 011 أو 012 أو 015.',
          fieldErrors: exception.fieldErrors,
        );
      }

      final hasPasswordPolicyIssue =
          detail.contains('uppercase') ||
          detail.contains('lowercase') ||
          detail.contains('digit') ||
          detail.contains('password') ||
          exception.fieldErrors.keys.any(
            (String k) => k.toLowerCase().contains('password'),
          );
      if (hasPasswordPolicyIssue) {
        return AuthFailure(
          kind: AuthErrorKind.generic,
          title: 'كلمة المرور لا تستوفي الشروط',
          message: 'يجب أن تتكون كلمة المرور من 8 أحرف على الأقل وتتضمن حرفاً كبيراً (A-Z) وحرفاً صغيراً (a-z) ورقماً.',
          fieldErrors: exception.fieldErrors,
        );
      }

      return AuthFailure(
        kind: AuthErrorKind.generic,
        title: 'يرجى مراجعة البيانات المدخلة',
        message: exception.message.isNotEmpty ? exception.message : 'تعذر التحقق من البيانات المدخلة. يرجى المراجعة والمحاولة مرة أخرى.',
        fieldErrors: exception.fieldErrors,
      );
    }

    return AuthFailure(
      kind: AuthErrorKind.generic,
      title: 'تعذر إتمام الطلب',
      message: exception.message.isNotEmpty
          ? exception.message
          : 'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.',
      fieldErrors: exception.fieldErrors,
    );
  }

  /// Error State 1 — Invalid Credentials (`401`).
  const AuthFailure.invalidCredentials()
    : kind = AuthErrorKind.invalidCredentials,
      title = 'بيانات الدخول غير صحيحة',
      message = 'البريد الإلكتروني أو كلمة المرور غير مطابقة. تأكد من صحة البيانات ثم أعد المحاولة.',
      fieldErrors = const <String, List<String>>{},
      emailForAction = null,
      retryAfterSeconds = null;

  /// Error State 2 — Email Not Confirmed (`401`).
  const AuthFailure.emailNotVerified({String? email})
    : kind = AuthErrorKind.emailNotVerified,
      title = 'البريد الإلكتروني غير مؤكد بعد',
      message = 'لم يتم تأكيد بريدك الإلكتروني بعد. يرجى إدخال رمز التحقق المرسل إلى بريدك الإلكتروني قبل تسجيل الدخول.',
      fieldErrors = const <String, List<String>>{},
      emailForAction = email,
      retryAfterSeconds = null;

  /// OTP Error — Invalid or Expired Code (`400`).
  const AuthFailure.otpInvalid()
    : kind = AuthErrorKind.otpInvalid,
      title = 'رمز التحقق غير صحيح أو منتهي الصلاحية',
      message = 'تأكد من كتابة الأرقام الستة المرسلة إلى بريدك الإلكتروني أو اطلب رمزاً جديداً.',
      fieldErrors = const <String, List<String>>{},
      emailForAction = null,
      retryAfterSeconds = null;

  /// Error State 3 — Expired OTP.
  const AuthFailure.otpExpired()
    : kind = AuthErrorKind.otpExpired,
      title = 'انتهت صلاحية رمز التحقق (OTP)',
      message = 'الرمز المدخل انتهت صلاحيته. اطلب رمزاً جديداً للمتابعة.',
      fieldErrors = const <String, List<String>>{},
      emailForAction = null,
      retryAfterSeconds = null;

  /// Error State 4 — Rate Limit / Cooldown (`429`).
  factory AuthFailure.rateLimited({int? retryAfterSeconds}) => AuthFailure(
    kind: AuthErrorKind.rateLimited,
    title: 'يرجى الانتظار قبل إعادة المحاولة',
    message: retryAfterSeconds != null && retryAfterSeconds > 0
        ? 'تم إرسال رمز مؤخراً. يرجى الانتظار $retryAfterSeconds ثانية قبل طلب رمز جديد.'
        : 'تم إيقاف المحاولات مؤقتاً لحماية حسابك. يرجى المحاولة بعد قليل.',
    retryAfterSeconds: retryAfterSeconds,
  );

  /// Error State 5 — Account Banned / Forbidden (`403`).
  const AuthFailure.accountBanned()
    : kind = AuthErrorKind.accountBanned,
      title = 'لا يمكن الوصول إلى الحساب',
      message = 'هذا الحساب موقوف حالياً أو لا يملك الصلاحية المطلوبة. تواصل مع الدعم الفني للاستفسار.',
      fieldErrors = const <String, List<String>>{},
      emailForAction = null,
      retryAfterSeconds = null;

  /// Error State 6 — Network Error / Timeout.
  const AuthFailure.networkError()
    : kind = AuthErrorKind.networkError,
      title = 'انقطاع الاتصال بالشبكة',
      message = 'تعذر الوصول إلى خادم التحقق. تأكد من اتصالك بالإنترنت ثم أعد المحاولة.',
      fieldErrors = const <String, List<String>>{},
      emailForAction = null,
      retryAfterSeconds = null;

  /// Error State 7 — Session Expired (`401` on authenticated request).
  const AuthFailure.sessionExpired()
    : kind = AuthErrorKind.sessionExpired,
      title = 'انتهت جلسة العمل',
      message = 'لأسباب أمنية تم تسجيل خروجك بعد انتهاء الجلسة. يرجى تسجيل الدخول مرة أخرى.',
      fieldErrors = const <String, List<String>>{},
      emailForAction = null,
      retryAfterSeconds = null;

  /// High-level failure category.
  final AuthErrorKind kind;

  /// Bold Arabic alert title.
  final String title;

  /// Supporting Arabic explanation.
  final String message;

  /// Optional per-field backend validation errors.
  final Map<String, List<String>> fieldErrors;

  /// Optional normalized email for recovery actions (e.g. resend confirmation).
  final String? emailForAction;

  /// Optional cooldown duration in seconds from HTTP `Retry-After`.
  final int? retryAfterSeconds;

  /// Whether this alert should render with warning tone rather than error tone.
  bool get isWarningTone =>
      kind == AuthErrorKind.emailNotVerified ||
      kind == AuthErrorKind.networkError ||
      kind == AuthErrorKind.sessionExpired ||
      kind == AuthErrorKind.rateLimited ||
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
        other.emailForAction == emailForAction &&
        other.retryAfterSeconds == retryAfterSeconds;
  }

  @override
  int get hashCode =>
      Object.hash(kind, title, message, emailForAction, retryAfterSeconds);

  @override
  String toString() => 'AuthFailure(kind: $kind, title: $title)';
}
