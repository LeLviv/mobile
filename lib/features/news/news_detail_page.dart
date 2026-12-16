import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/widgets/bookmark_button.dart';
import '../../core/widgets/smart_image.dart';
import 'controller/news_controller.dart';
import 'data/news_dates.dart';
import 'models/news_item.dart';

class NewsDetailPage extends StatelessWidget {
  final NewsController controller;
  final String itemId;

  const NewsDetailPage({
    super.key,
    required this.controller,
    required this.itemId,
  });

  static const double _imageHeight = 230;
  static const double _buttonSize = 44;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.homeBackground,
      appBar: AppBar(
        backgroundColor: AppColors.homeBackground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: AppColors.homePrimary,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final matches = controller.items.where((e) => e.id == itemId);
            if (matches.isEmpty) return const SizedBox.shrink();
            final item = matches.first;

            return ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                _Photo(item: item),
                _BookmarkRow(
                  saved: item.isSaved,
                  onTap: () => controller.toggleSaved(item),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimens.homeScreenPadding,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (item.publishedAt != null)
                        Text(
                          NewsDates.full(item.publishedAt!),
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 15,
                          ),
                        ),
                      const SizedBox(height: 10),
                      Text(
                        item.title,
                        style: const TextStyle(
                          color: AppColors.homePrimary,
                          fontSize: 28,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 22),
                      Text(
                        item.body ?? item.text,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 18,
                          height: 1.25,
                        ),
                      ),
                      if (item.author != null) ...[
                        const SizedBox(height: 16),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            item.author!,
                            style: const TextStyle(
                              color: AppColors.homePrimary,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  final NewsItem item;

  const _Photo({required this.item});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: NewsDetailPage._imageHeight,
      width: double.infinity,
      child: SmartImage(asset: item.imageAsset, url: item.imageUrl),
    );
  }
}

class _BookmarkRow extends StatelessWidget {
  final bool saved;
  final VoidCallback onTap;

  const _BookmarkRow({required this.saved, required this.onTap});

  @override
  Widget build(BuildContext context) {
    const size = NewsDetailPage._buttonSize;

    return SizedBox(
      height: size / 2 + 10,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: 12,
            top: -size / 2,
            child: BookmarkButton(
              saved: saved,
              onTap: onTap,
              size: NewsDetailPage._buttonSize,
            ),
          ),
        ],
      ),
    );
  }
}
