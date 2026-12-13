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
}
