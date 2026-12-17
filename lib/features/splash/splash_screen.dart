import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_routes.dart';
import '../../core/network/user_info_service.dart';
import '../../core/notifications/notification_service.dart';
import '../../core/profile/profile_controller.dart';
import '../../core/storage/token_storage.dart';
import '../air_raid/air_raid_notifications.dart';
import 'lion_loader.dart';

Future<void> routePushPayload(Map<String, dynamic> data) async {
  switch (data['type']?.toString()) {
    case 'AIR':
      await AirRaidNotificationService.instance.handleDataPayload(data);
      break;
  }
}

@pragma('vm:entry-point')
Future<void> firebaseMessagingHandler(RemoteMessage message) async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  await NotificationService.instance.initializeLocalNotifications();
  await routePushPayload(message.data);
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  /// Resolves the initial route (`home` or `login`) and synchronizes
  /// `ProfileController` with the stored JWT for the current `AppConfig.apiBaseUrl`.
  static Future<String> resolveInitialRoute() async {
    final tokenStorage = TokenStorage();
    try {
      final token = await tokenStorage.read();
      if (token == null || token.isEmpty) {
        await ProfileController.instance.clear();
        return AppRoutes.login;
      }

      if (TokenStorage.isJwtExpired(token)) {
        await tokenStorage.clear();
        await ProfileController.instance.clear();
        return AppRoutes.login;
      }

      await ProfileController.instance.restoreProfile();
      ProfileController.instance.setToken(token);

      unawaited(_refreshUserInfo(token));

      return AppRoutes.home;
    } catch (e) {
      debugPrint('Session restore error: $e');
      return AppRoutes.login;
    }
  }

  static Future<void> _refreshUserInfo(String token) async {
    final userInfo = await UserInfoService.fetchUserInfo(token);
    if (ProfileController.instance.name.isEmpty &&
        userInfo.username != null &&
        userInfo.username!.isNotEmpty) {
      ProfileController.instance.setName(userInfo.username!);
    }
    if (userInfo.photoUrl != null && userInfo.photoUrl!.isNotEmpty) {
      ProfileController.instance.setAvatarUrl(userInfo.photoUrl);
    }
  }

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const String skipSplashPrefKey = 'skip_splash_screen';
  final _animationDone = Completer<void>();

  @override
  void initState() {
    super.initState();
    _initializeAndNavigate();
  }

  Future<void> _initializeAndNavigate() async {
    final prefs = await SharedPreferences.getInstance();
    final skipSplash = prefs.getBool(skipSplashPrefKey) ?? false;

    final String nextRoute;
    if (skipSplash) {
      nextRoute = await _initializeApp();
    } else {
      final results = await Future.wait<dynamic>([
        _initializeApp(),
        _animationDone.future,
      ]);
      nextRoute = results[0] as String;
    }

    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(nextRoute);
  }

  Future<String> _initializeApp() async {
    try {
      final notificationService = NotificationService.instance;
      await notificationService.initializeLocalNotifications();
      await AirRaidNotificationService.instance.syncSubscription();
    } catch (e, stackTrace) {
      debugPrint('Notification initialization failed: $e\n$stackTrace');
    }

    return SplashScreen.resolveInitialRoute();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LionLoader(
        assetPath: 'assets/images/lion.png',
        onCycleComplete: () {
          if (!_animationDone.isCompleted) {
            _animationDone.complete();
          }
        },
      ),
    );
  }
}
