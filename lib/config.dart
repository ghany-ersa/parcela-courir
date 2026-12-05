/// App-wide constants.
abstract final class AppConfig {
  static const appName = 'Parcela Courir';

  /// Override with: flutter run --dart-define=API_BASE_URL=https://...
  static const apiBaseUrl = String.fromEnvironment('API_BASE_URL');
}
