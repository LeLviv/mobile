import '../config/app_config.dart';

/// All application feature flags.
/// Adding a new value here automatically exposes it in the dev-only Flags menu.
enum FeatureFlag {
  showNews(bool.fromEnvironment('SHOW_NEWS', defaultValue: true)),
  showPowerOutages(
    bool.fromEnvironment('SHOW_POWER_OUTAGES', defaultValue: true),
  ),
  showGoogleAuth(
    bool.fromEnvironment('SHOW_GOOGLE_AUTH', defaultValue: AppConfig.isDev),
  ),
  showNotifications(
    bool.fromEnvironment('SHOW_NOTIFICATIONS', defaultValue: AppConfig.isDev),
  ),
  showPhone(bool.fromEnvironment('SHOW_PHONE', defaultValue: AppConfig.isDev)),
  showLeoCard(
    bool.fromEnvironment('SHOW_LEO_CARD', defaultValue: AppConfig.isDev),
  ),
  showWeatherDetails(
    bool.fromEnvironment('SHOW_WEATHER_DETAILS', defaultValue: AppConfig.isDev),
  ),
  showCnap(bool.fromEnvironment('SHOW_CNAP', defaultValue: AppConfig.isDev));

  const FeatureFlag(this.defaultValue);

  final bool defaultValue;

  bool get isEnabled => FeatureFlags.isEnabled(this);
}

class FeatureFlags {
  FeatureFlags._();

  static final Map<String, bool> _devOverrides = <String, bool>{};

  static bool isEnabled(FeatureFlag flag) {
    if (!AppConfig.isDev) return flag.defaultValue;
    return _devOverrides[flag.name] ?? flag.defaultValue;
  }

  static bool get showNews => isEnabled(FeatureFlag.showNews);
  static bool get showPowerOutages => isEnabled(FeatureFlag.showPowerOutages);
  static bool get showGoogleAuth => isEnabled(FeatureFlag.showGoogleAuth);
  static bool get showNotifications => isEnabled(FeatureFlag.showNotifications);
  static bool get showPhone => isEnabled(FeatureFlag.showPhone);
  static bool get showLeoCard => isEnabled(FeatureFlag.showLeoCard);
  static bool get showWeatherDetails =>
      isEnabled(FeatureFlag.showWeatherDetails);
  static bool get showCnap => isEnabled(FeatureFlag.showCnap);

  static Map<String, bool> get allValues => {
    for (final flag in FeatureFlag.values) flag.name: isEnabled(flag),
  };

  static Map<String, bool> get defaultValues => {
    for (final flag in FeatureFlag.values) flag.name: flag.defaultValue,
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
