import 'dart:async';
import 'dart:io' show Platform;

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:material_ui/material_ui.dart';

class NotificationChannelConfig {
  const NotificationChannelConfig({
    required this.id,
    required this.name,
    this.description = "",
    this.importance = Importance.max,
    this.priority = Priority.high,
    this.sound,
    this.iosSound,
  });

  final String id;
  final String name;
  final String description;
  final Importance importance;
  final Priority priority;
  final String? sound;
  final String? iosSound;
}

typedef PushDataHandler = Future<void> Function(Map<String, dynamic> data);

class NotificationService {
  NotificationService._internal();

  static final NotificationService instance = NotificationService._internal();

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  // Track stream subscriptions to prevent duplicate listeners if setupFCM() is re-called.
  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<RemoteMessage>? _onMessageOpenedAppSub;

  static const NotificationChannelConfig defaultChannel =
      NotificationChannelConfig(
        id: 'general_alerts_channel',
        name: "Default Notification Channel",
      );

  Future<void> initializeLocalNotifications({
    void Function(NotificationResponse)? onNotificationTap,
  }) async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    // Never request iOS permissions at startup
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const initializationSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );

    await _localNotifications.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: onNotificationTap,
    );
    await createChannel(defaultChannel);
  }

  Future<void> createChannel(NotificationChannelConfig channel) async {
    final androidChannel = AndroidNotificationChannel(
      channel.id,
      channel.name,
      description: channel.description,
      importance: channel.importance,
      sound: channel.sound != null
          ? RawResourceAndroidNotificationSound(channel.sound!)
          : null,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(androidChannel);
  }

  Future<void> subscribeToTopic(String topic) async {
    final messaging = FirebaseMessaging.instance;
    if (Platform.isIOS) {
      String? apnsToken = await messaging.getAPNSToken();
      if (apnsToken == null) {
        await Future<void>.delayed(const Duration(seconds: 3));
        apnsToken = await messaging.getAPNSToken();
      }
      if (apnsToken == null) return;
    }
    await messaging.subscribeToTopic(topic);
  }

  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      final messaging = FirebaseMessaging.instance;
      if (Platform.isIOS) {
        final apnsToken = await messaging.getAPNSToken();
        if (apnsToken == null) return;
      }
      await messaging.unsubscribeFromTopic(topic);
    } catch (e) {
      // Log and ignore so logout/cleanup never fails due to FCM/APNs state
      debugPrint('Failed to unsubscribe from topic $topic: $e');
    }
  }

  /// Configures FCM listeners. Only shows the OS permission dialog when
  /// [requestPermission] is true (i.e., when the user toggles alerts ON).
  Future<bool> setupFCM({
    required PushDataHandler onDataReceived,
    bool requestPermission = false,
  }) async {
    final messaging = FirebaseMessaging.instance;

    final settings = requestPermission
        ? await messaging.requestPermission(
            alert: true,
            badge: true,
            sound: true,
          )
        : await messaging.getNotificationSettings();

    final isAuthorized =
        settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;

    if (!isAuthorized) {
      return false;
    }

    await messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    await _onMessageSub?.cancel();
    _onMessageSub = FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (message.data.isNotEmpty) {
        onDataReceived(message.data);
      }
    });

    await _onMessageOpenedAppSub?.cancel();
    _onMessageOpenedAppSub = FirebaseMessaging.onMessageOpenedApp.listen((
      RemoteMessage message,
    ) {
      // onNotificationTap(message.data);
    });

    return true;
  }

  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    NotificationChannelConfig channel = defaultChannel,
    String? payload,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      channel.id,
      channel.name,
      channelDescription: channel.description,
      importance: channel.importance,
      priority: channel.priority,
      icon: '@mipmap/ic_launcher',
      sound: channel.sound != null
          ? RawResourceAndroidNotificationSound(channel.sound!)
          : null,
    );

    final iosSound =
        channel.iosSound ??
        (channel.sound != null ? '${channel.sound}.wav' : null);

    final notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(presentSound: true, sound: iosSound),
    );

    await _localNotifications.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: notificationDetails,
      payload: payload,
    );
  }
}
