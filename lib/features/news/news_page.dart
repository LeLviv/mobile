import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/widgets/feed_page.dart';
import 'controller/news_controller.dart';
import 'data/news_repository.dart';
import 'data/news_repository_factory.dart';
import 'models/news_item.dart';
import 'news_detail_page.dart';
import 'widgets/news_card.dart';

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
    return FeedPage<NewsItem>(
      listenable: _controller,
      onRefresh: _controller.load,
      headerBuilder: (_) => [
        Text(
          AppStrings.newsTitle.toUpperCase(),
          style: const TextStyle(color: AppColors.homePrimary, fontSize: 32),
        ),
        const SizedBox(height: 14),
      ],
      isLoading: () => _controller.isLoading,
      hasError: () => _controller.hasError,
      errorText: AppStrings.newsLoadError,
      emptyText: AppStrings.newsEmpty,
      items: () => _controller.items,
      itemGap: AppDimens.newsCardGap,
      itemBuilder: (context, item) => NewsCard(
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
    );
  }
}
