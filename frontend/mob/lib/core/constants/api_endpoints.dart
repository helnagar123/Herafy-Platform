/// Centralized API base URL configuration and known endpoint paths.
///
/// Backend Auth endpoint paths are intentionally NOT fabricated here because
/// the Herafy Backend Auth API contract has not been published yet.
abstract final class ApiEndpoints {
  /// Configurable base API URL provided via `--dart-define=API_BASE_URL=...`.
  ///
  /// Defaults to the local ASP.NET Core development URL from `launchSettings.json`
  /// (`http://localhost:5094`). Android emulators targeting host localhost
  /// should pass `--dart-define=API_BASE_URL=http://10.0.2.2:5094`.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:5094',
  );

  /// Health check endpoint.
  static const String health = '/health';
}
