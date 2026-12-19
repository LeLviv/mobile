import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/detail_layout.dart';
import '../../core/widgets/smart_image.dart';
import 'controller/events_controller.dart';
import 'data/event_dates.dart';

class EventDetailPage extends StatelessWidget {
  final EventsController controller;
  final String eventId;

  const EventDetailPage({
    super.key,
    required this.controller,
    required this.eventId,
  });

  String _formatPrice(num price) {
    if (price <= 0) return AppStrings.eventsFree;
    final amount = price % 1 == 0
        ? price.toInt().toString()
        : price.toStringAsFixed(2);
    return '$amount ${AppStrings.eventsCurrency}';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final matches = controller.allEvents.where((e) => e.id == eventId);
        if (matches.isEmpty) return const DetailEmpty();
        final event = matches.first;

        return DetailLayout(
          image: SmartImage(url: event.imageUrl),
          imageAspectRatio: 0.7,
          saved: event.isSaved,
          onSaveTap: () => controller.toggleSaved(event),
          date: EventDates.rangeWithTime(event.start, event.end),
          title: event.title.toUpperCase(),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SvgPicture.asset(
                    AppAssets.navTransport,
                    width: 28,
                    height: 32,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      event.venue,
                      style: const TextStyle(color: Colors.black, fontSize: 17),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const SizedBox(
                    width: 28,
                    child: Icon(
                      Icons.confirmation_number_outlined,
                      color: AppColors.homePrimary,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _formatPrice(event.price),
                      style: const TextStyle(color: Colors.black, fontSize: 17),
                    ),
                  ),
                ],
              ),
            ],
          ),
          body: event.description,
        );
      },
    );
  }
}
