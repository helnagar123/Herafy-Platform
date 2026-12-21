import 'package:flutter_application_1/core/constants/app_constants.dart';

/// Common form field validators reusable across features.
///
/// Frontend validation exists to improve UX only; Backend validation remains
/// authoritative for all business rules.
abstract final class Validators {
  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  /// 11-digit Egyptian mobile phone number starting with 010, 011, 012, or 015.
  static final RegExp _egyptianPhoneRegex = RegExp(r'^01[0125][0-9]{8}$');

  /// Matches at least one ASCII uppercase letter (ASP.NET Identity rule).
  static final RegExp _hasUppercaseRegex = RegExp(r'[A-Z]');

  /// Matches at least one ASCII lowercase letter (ASP.NET Identity rule).
  static final RegExp _hasLowercaseRegex = RegExp(r'[a-z]');

  /// Matches at least one ASCII digit.
  static final RegExp _hasDigitRegex = RegExp(r'[0-9]');

  /// Converts Arabic-Indic (`٠-٩`) and Eastern Arabic (`۰-۹`) numerals to ASCII.
  static String normalizeDigits(String input) {
    const arabicIndic = '٠١٢٣٤٥٦٧٨٩';
    const easternArabic = '۰۱۲۳۴۵۶۷۸۹';
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      final char = String.fromCharCode(rune);
      final idx1 = arabicIndic.indexOf(char);
      if (idx1 != -1) {
        buffer.write(idx1);
        continue;
      }
      final idx2 = easternArabic.indexOf(char);
      if (idx2 != -1) {
        buffer.write(idx2);
        continue;
      }
      buffer.write(char);
    }
    return buffer.toString();
  }

  /// Normalizes an Egyptian phone input by converting Arabic digits and removing spaces/dashes.
  static String normalizePhone(String input) {
    return normalizeDigits(input).replaceAll(RegExp(r'[\s\-]'), '');
  }

  /// Normalizes an email address (`trim().toLowerCase()`).
  static String normalizeEmail(String input) => input.trim().toLowerCase();

  /// Ensures [value] is non-null and contains non-whitespace characters.
  static String? required(String? value, {String message = 'هذا الحقل مطلوب'}) {
    if (value == null || value.trim().isEmpty) {
      return message;
    }
    return null;
  }

  /// Validates user full name aligned with Backend `[Required][MaxLength(150)]`.
  static String? fullName(
    String? value, {
    String emptyMessage = 'يرجى إدخال الاسم الكامل',
    String tooLongMessage = 'الاسم الكامل يجب ألا يتجاوز 150 حرفاً',
  }) {
    final requiredError = required(value, message: emptyMessage);
    if (requiredError != null) return requiredError;
    if (value!.trim().length > 150) {
      return tooLongMessage;
    }
    return null;
  }

  /// Validates an 11-digit Egyptian mobile number (`010`, `011`, `012`, `015`).
  static String? egyptianPhone(
    String? value, {
    String emptyMessage = 'يرجى إدخال رقم الهاتف',
    String invalidMessage =
        'يرجى إدخال رقم هاتف مصري صحيح يبدأ بـ 010 أو 011 أو 012 أو 015',
  }) {
    final requiredError = required(value, message: emptyMessage);
    if (requiredError != null) return requiredError;
    final normalized = normalizePhone(value!);
    if (!_egyptianPhoneRegex.hasMatch(normalized)) {
      return invalidMessage;
    }
    return null;
  }

  /// Validates password presence on Login without over-restricting legacy passwords.
  static String? loginPassword(
    String? value, {
    String emptyMessage = 'يرجى إدخال كلمة المرور',
  }) {
    if (value == null || value.isEmpty) {
      return emptyMessage;
    }
    return null;
  }

  /// Validates new password UX rules aligned with Backend ASP.NET Identity:
  /// >= 8 characters containing at least 1 uppercase letter, 1 lowercase letter, and 1 digit.
  static String? newPassword(
    String? value, {
    int minLength = AppConstants.minPasswordLength,
    String emptyMessage = 'يرجى إدخال كلمة المرور',
    String weakMessage = 'يجب أن تتكون كلمة المرور من 8 أحرف على الأقل وتتضمن حرفاً كبيراً وحرفاً صغيراً ورقماً',
  }) {
    if (value == null || value.isEmpty) {
      return emptyMessage;
    }
    final normalized = normalizeDigits(value);
    if (normalized.length < minLength ||
        !_hasUppercaseRegex.hasMatch(normalized) ||
        !_hasLowercaseRegex.hasMatch(normalized) ||
        !_hasDigitRegex.hasMatch(normalized)) {
      return weakMessage;
    }
    return null;
  }

  /// Validates that confirmation matches [originalPassword].
  static String? confirmPassword(
    String? value,
    String originalPassword, {
    String emptyMessage = 'يرجى تأكيد كلمة المرور',
    String mismatchMessage = 'كلمتا المرور غير متطابقتين',
  }) {
    if (value == null || value.isEmpty) {
      return emptyMessage;
    }
    if (value != originalPassword) {
      return mismatchMessage;
    }
    return null;
  }

  /// Validates an OTP verification code of [length] numeric digits.
  static String? otpCode(String? value, {int length = AppConstants.otpLength}) {
    final normalized = normalizeDigits(value ?? '').trim();
    if (normalized.length != length ||
        !RegExp(r'^[0-9]+$').hasMatch(normalized)) {
      return 'يرجى إدخال رمز التحقق المكون من $length أرقام';
    }
    return null;
  }

  /// Validates that [value] is a properly formatted email address (<= 256 chars).
  static String? email(
    String? value, {
    String emptyMessage = 'يرجى إدخال البريد الإلكتروني',
    String invalidMessage = 'يرجى إدخال بريد إلكتروني صحيح',
  }) {
    final requiredError = required(value, message: emptyMessage);
    if (requiredError != null) return requiredError;
    final trimmed = value!.trim();
    if (trimmed.length > 256 || !_emailRegex.hasMatch(trimmed)) {
      return invalidMessage;
    }
    return null;
  }

  /// Validates that [value] meets the [minLength] character requirement.
  static String? minLength(String? value, int minLength, {String? message}) {
    if (value == null || value.trim().length < minLength) {
      return message ?? 'يجب إدخال $minLength أحرف على الأقل';
    }
    return null;
  }
}
