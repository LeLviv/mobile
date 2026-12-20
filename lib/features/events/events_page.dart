import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_strings.dart';
import '../../core/localization/locale_controller.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/widgets/feed_page.dart';
import 'controller/events_controller.dart';
import 'data/events_repository.dart';
import 'data/events_repository_factory.dart';
import 'event_detail_page.dart';
import 'models/event.dart';
import 'models/event_topic.dart';
import 'widgets/event_card.dart';
import 'widgets/events_filters.dart';
import 'widgets/events_search_field.dart';
import 'widgets/filter_dialogs.dart';

class EventsPage extends StatefulWidget {
  final EventsRepository? repository;

  const EventsPage({super.key, this.repository});

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  late final EventsController _controller;

  @override
  void initState() {
    super.initState();
    _controller = EventsController(
      widget.repository ?? createEventsRepository(),
    )..load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDateRangeDialog(
      context,
      initial: _controller.filter.dates,
      firstDate: now,
      lastDate: DateTime(now.year + 2),
    );
    if (picked == null) return;
    _controller.setFilter(_controller.filter.copyWith(dates: picked.value));
  }

  Future<void> _pickTime() async {
    final picked = await showHourDialog(
      context,
      title: AppStrings.eventsFilterTime,
      selected: _controller.filter.hour,
    );
    if (picked == null) return;
    _controller.setFilter(_controller.filter.copyWith(hour: picked.value));
  }

  Future<void> _pickTopic() async {
    final picked = await showOptionsDialog<String>(
      context,
      title: AppStrings.eventsFilterTopic,
      options: {for (final t in _controller.topics) t: EventTopics.label(t)},
      selected: _controller.filter.topic,
    );
    if (picked == null) return;
    _controller.setFilter(_controller.filter.copyWith(topic: picked.value));
  }

  void _openEvent(String id) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EventDetailPage(controller: _controller, eventId: id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FeedPage<Event>(
      listenable: Listenable.merge([_controller, LocaleController.instance]),
      onRefresh: _controller.load,
      headerBuilder: (_) => [
        EventsSearchField(onChanged: _controller.setQuery),
        const SizedBox(height: 14),
        EventsFilters(
          filter: _controller.filter,
          onDateTap: _pickDate,
          onTimeTap: _pickTime,
          onTopicTap: _pickTopic,
        ),
        const SizedBox(height: 18),
      ],
      isLoading: () => _controller.isLoading,
      hasError: () => _controller.hasError,
      errorText: AppStrings.eventsLoadError,
      emptyText: AppStrings.eventsEmpty,
      items: () => _controller.events,
      itemGap: AppDimens.eventsCardGap,
      itemBuilder: (context, event) => EventCard(
        event: event,
        onSaveTap: () => _controller.toggleSaved(event),
        onTap: () => _openEvent(event.id),
      ),
    );
  }
}
