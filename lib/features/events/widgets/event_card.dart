import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../models/event.dart';

class EventCard extends StatelessWidget {
  final Event event;
  final VoidCallback onSaveTap;
  final VoidCallback? onTap;

  const EventCard({
    super.key,
    required this.event,
    required this.onSaveTap,
    this.onTap,
  });

  static const double _inset = 0;
  static const double _posterFraction = 0.40;
  static const double _imageRadius = 22;
  static const double _minHeight = 210;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppDimens.eventsCardRadius);

    return Material(
      color: AppColors.homeCard,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final posterWidth = constraints.maxWidth * _posterFraction;

            return Padding(
              padding: const EdgeInsets.all(_inset),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: _minHeight),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        width: posterWidth,
                        child: _Poster(
                          imageUrl: event.imageUrl,
                          saved: event.isSaved,
                          onSaveTap: onSaveTap,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(child: _Info(event: event)),
                    ],
                  ),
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
  final Event event;

  const _Info({required this.event});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          event.dateRange,
          style: const TextStyle(color: AppColors.homePrimary, fontSize: 14),
        ),
        Text(
          event.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 24,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          event.venue,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.homePrimary,
            fontSize: 14,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          event.description,
          maxLines: 5,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 13,
            height: 1.2,
          ),
        ),
      ],
    );
  }
}

class _Poster extends StatelessWidget {
  final String? imageUrl;
  final bool saved;
  final VoidCallback onSaveTap;

  const _Poster({
    required this.imageUrl,
    required this.saved,
    required this.onSaveTap,
  });

  static const double _buttonSize = 44;
  static const double _iconWidth = 17;
  static const double _iconHeight = 22;

  @override
  Widget build(BuildContext context) {
    const placeholder = ColoredBox(color: AppColors.hint);

    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.horizontal(
            left: Radius.circular(EventCard._imageRadius),
          ),
          child: imageUrl == null
              ? placeholder
              : Image.network(
                  imageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => placeholder,
                  loadingBuilder: (_, child, progress) =>
                      progress == null ? child : placeholder,
                ),
        ),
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
                saved ? AppAssets.bookmarkFilled : AppAssets.bookmark,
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
