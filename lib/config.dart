/// App-wide constants.
abstract final class AppConfig {
  static const appName = 'Parcela Courir';

  /// REST API base URL. Defaults to the placeholder API in `mock_server/`.
  /// Point the app at the shared server with:
  /// flutter run --dart-define=API_BASE_URL=https://...
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8080',
  );
}
