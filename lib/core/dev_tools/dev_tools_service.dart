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

class DevUrlPreset {
  const DevUrlPreset({
    required this.name,
    required this.url,
    this.isCustom = false,
  });

  final String name;
  final String url;
  final bool isCustom;

  Map<String, dynamic> toJson() => {'name': name, 'url': url};

  static DevUrlPreset? fromJson(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    final name = raw['name'];
    final url = raw['url'];
    if (name is! String || url is! String || url.trim().isEmpty) return null;
    return DevUrlPreset(
      name: name.trim().isEmpty ? url.trim() : name.trim(),
      url: url.trim(),
      isCustom: true,
    );
  }
}

/// Manages dev-only runtime configuration, token inspection, and cache clearing.
/// Excluded from prod binaries via compile-time `AppConfig.isDev` tree-shaking.
class DevToolsService {
  DevToolsService._();

  static final DevToolsService instance = DevToolsService._();

  static const _keyBaseUrlOverride = 'dev_tools_api_base_url';
  static const _keySavedUrlPresets = 'dev_tools_saved_url_presets';
  static const _keyFeatureFlags = 'dev_tools_feature_flags';
  static const _keyTrackedTopics = 'dev_tools_fcm_topics';

  /// Predefined presets from `.env` via `--dart-define-from-file`:
  /// Format: `Label1=https://host1/api/v1,Label2=https://host2/api/v1`
  /// or comma-separated URLs: `https://host1/api/v1,https://host2/api/v1`.
  static const String _envPresetsRaw = String.fromEnvironment(
    'DEV_API_URL_PRESETS',
  );

  final ValueNotifier<int> flagsVersion = ValueNotifier<int>(0);

  List<DevUrlPreset> _savedPresets = <DevUrlPreset>[];

  List<DevUrlPreset> get envPresets {
    final result = <DevUrlPreset>[
      if (AppConfig.defaultApiBaseUrl.isNotEmpty)
        const DevUrlPreset(
          name: 'Default (.env)',
          url: AppConfig.defaultApiBaseUrl,
        ),
    ];

    if (_envPresetsRaw.trim().isEmpty) return result;

    for (final rawItem in _envPresetsRaw.split(',')) {
      final item = rawItem.trim();
      if (item.isEmpty) continue;
      final eqIndex = item.indexOf('=');
      if (eqIndex > 0) {
        final name = item.substring(0, eqIndex).trim();
        final url = item
            .substring(eqIndex + 1)
            .trim()
            .replaceAll(RegExp(r'/+$'), '');
        if (url.isNotEmpty) {
          result.add(DevUrlPreset(name: name.isEmpty ? url : name, url: url));
        }
      } else {
        final url = item.replaceAll(RegExp(r'/+$'), '');
        final uri = Uri.tryParse(url);
        final label = (uri != null && uri.host.isNotEmpty) ? uri.host : url;
        result.add(DevUrlPreset(name: label, url: url));
      }
    }
    return result;
  }

  List<DevUrlPreset> get savedPresets => List.unmodifiable(_savedPresets);

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final savedUrl = prefs.getString(_keyBaseUrlOverride);

    if (savedUrl != null && savedUrl.isNotEmpty) {
      AppConfig.setDevApiBaseUrlOverride(savedUrl);
      DevLogger.instance.log('Loaded dev API Base URL override: $savedUrl');
    }

    final savedPresetsJson = prefs.getString(_keySavedUrlPresets);
    if (savedPresetsJson != null && savedPresetsJson.isNotEmpty) {
      try {
        final decoded = jsonDecode(savedPresetsJson);
        if (decoded is List) {
          _savedPresets = decoded
              .map(DevUrlPreset.fromJson)
              .whereType<DevUrlPreset>()
              .toList();
        }
      } catch (e) {
        DevLogger.instance.log(
          'Failed to parse saved URL presets: $e',
          level: DevLogLevel.warning,
        );
      }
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
    final topics =
        (prefs.getStringList(_keyTrackedTopics) ?? <String>[]).toSet()
          ..add(normalized);
    await prefs.setStringList(_keyTrackedTopics, topics.toList());
    DevLogger.instance.log('Subscribed to FCM topic: $normalized');
  }

  Future<void> unsubscribeTopic(String topic) async {
    final normalized = topic.trim();
    if (normalized.isEmpty) return;
    await NotificationService.instance.unsubscribeFromTopic(normalized);
    final prefs = await SharedPreferences.getInstance();
    final topics =
        (prefs.getStringList(_keyTrackedTopics) ?? <String>[]).toSet()
          ..remove(normalized);
    await prefs.setStringList(_keyTrackedTopics, topics.toList());
    DevLogger.instance.log('Unsubscribed from FCM topic: $normalized');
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

  Future<void> applyBaseUrl(String url) async {
    final normalized = url.trim().replaceAll(RegExp(r'/+$'), '');
    final defaultNormalized = AppConfig.defaultApiBaseUrl.trim().replaceAll(
      RegExp(r'/+$'),
      '',
    );
    final prefs = await SharedPreferences.getInstance();

    if (normalized == defaultNormalized) {
      await prefs.remove(_keyBaseUrlOverride);
      AppConfig.setDevApiBaseUrlOverride(null);
      DevLogger.instance.log(
        'Reset API Base URL to default: ${AppConfig.defaultApiBaseUrl}',
      );
    } else {
      await prefs.setString(_keyBaseUrlOverride, normalized);
      AppConfig.setDevApiBaseUrlOverride(normalized);
      DevLogger.instance.log('Applied API Base URL: $normalized');
    }
  }

  Future<void> resetBaseUrl() async {
    await applyBaseUrl(AppConfig.defaultApiBaseUrl);
  }

  Future<void> saveCustomPreset({
    required String name,
    required String url,
  }) async {
    final normalizedUrl = url.trim().replaceAll(RegExp(r'/+$'), '');
    final uri = Uri.tryParse(normalizedUrl);
    final normalizedName = name.trim().isNotEmpty
        ? name.trim()
        : (uri != null && uri.host.isNotEmpty ? uri.host : normalizedUrl);

    _savedPresets.removeWhere(
      (p) => p.url == normalizedUrl || p.name == normalizedName,
    );
    _savedPresets.add(
      DevUrlPreset(name: normalizedName, url: normalizedUrl, isCustom: true),
    );
    await _persistSavedPresets();
    DevLogger.instance.log(
      'Saved custom URL preset "$normalizedName": $normalizedUrl',
    );
  }

  Future<void> removeCustomPreset(DevUrlPreset preset) async {
    _savedPresets.removeWhere(
      (p) => p.name == preset.name && p.url == preset.url,
    );
    await _persistSavedPresets();
    DevLogger.instance.log('Removed custom URL preset "${preset.name}"');
  }

  Future<void> _persistSavedPresets() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _keySavedUrlPresets,
      jsonEncode(_savedPresets.map((p) => p.toJson()).toList()),
    );
  }

  Future<String?> getFcmToken() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return null;
    }
    try {
      final tokenFuture = FirebaseMessaging.instance.onRegistered.first.timeout(
        const Duration(seconds: 5),
      );
      await FirebaseMessaging.instance.register();
      final token = await tokenFuture;
      DevLogger.instance.log('Fetched FCM token (${token.length} chars)');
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
    final savedPresetsJson = keepDevOverride
        ? prefs.getString(_keySavedUrlPresets)
        : null;

    await prefs.clear();

    if (savedUrl != null) {
      await prefs.setString(_keyBaseUrlOverride, savedUrl);
    }
    if (savedPresetsJson != null) {
      await prefs.setString(_keySavedUrlPresets, savedPresetsJson);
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
