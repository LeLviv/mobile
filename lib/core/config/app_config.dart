class AppConfig {
  AppConfig._();

  static const String _flavor = String.fromEnvironment('FLUTTER_APP_FLAVOR');
  static const String _baseUrl = String.fromEnvironment('API_BASE_URL');

  static const bool isDev = _flavor == 'dev';
  static const bool isProd = _flavor == 'prod';

  static String? _devApiBaseUrlOverride;

  static const String defaultApiBaseUrl = _baseUrl;

  static String get apiBaseUrl {
    if (isDev) {
      final override = _devApiBaseUrlOverride;
      if (override != null && override.isNotEmpty) {
        return override;
      }
    }
    assert(
      _baseUrl.isNotEmpty,
      'API_BASE_URL is not configured! Please provide environment variables via: '
      '--dart-define-from-file=.env.dev',
    );
    return _baseUrl;
  }

  static void setDevApiBaseUrlOverride(String? url) {
    if (!isDev) return;
    final trimmed = url?.trim().replaceAll(RegExp(r'/+$'), '');
    _devApiBaseUrlOverride = (trimmed == null || trimmed.isEmpty)
        ? null
        : trimmed;
  }

  static const double defaultLatitude = 49.8397;
  static const double defaultLongitude = 24.0297;
}
