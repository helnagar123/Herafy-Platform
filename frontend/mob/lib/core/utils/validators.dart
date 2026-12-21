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

  /// Matches at least one Latin or Arabic letter.
  static final RegExp _hasLetterRegex = RegExp(r'[A-Za-z\u0600-\u06FF]');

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

  /// Ensures [value] is non-null and contains non-whitespace characters.
  static String? required(String? value, {String message = 'هذا الحقل مطلوب'}) {
    if (value == null || value.trim().isEmpty) {
      return message;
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

  /// Validates new password UX rules: >= 8 characters containing letters and digits.
  static String? newPassword(
    String? value, {
    int minLength = AppConstants.minPasswordLength,
    String emptyMessage = 'يرجى إدخال كلمة المرور',
    String weakMessage =
        'يجب أن تتكون كلمة المرور من 8 أحرف على الأقل وتتضمن أرقاماً وحروفاً',
  }) {
    if (value == null || value.isEmpty) {
      return emptyMessage;
    }
    final normalized = normalizeDigits(value);
    if (normalized.length < minLength ||
        !_hasLetterRegex.hasMatch(normalized) ||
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

  /// Validates an SMS OTP code of [length] numeric digits.
  static String? otpCode(String? value, {int length = AppConstants.otpLength}) {
    final normalized = normalizeDigits(value ?? '').trim();
    if (normalized.length != length ||
        !RegExp(r'^[0-9]+$').hasMatch(normalized)) {
      return 'يرجى إدخال رمز التحقق المكون من $length أرقام';
    }
    return null;
  }

  /// Validates that [value] is a properly formatted email address.
  static String? email(
    String? value, {
    String emptyMessage = 'يرجى إدخال البريد الإلكتروني',
    String invalidMessage = 'يرجى إدخال بريد إلكتروني صحيح',
  }) {
    final requiredError = required(value, message: emptyMessage);
    if (requiredError != null) return requiredError;
    if (!_emailRegex.hasMatch(value!.trim())) {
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
