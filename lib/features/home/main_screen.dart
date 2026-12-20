import 'package:material_ui/material_ui.dart';
import 'package:mobile/features/map/map_screen.dart';

import '../../core/config/app_config.dart';
import '../../core/constants/feature_flags.dart';
import '../../core/localization/locale_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/widgets/chat_fab.dart';
import '../forms/forms_page.dart';
import '../events/events_page.dart';
import '../news/news_page.dart';
import 'home_page.dart';
import 'widgets/app_bottom_nav.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

enum _MainTab { transport, news, home, events, forms }

class _MainScreenState extends State<MainScreen> {
  static _MainTab _lastTab = _MainTab.home;

  late final List<_MainTab> _tabs = [
    _MainTab.transport,
    if (FeatureFlags.showNews) _MainTab.news,
    _MainTab.home,
    _MainTab.events,
    _MainTab.forms,
  ];

  late int _navIndex = () {
    if (!AppConfig.isDev) {
      return FeatureFlags.showNews ? 2 : 1;
    }

    final idx = _tabs.indexOf(_lastTab);
    return idx >= 0 ? idx : _tabs.indexOf(_MainTab.home);
  }();

  late final List<Widget> _pages = [
    const TransportPage(),
    if (FeatureFlags.showNews) const NewsPage(),
    const HomePage(),
    const EventsPage(),
    const FormsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocaleController.instance,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.homeBackground,
          body: SafeArea(
            child: Stack(
              children: [
                IndexedStack(index: _navIndex, children: _pages),
                Positioned(
                  right: AppDimens.homeFabRight,
                  bottom:
                      AppDimens.navHeight +
                      AppDimens.navMargin +
                      AppDimens.spaceM,
                  child: const ChatFab(),
                ),
                Positioned(
                  left: AppDimens.navMargin,
                  right: AppDimens.navMargin,
                  bottom: AppDimens.navMargin,
                  child: AppBottomNav(
                    currentIndex: _navIndex,
                    onTap: (i) {
                      setState(() {
                        _navIndex = i;

                        if (AppConfig.isDev) {
                          _lastTab = _tabs[i];
                        }
                      });
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
