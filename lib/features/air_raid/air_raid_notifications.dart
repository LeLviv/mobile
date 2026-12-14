import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mobile/core/constants/app_strings.dart';
import 'package:mobile/core/notifications/notification_service.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/home/models/alert_status.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AirRaidNotificationService {
  AirRaidNotificationService._internal();

  static final AirRaidNotificationService instance =
      AirRaidNotificationService._internal();

  final _notificationService = NotificationService.instance;
  final _statusController = StreamController<AlertStatus>.broadcast();

  Stream<AlertStatus> get statusStream => _statusController.stream;

  static const String _airAlertPreferenceKey = 'notifications_air_raid_enabled';
  static const String _sirenPreferenceKey =
      'notifications_air_raid_siren_enabled';
  static const String _airAlertTopic = 'air_raid_alert';
  static const int notificationId = 1;

  static const _sirenChannel = NotificationChannelConfig(
    id: 'air_raid_alerts_channel',
    name: 'Air Raid Alerts',
    description: 'Air Raid Alert Channel with high priority',
    sound: 'siren',
    iosSound: 'siren.wav',
  );

  static const _defaultChannel = NotificationChannelConfig(
    id: 'air_raid_alerts_default_channel',
    name: 'Air Raid Alerts (Default Sound)',
    description: 'Air Raid Alert Channel with default notification sound',
  );

  Future<bool> isAirAlertEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    return prefs.getBool(_airAlertPreferenceKey) ?? false; // OFF by default
  }

  /// Requests OS permission when enabling. Returns the resulting enabled state
  /// (returns false if the user denies system notification permissions).
  Future<bool> setAirAlertEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();

    if (!enabled) {
      await _notificationService.unsubscribeFromTopic(_airAlertTopic);
      await prefs.setBool(_airAlertPreferenceKey, false);
      return false;
    }

    final granted = await _notificationService.setupFCM(
      onDataReceived: handleDataPayload,
      requestPermission: true, // Prompts OS permission dialog here
    );

    if (!granted) {
      await _notificationService.unsubscribeFromTopic(_airAlertTopic);
      await prefs.setBool(_airAlertPreferenceKey, false);
      return false;
    }

    await _notificationService.subscribeToTopic(_airAlertTopic);
    await prefs.setBool(_airAlertPreferenceKey, true);
    return true;
  }

  Future<bool> isSirenEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    return prefs.getBool(_sirenPreferenceKey) ?? false;
  }

  Future<void> setSirenEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_sirenPreferenceKey, enabled);
  }

  Future<bool> _isAuthenticated() async {
    // Match your TokenStorage method name (e.g., read() or getToken())
    final token = await TokenStorage().read();
    return token != null && token.isNotEmpty;
  }

  /// Call this on app startup / login for returning users:
  /// attaches listeners silently ONLY if already enabled and authorized.
  Future<void> syncSubscription() async {
    if (!await _isAuthenticated() || !await isAirAlertEnabled()) {
      await _notificationService.unsubscribeFromTopic(_airAlertTopic);
      return;
    }

    final stillAuthorized = await _notificationService.setupFCM(
      onDataReceived: handleDataPayload,
      requestPermission: false, // Never prompts on startup
    );

    if (stillAuthorized) {
      await _notificationService.subscribeToTopic(_airAlertTopic);
    } else {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_airAlertPreferenceKey, false);
    }
  }

  /// Call on logout / account deletion so the next user starts with alerts OFF.
  Future<void> resetOnLogout() async {
    await _notificationService.unsubscribeFromTopic(_airAlertTopic);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_airAlertPreferenceKey, false);
    await prefs.setBool(_sirenPreferenceKey, false);
  }

  Future<void> handleDataPayload(Map<String, dynamic> data) async {
    if (!await _isAuthenticated() || !await isAirAlertEnabled()) return;

    final String? status = data['status']?.toString();
    final String? time = data['time']?.toString();

    final channel = await isSirenEnabled() ? _sirenChannel : _defaultChannel;
    await _notificationService.createChannel(channel);

    final trimmedTime = time?.trim();
    final now = DateTime.now();
    final displayTime = (trimmedTime != null && trimmedTime.isNotEmpty)
        ? trimmedTime
        : '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    final String title;
    final String body;
    switch (status) {
      case 'RED':
        title = AppStrings.alertActive;
        body = AppStrings.alertRed;
        break;
      case 'YELLOW':
        title = AppStrings.alertActive;
        body = AppStrings.alertYellow;
        break;
      case 'NONE':
        title = AppStrings.alertClear;
        body = AppStrings.alertNone;
        break;
      default:
        debugPrint('WARNING: Received invalid air raid status');
        return;
    }

    final parsedStatus = AlertStatus.parse(status ?? '');
    if (parsedStatus != AlertStatus.unknown) {
      _statusController.add(parsedStatus);
    }

    await _notificationService.showNotification(
      id: notificationId,
      title: '$displayTime $title',
      channel: channel,
      body: body,
    );
  }
}
