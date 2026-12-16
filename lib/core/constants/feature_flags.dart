import '../config/app_config.dart';

class FeatureFlags {
  FeatureFlags._();

  static const bool _defaultShowNews = bool.fromEnvironment(
    'SHOW_NEWS',
    defaultValue: true,
  );
  static const bool _defaultShowPowerOutages = bool.fromEnvironment(
    'SHOW_POWER_OUTAGES',
    defaultValue: true,
  );
  static const bool _defaultShowGoogleAuth = bool.fromEnvironment(
    'SHOW_GOOGLE_AUTH',
    defaultValue: AppConfig.isDev,
  );
  static const bool _defaultShowNotifications = bool.fromEnvironment(
    'SHOW_NOTIFICATIONS',
    defaultValue: AppConfig.isDev,
  );
  static const bool _defaultShowPhone = bool.fromEnvironment(
    'SHOW_PHONE',
    defaultValue: AppConfig.isDev,
  );
  static const bool _defaultShowLeoCard = bool.fromEnvironment(
    'SHOW_LEO_CARD',
    defaultValue: AppConfig.isDev,
  );
  static const bool _defaultShowWeatherDetails = bool.fromEnvironment(
    'SHOW_WEATHER_DETAILS',
    defaultValue: AppConfig.isDev,
  );
  static const bool _defaultShowCnap = bool.fromEnvironment(
    'SHOW_CNAP',
    defaultValue: AppConfig.isDev,
  );

  static final Map<String, bool> _devOverrides = <String, bool>{};

  static bool _resolve(String key, bool defaultValue) {
    if (!AppConfig.isDev) return defaultValue;
    return _devOverrides[key] ?? defaultValue;
  }

  static bool get showNews => _resolve('showNews', _defaultShowNews);
  static bool get showPowerOutages =>
      _resolve('showPowerOutages', _defaultShowPowerOutages);
  static bool get showGoogleAuth =>
      _resolve('showGoogleAuth', _defaultShowGoogleAuth);
  static bool get showNotifications =>
      _resolve('showNotifications', _defaultShowNotifications);
  static bool get showPhone => _resolve('showPhone', _defaultShowPhone);
  static bool get showLeoCard => _resolve('showLeoCard', _defaultShowLeoCard);
  static bool get showWeatherDetails =>
      _resolve('showWeatherDetails', _defaultShowWeatherDetails);
  static bool get showCnap => _resolve('showCnap', _defaultShowCnap);

  static Map<String, bool> get allValues => {
    'showNews': showNews,
    'showPowerOutages': showPowerOutages,
    'showGoogleAuth': showGoogleAuth,
    'showNotifications': showNotifications,
    'showPhone': showPhone,
    'showLeoCard': showLeoCard,
    'showWeatherDetails': showWeatherDetails,
    'showCnap': showCnap,
  };

  static Map<String, bool> get defaultValues => const {
    'showNews': _defaultShowNews,
    'showPowerOutages': _defaultShowPowerOutages,
    'showGoogleAuth': _defaultShowGoogleAuth,
    'showNotifications': _defaultShowNotifications,
    'showPhone': _defaultShowPhone,
    'showLeoCard': _defaultShowLeoCard,
    'showWeatherDetails': _defaultShowWeatherDetails,
    'showCnap': _defaultShowCnap,
  };

  static void setDevOverride(String key, bool? value) {
    if (!AppConfig.isDev) return;
    if (value == null) {
      _devOverrides.remove(key);
    } else {
      _devOverrides[key] = value;
    }
  }

  static void resetDevOverrides() {
    if (!AppConfig.isDev) return;
    _devOverrides.clear();
  }
}
