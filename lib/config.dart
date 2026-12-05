/// App-wide constants.
abstract final class AppConfig {
  static const appName = 'Parcela Courir';

  /// Override with: flutter run --dart-define=API_BASE_URL=https://...
  static const apiBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// Courier whose packages are listed. Set with --dart-define=COURIER_ID=...
  static const courierId = String.fromEnvironment('COURIER_ID');
  // list package 
}
