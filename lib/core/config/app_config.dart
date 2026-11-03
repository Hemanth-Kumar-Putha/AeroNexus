/// Set at build/run time, never hardcoded:
///   flutter run -d chrome --dart-define=API_URL=http://localhost:8000
///   flutter build web --dart-define=API_URL=https://api.yourdomain.com
class AppConfig {
  static const apiBaseUrl =
      String.fromEnvironment('API_URL', defaultValue: 'http://localhost:8000');
}
