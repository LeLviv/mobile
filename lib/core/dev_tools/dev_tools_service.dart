import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';
import '../constants/feature_flags.dart';
import '../notifications/notification_service.dart';
import '../storage/token_storage.dart';
import 'dev_logger.dart';

enum DevEnvironmentPreset {
  defaultEnv('Default (.env)'),
  dev('Dev'),
  stage('Stage'),
  custom('Custom URL');

  const DevEnvironmentPreset(this.label);

  final String label;
}

/// Manages dev-only runtime configuration, token inspection, and cache clearing.
/// Excluded from prod binaries via compile-time `AppConfig.isDev` tree-shaking.
class DevToolsService {
  DevToolsService._();

  static final DevToolsService instance = DevToolsService._();

  static const _keyBaseUrlOverride = 'dev_tools_api_base_url';
  static const _keyPreset = 'dev_tools_env_preset';
  static const _keyFeatureFlags = 'dev_tools_feature_flags';
  static const _keyTrackedTopics = 'dev_tools_fcm_topics';

  final ValueNotifier<int> flagsVersion = ValueNotifier<int>(0);

  static const String devPresetUrl = String.fromEnvironment(
    'DEV_API_BASE_URL',
    defaultValue: AppConfig.defaultApiBaseUrl,
  );
  static const String stagePresetUrl = String.fromEnvironment(
    'STAGE_API_BASE_URL',
    defaultValue: 'https://stage.lelviv.example.com',
  );

  DevEnvironmentPreset _currentPreset = DevEnvironmentPreset.defaultEnv;
  DevEnvironmentPreset get currentPreset => _currentPreset;

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final savedUrl = prefs.getString(_keyBaseUrlOverride);
    final savedPresetName = prefs.getString(_keyPreset);

    if (savedPresetName != null) {
      _currentPreset = DevEnvironmentPreset.values.firstWhere(
        (preset) => preset.name == savedPresetName,
        orElse: () => DevEnvironmentPreset.defaultEnv,
      );
    }

    if (savedUrl != null && savedUrl.isNotEmpty) {
      AppConfig.setDevApiBaseUrlOverride(savedUrl);
      DevLogger.instance.log('Loaded dev API Base URL override: $savedUrl');
    }

    final savedFlagsJson = prefs.getString(_keyFeatureFlags);
    if (savedFlagsJson != null && savedFlagsJson.isNotEmpty) {
      try {
        final decoded = jsonDecode(savedFlagsJson);
        if (decoded is Map<String, dynamic>) {
          for (final entry in decoded.entries) {
            if (entry.value is bool) {
              FeatureFlags.setDevOverride(entry.key, entry.value as bool);
            }
          }
          flagsVersion.value++;
          DevLogger.instance.log(
            'Loaded ${decoded.length} dev FeatureFlag overrides',
          );
        }
      } catch (e) {
        DevLogger.instance.log(
          'Failed to parse saved FeatureFlags: $e',
          level: DevLogLevel.warning,
        );
      }
    }
  }

  Future<void> setFeatureFlag(String key, bool value) async {
    FeatureFlags.setDevOverride(key, value);
    flagsVersion.value++;
    final prefs = await SharedPreferences.getInstance();
    final current = Map<String, bool>.from(FeatureFlags.allValues);
    await prefs.setString(_keyFeatureFlags, jsonEncode(current));
    DevLogger.instance.log('FeatureFlag $key = $value');
  }

  Future<void> resetFeatureFlags() async {
    FeatureFlags.resetDevOverrides();
    flagsVersion.value++;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyFeatureFlags);
    DevLogger.instance.log('Reset all FeatureFlags to defaults');
  }

  Future<void> sendTestNotification() async {
    await NotificationService.instance.showNotification(
      id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title: 'LeLviv Dev Test',
      body: 'Тестове локальне сповіщення (${DateTime.now().toIso8601String()})',
    );
    DevLogger.instance.log('Sent test local notification');
  }

  Future<List<String>> getTrackedTopics() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_keyTrackedTopics) ?? <String>['air_raid'];
  }

  Future<void> subscribeTopic(String topic) async {
    final normalized = topic.trim();
    if (normalized.isEmpty) return;
    await NotificationService.instance.subscribeToTopic(normalized);
    final prefs = await SharedPreferences.getInstance();
    final topics = (prefs.getStringList(_keyTrackedTopics) ?? <String>[])
        .toSet()
      ..add(normalized);
    await prefs.setStringList(_keyTrackedTopics, topics.toList());
    DevLogger.instance.log('Subscribed to FCM topic: $normalized');
  }

  Future<void> unsubscribeTopic(String topic) async {
    final normalized = topic.trim();
    if (normalized.isEmpty) return;
    await NotificationService.instance.unsubscribeFromTopic(normalized);
    final prefs = await SharedPreferences.getInstance();
    final topics = (prefs.getStringList(_keyTrackedTopics) ?? <String>[])
        .toSet()
      ..remove(normalized);
    await prefs.setStringList(_keyTrackedTopics, topics.toList());
    DevLogger.instance.log('Unsubscribed from FCM topic: $normalized');
  }

  String? presetUrlFor(DevEnvironmentPreset preset) {
    return switch (preset) {
      DevEnvironmentPreset.defaultEnv => AppConfig.defaultApiBaseUrl,
      DevEnvironmentPreset.dev => devPresetUrl,
      DevEnvironmentPreset.stage => stagePresetUrl,
      DevEnvironmentPreset.custom => null,
    };
  }

  String? validateUrl(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return 'URL не може бути порожнім';
    final uri = Uri.tryParse(trimmed);
    if (uri == null ||
        !(uri.isScheme('http') || uri.isScheme('https')) ||
        uri.host.isEmpty) {
      return 'Введіть коректний URL (http:// або https://)';
    }
    return null;
  }

  Future<void> applyBaseUrl({
    required DevEnvironmentPreset preset,
    required String url,
  }) async {
    final normalized = url.trim().replaceAll(RegExp(r'/+$'), '');
    final prefs = await SharedPreferences.getInstance();

    _currentPreset = preset;
    await prefs.setString(_keyPreset, preset.name);

    if (preset == DevEnvironmentPreset.defaultEnv) {
      await prefs.remove(_keyBaseUrlOverride);
      AppConfig.setDevApiBaseUrlOverride(null);
      DevLogger.instance.log(
        'Reset API Base URL to default: ${AppConfig.defaultApiBaseUrl}',
      );
    } else {
      await prefs.setString(_keyBaseUrlOverride, normalized);
      AppConfig.setDevApiBaseUrlOverride(normalized);
      DevLogger.instance.log(
        'Applied API Base URL (${preset.label}): $normalized',
      );
    }
  }

  Future<void> resetBaseUrl() async {
    await applyBaseUrl(
      preset: DevEnvironmentPreset.defaultEnv,
      url: AppConfig.defaultApiBaseUrl,
    );
  }

  Future<String?> getFcmToken() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return null;
    }
    try {
      final token = await FirebaseMessaging.instance.getToken();
      DevLogger.instance.log('Fetched FCM token (${token?.length ?? 0} chars)');
      return token;
    } catch (e) {
      DevLogger.instance.log(
        'Failed to fetch FCM token: $e',
        level: DevLogLevel.error,
      );
      return null;
    }
  }

  Future<String?> readCurrentAuthToken() async {
    try {
      return await TokenStorage().read();
    } catch (e) {
      DevLogger.instance.log(
        'Failed to read auth token: $e',
        level: DevLogLevel.error,
      );
      return null;
    }
  }

  Future<void> clearAuthTokens() async {
    await TokenStorage().clearAll();
    DevLogger.instance.log('Cleared all auth tokens from secure storage');
  }

  Future<void> clearSharedPreferences({bool keepDevOverride = true}) async {
    final prefs = await SharedPreferences.getInstance();
    final savedUrl = keepDevOverride
        ? prefs.getString(_keyBaseUrlOverride)
        : null;
    final savedPreset = keepDevOverride ? prefs.getString(_keyPreset) : null;

    await prefs.clear();

    if (savedUrl != null) {
      await prefs.setString(_keyBaseUrlOverride, savedUrl);
    }
    if (savedPreset != null) {
      await prefs.setString(_keyPreset, savedPreset);
    }
    DevLogger.instance.log('Cleared SharedPreferences');
  }

  void clearImageCache() {
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
    DevLogger.instance.log('Cleared Flutter image cache');
  }

  Future<void> clearAllCache({bool keepDevOverride = true}) async {
    await clearAuthTokens();
    await clearSharedPreferences(keepDevOverride: keepDevOverride);
    clearImageCache();
  }
}
