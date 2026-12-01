/// Common form field validators reusable across features.
abstract final class Validators {
  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  /// Ensures [value] is non-null and contains non-whitespace characters.
  static String? required(
    String? value, {
    String message = 'This field is required',
  }) {
    if (value == null || value.trim().isEmpty) {
      return message;
    }
    return null;
  }

  /// Validates that [value] is a properly formatted email address.
  static String? email(
    String? value, {
    String emptyMessage = 'Email is required',
    String invalidMessage = 'Enter a valid email address',
  }) {
    final requiredError = required(value, message: emptyMessage);
    if (requiredError != null) return requiredError;
    if (!_emailRegex.hasMatch(value!.trim())) {
      return invalidMessage;
    }
    return null;
  }

  /// Validates that [value] meets the [minLength] character requirement.
  static String? minLength(
    String? value,
    int minLength, {
    String? message,
  }) {
    if (value == null || value.trim().length < minLength) {
      return message ?? 'Must be at least $minLength characters';
    }
    return null;
  }
}
