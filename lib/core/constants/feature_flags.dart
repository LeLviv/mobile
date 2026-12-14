import '../config/app_config.dart';

class FeatureFlags {
  FeatureFlags._();

  static const bool showNews = bool.fromEnvironment(
    'SHOW_NEWS',
    defaultValue: AppConfig.isDev,
  );
  static const bool showPowerOutages = bool.fromEnvironment(
    'SHOW_POWER_OUTAGES',
    defaultValue: true,
  );
  static const bool showGoogleAuth = bool.fromEnvironment(
    'SHOW_GOOGLE_AUTH',
    defaultValue: AppConfig.isDev,
  );
  static const bool showNotifications = bool.fromEnvironment(
    'SHOW_NOTIFICATIONS',
    defaultValue: AppConfig.isDev,
  );
  static const bool showPhone = bool.fromEnvironment(
    'SHOW_PHONE',
    defaultValue: AppConfig.isDev,
  );
  static const bool showLeoCard = bool.fromEnvironment(
    'SHOW_LEO_CARD',
    defaultValue: AppConfig.isDev,
  );
  static const bool showWeatherDetails = bool.fromEnvironment(
    'SHOW_WEATHER_DETAILS',
    defaultValue: AppConfig.isDev,
  );
  static const bool showCnap = bool.fromEnvironment(
    'SHOW_CNAP',
    defaultValue: AppConfig.isDev,
  );
}
