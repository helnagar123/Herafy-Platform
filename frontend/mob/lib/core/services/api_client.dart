/// Exception thrown by [ApiClient] implementations when a request fails.
class ApiException implements Exception {
  /// Creates an [ApiException] with a user-readable [message] and optional [statusCode].
  const ApiException(this.message, {this.statusCode});

  /// Human-readable description of the failure.
  final String message;

  /// Optional HTTP status code associated with the failure.
  final int? statusCode;

  @override
  String toString() =>
      'ApiException(statusCode: $statusCode, message: $message)';
}

/// Abstract HTTP/API client contract shared across feature data layers.
///
/// Implement this interface using `http`, `dio`, or another client package
/// when integrating remote APIs.
abstract interface class ApiClient {
  /// Performs a GET request to [path] with optional [queryParameters].
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  });

  /// Performs a POST request to [path] with an optional JSON [body].
  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
  });

  /// Performs a PUT request to [path] with an optional JSON [body].
  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? body,
  });

  /// Performs a DELETE request to [path].
  Future<void> delete(String path);
}
