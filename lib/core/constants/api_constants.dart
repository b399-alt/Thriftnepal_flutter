class ApiConstants {
  // Android emulator's alias for the host machine's localhost.
  // Override at build time with --dart-define=API_BASE_URL=http://<host>:5000/api
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:5000/api',
  );

  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 20);
}
