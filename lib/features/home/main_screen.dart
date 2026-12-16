import 'package:material_ui/material_ui.dart';
import 'package:mobile/features/map/map_screen.dart';

import '../../core/constants/feature_flags.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/widgets/chat_fab.dart';
import '../forms/forms_page.dart';
import '../events/events_page.dart';
import 'home_page.dart';
import 'widgets/app_bottom_nav.dart';
import '../news/news_page.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _navIndex = FeatureFlags.showNews ? 2 : 1;

  late final List<Widget> _pages = [
    const TransportPage(),
    if (FeatureFlags.showNews) const NewsPage(),
    const HomePage(),
    const EventsPage(),
    const FormsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.homeBackground,
      body: SafeArea(
        child: Stack(
          children: [
            IndexedStack(index: _navIndex, children: _pages),
            Positioned(
              right: AppDimens.homeFabRight,
              bottom:
                  AppDimens.navHeight + AppDimens.navMargin + AppDimens.spaceM,
              child: const ChatFab(),
            ),
            Positioned(
              left: AppDimens.navMargin,
              right: AppDimens.navMargin,
              bottom: AppDimens.navMargin,
              child: AppBottomNav(
                currentIndex: _navIndex,
                onTap: (i) => setState(() => _navIndex = i),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
