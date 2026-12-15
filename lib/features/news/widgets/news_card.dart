import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../models/news_item.dart';

class NewsCard extends StatelessWidget {
  final NewsItem item;
  final VoidCallback onSaveTap;
  final VoidCallback? onTap;

  const NewsCard({
    super.key,
    required this.item,
    required this.onSaveTap,
    this.onTap,
  });

  static const double _textInset = 12;
  static const double _imageFraction = 0.36;
  static const double _minHeight = 125;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppDimens.newsCardRadius);

    return Material(
      color: AppColors.homeCard,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final imageWidth = constraints.maxWidth * _imageFraction;

            return ConstrainedBox(
              constraints: const BoxConstraints(minHeight: _minHeight),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: imageWidth,
                      child: _Photo(item: item, onSaveTap: onSaveTap),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(_textInset),
                        child: _Info(item: item),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Info extends StatelessWidget {
  final NewsItem item;

  const _Info({required this.item});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.title,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 20,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          item.text,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 12,
            height: 1.2,
          ),
        ),
      ],
    );
  }
}

class _Photo extends StatelessWidget {
  final NewsItem item;
  final VoidCallback onSaveTap;

  const _Photo({required this.item, required this.onSaveTap});

  static const double _buttonSize = 44;
  static const double _iconWidth = 17;
  static const double _iconHeight = 22;

  @override
  Widget build(BuildContext context) {
    const placeholder = ColoredBox(color: AppColors.hint);

    final Widget image;
    if (item.imageAsset != null) {
      image = Image.asset(
        item.imageAsset!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => placeholder,
      );
    } else if (item.imageUrl != null) {
      image = Image.network(
        item.imageUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => placeholder,
        loadingBuilder: (_, child, progress) =>
            progress == null ? child : placeholder,
      );
    } else {
      image = placeholder;
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        image,
        Positioned(
          right: 8,
          bottom: 8,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onSaveTap,
            child: Container(
              width: _buttonSize,
              height: _buttonSize,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.homePrimary,
                shape: BoxShape.circle,
              ),
              child: SvgPicture.asset(
                item.isSaved ? AppAssets.bookmarkFilled : AppAssets.bookmark,
                width: _iconWidth,
                height: _iconHeight,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
