import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/core/notifications/notification_service.dart';

import 'dart:async';

import 'package:mobile/features/map/map_screen.dart';
import 'package:mobile/firebase_options_dev.dart' as dev_firebase;
import 'package:mobile/firebase_options_prod.dart' as prod_firebase;

import 'core/config/app_config.dart';
import 'core/constants/app_routes.dart';
import 'core/dev_tools/dev_http_overrides.dart';
import 'core/dev_tools/dev_logger.dart';
import 'core/dev_tools/dev_menu_trigger.dart';
import 'core/dev_tools/dev_route_observer.dart';
import 'core/dev_tools/dev_tools_service.dart';
import 'core/localization/locale_controller.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/lviv_time.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/register_screen.dart';
import 'features/chatbot/chatbot_page.dart';
import 'features/home/main_screen.dart';
import 'features/settings/user_settings_screen.dart';
import 'features/splash/splash_screen.dart';
import 'features/vehicles/my_cars_page.dart';

class AppScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
  };
}

final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (AppConfig.isDev) {
    DevLogger.instance.install();
    DevHttpOverrides.install();
    await DevToolsService.instance.initialize();
  }
  await NotificationService.instance.initializeLocalNotifications();
  await LocaleController.instance.init();
  LvivTime.init();
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    final firebaseOptions = AppConfig.isProd
        ? prod_firebase.DefaultFirebaseOptions.currentPlatform
        : dev_firebase.DefaultFirebaseOptions.currentPlatform;
    await Firebase.initializeApp(options: firebaseOptions);
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingHandler);
  }

  runApp(
    ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) => MaterialApp(
        navigatorKey: _navigatorKey,
        navigatorObservers: AppConfig.isDev
            ? [DevRouteObserver.instance]
            : const [],
        debugShowCheckedModeBanner: false,
        locale: LocaleController.instance.locale,
        theme: AppTheme.light,
        scrollBehavior: AppScrollBehavior(),
        builder: AppConfig.isDev
            ? (context, child) => DevMenuTrigger(
                navigatorKey: _navigatorKey,
                child: child ?? const SizedBox.shrink(),
              )
            : null,
        initialRoute: AppRoutes.splash,
        routes: {
          AppRoutes.splash: (_) => const SplashScreen(),
          AppRoutes.login: (_) => const LoginScreen(),
          AppRoutes.register: (_) => const RegisterScreen(),
          AppRoutes.home: (_) => const MainScreen(),
          AppRoutes.usersettings: (_) => const UserSettingsScreen(),
          AppRoutes.map: (_) => const TransportPage(),
          AppRoutes.chatbot: (_) => const ChatbotPage(),
          AppRoutes.myCars: (_) => const MyCarsPage(),
        },
      ),
    ),
  );
}
