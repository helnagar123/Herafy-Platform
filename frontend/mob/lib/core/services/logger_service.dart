import 'package:flutter/foundation.dart';

/// Lightweight application logger that prints only in debug builds.
abstract final class LoggerService {
  /// Logs an informational message with an optional [tag].
  static void info(String message, {String tag = 'APP'}) {
    if (!kDebugMode) return;
    debugPrint('[$tag] INFO: $message');
  }

  /// Logs a warning message with an optional [tag].
  static void warning(String message, {String tag = 'APP'}) {
    if (!kDebugMode) return;
    debugPrint('[$tag] WARN: $message');
  }

  /// Logs an error message with optional [error] and [stackTrace].
  static void error(
    String message, {
    String tag = 'APP',
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (!kDebugMode) return;
    debugPrint('[$tag] ERROR: $message${error != null ? ' | $error' : ''}');
    if (stackTrace != null) {
      debugPrint(stackTrace.toString());
    }
  }
}
