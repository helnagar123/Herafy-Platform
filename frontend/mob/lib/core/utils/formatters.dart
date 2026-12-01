/// Common text and value formatting helpers reusable across features.
abstract final class Formatters {
  /// Capitalizes the first character of [value] after trimming whitespace.
  static String capitalize(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.length == 1) return trimmed.toUpperCase();
    return '${trimmed[0].toUpperCase()}${trimmed.substring(1)}';
  }

  /// Truncates [value] to [maxLength] characters, appending '...' if shortened.
  static String truncate(String value, int maxLength) {
    if (maxLength <= 0) return '';
    if (value.length <= maxLength) return value;
    if (maxLength <= 3) return value.substring(0, maxLength);
    return '${value.substring(0, maxLength - 3)}...';
  }
}
