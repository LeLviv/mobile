import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_assets.dart';
import '../../core/widgets/detail_layout.dart';
import '../../core/widgets/smart_image.dart';
import 'controller/events_controller.dart';

class EventDetailPage extends StatelessWidget {
  final EventsController controller;
  final String eventId;

  const EventDetailPage({
    super.key,
    required this.controller,
    required this.eventId,
  });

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
          date: event.dateRange,
          title: event.title.toUpperCase(),
          subtitle: Row(
            children: [
              SvgPicture.asset(AppAssets.navTransport, width: 28, height: 32),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  event.venue,
                  style: const TextStyle(color: Colors.black, fontSize: 17),
                ),
              ),
            ],
          ),
          body: event.description,
        );
      },
    );
  }
}
