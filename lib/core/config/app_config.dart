class AppConfig {
  AppConfig._();

  static const String _flavor = String.fromEnvironment('FLUTTER_APP_FLAVOR');
  static const String _baseUrl = String.fromEnvironment('API_BASE_URL');

  static const bool isDev = _flavor == 'dev';
  static const bool isProd = _flavor == 'prod';

  static String get apiBaseUrl {
    assert(
      _baseUrl.isNotEmpty,
      'API_BASE_URL is not configured! Please provide environment variables via: '
      '--dart-define-from-file=.env.dev',
    );
    return _baseUrl;
  }

  static const double defaultLatitude = 49.8397;
  static const double defaultLongitude = 24.0297;
}
