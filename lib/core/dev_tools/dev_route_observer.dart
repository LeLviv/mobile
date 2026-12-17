import 'package:material_ui/material_ui.dart';

/// Tracks the last named route in dev flavor so Dev Tools can restore the
/// user's current screen after reloading on a Base URL or FeatureFlag change.
class DevRouteObserver extends NavigatorObserver {
  DevRouteObserver._();

  static final DevRouteObserver instance = DevRouteObserver._();

  String? _lastRouteName;
  String? get lastRouteName => _lastRouteName;

  void _record(Route<dynamic>? route) {
    final name = route?.settings.name;
    if (name != null && name.isNotEmpty) {
      _lastRouteName = name;
    }
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    _record(route);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    _record(newRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    _record(previousRoute);
  }
}
