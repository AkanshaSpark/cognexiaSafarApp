//lib/config/app_api_config.dart

class AppApiConfig {
  const AppApiConfig._();

  // These values are based on the provided Postman collections.
  static const String baseUrl = 'https://www.stagingapi.bdsd.technology/api';
  static const String backendBaseUrl = String.fromEnvironment(
    'BACKEND_BASE_URL',
    defaultValue: 'http://localhost:5000/api',
  );
  static const String username = 'TTS';
  static const String password = 'TTS@001';
  static const String defaultUserIp = '0.0.0.0';
}
