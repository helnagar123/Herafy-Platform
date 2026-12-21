/// Categorized HTTP/network failure types mapped by [ApiClient].
enum ApiErrorType {
  network,
  timeout,
  unauthorized,
  forbidden,
  conflict,
  validation,
  rateLimited,
  server,
  notConfigured,
  unknown,
}

/// Exception thrown by [ApiClient] implementations when a request fails.
class ApiException implements Exception {
  /// Creates an [ApiException] with a user-readable [message] and metadata.
  const ApiException(
    this.message, {
    this.statusCode,
    this.type = ApiErrorType.unknown,
    this.errorCode,
    this.fieldErrors = const <String, List<String>>{},
    this.retryAfterSeconds,
  });

  /// Safe, human-readable description of the failure (never raw stack traces).
  final String message;

  /// Optional HTTP status code associated with the failure.
  final int? statusCode;

  /// High-level error classification for UI/state handling.
  final ApiErrorType type;

  /// Optional machine-readable backend error code or ProblemDetails title.
  final String? errorCode;

  /// Optional per-field validation errors returned by the backend.
  final Map<String, List<String>> fieldErrors;

  /// Optional cooldown duration parsed from the HTTP `Retry-After` header.
  final int? retryAfterSeconds;

  @override
  String toString() =>
      'ApiException(type: $type, statusCode: $statusCode, '
      'errorCode: $errorCode, retryAfterSeconds: $retryAfterSeconds, '
      'message: $message)';
}

/// Abstract HTTP/API client contract shared across feature data layers.
abstract interface class ApiClient {
  /// Performs a GET request to [path] with optional [queryParameters] and [headers].
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  });

  /// Performs a POST request to [path] with an optional JSON [body] and [headers].
  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  });

  /// Performs a PUT request to [path] with an optional JSON [body] and [headers].
  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  });

  /// Performs a DELETE request to [path] with optional [headers].
  Future<void> delete(String path, {Map<String, String>? headers});
}
