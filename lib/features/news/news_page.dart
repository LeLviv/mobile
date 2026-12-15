import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_routes.dart';
import '../../core/constants/app_strings.dart';
import '../../core/profile/profile_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../home/widgets/home_header.dart';
import 'controller/news_controller.dart';
import 'data/news_repository.dart';
import 'data/news_repository_factory.dart';
import 'widgets/news_card.dart';
import 'news_detail_page.dart';

class NewsPage extends StatefulWidget {
  final NewsRepository? repository;

  const NewsPage({super.key, this.repository});

  @override
  State<NewsPage> createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPage> {
  late final NewsController _controller;

  @override
  void initState() {
    super.initState();
    _controller = NewsController(widget.repository ?? createNewsRepository())
      ..load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.homePrimary,
      onRefresh: _controller.load,
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppDimens.homeScreenPadding,
              AppDimens.homeScreenPadding,
              AppDimens.homeScreenPadding,
              AppDimens.homeListBottomPadding,
            ),
            children: [
              ListenableBuilder(
                listenable: ProfileController.instance,
                builder: (context, _) {
                  final profile = ProfileController.instance;
                  return HomeHeader(
                    userName: profile.name.isEmpty
                        ? AppStrings.settingsDefaultName
                        : profile.name,
                    avatar: profile.avatar,
                    avatarUrl: profile.avatarUrl,
                    onNotificationsTap: () {},
                    onAvatarTap: () =>
                        Navigator.pushNamed(context, AppRoutes.usersettings),
                  );
                },
              ),
              const SizedBox(height: 20),
              Text(
                AppStrings.newsTitle.toUpperCase(),
                style: const TextStyle(
                  color: AppColors.homePrimary,
                  fontSize: 32,
                ),
              ),
              const SizedBox(height: 14),
              ..._buildContent(),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _buildContent() {
    if (_controller.isLoading) {
      return const [
        Padding(
          padding: EdgeInsets.only(top: 40),
          child: Center(
            child: CircularProgressIndicator(color: AppColors.homePrimary),
          ),
        ),
      ];
    }

    if (_controller.hasError) {
      return [
        GestureDetector(
          onTap: _controller.load,
          child: const Padding(
            padding: EdgeInsets.only(top: 40),
            child: Text(AppStrings.newsLoadError, textAlign: TextAlign.center),
          ),
        ),
      ];
    }

    final items = _controller.items;
    if (items.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.only(top: 40),
          child: Text(AppStrings.newsEmpty, textAlign: TextAlign.center),
        ),
      ];
    }

    return [
      for (final item in items) ...[
        NewsCard(
          item: item,
          onSaveTap: () => _controller.toggleSaved(item),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  NewsDetailPage(controller: _controller, itemId: item.id),
            ),
          ),
        ),
        const SizedBox(height: AppDimens.newsCardGap),
      ],
    ];
  }
}
