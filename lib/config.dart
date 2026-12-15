/// App-wide constants.
abstract final class AppConfig {
  static const appName = 'Parcela Courir';

  /// REST API base URL: the shared server. To use the placeholder API in
  /// `mock_server/` instead:
  /// flutter run --dart-define=API_BASE_URL=http://localhost:8080
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://parcela.mgm-lab.net',
  );

  /// Couriers offered in the dropdown. The server has no courier endpoint, so
  /// the list is fixed here; the first one is selected on first launch.
  static const courierIds = ['c1'];
}
