import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_routes.dart';
import '../../core/constants/app_strings.dart';
import '../../core/profile/profile_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../home/widgets/home_header.dart';
import 'controller/events_controller.dart';
import 'data/events_repository.dart';
import 'data/events_repository_factory.dart';
import 'models/events_filter.dart';
import 'widgets/event_card.dart';
import 'widgets/events_filters.dart';
import 'widgets/events_search_field.dart';
import 'widgets/filter_sheets.dart';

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
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 2),
      initialDateRange: _controller.filter.dates,
    );
    if (range == null) return;
    _controller.setFilter(_controller.filter.copyWith(dates: range));
  }

  Future<void> _pickTime() async {
    final picked = await showOptionsSheet<TimeSlot>(
      context,
      title: AppStrings.eventsFilterTime,
      options: {for (final t in TimeSlot.values) t: t.label},
      selected: _controller.filter.time,
    );
    if (picked == null) return;
    _controller.setFilter(_controller.filter.copyWith(time: picked.value));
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
              EventsSearchField(onChanged: _controller.setQuery),
              const SizedBox(height: 14),
              EventsFilters(
                filter: _controller.filter,
                onDateTap: _pickDate,
                onTimeTap: _pickTime,
              ),
              const SizedBox(height: 18),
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
            child: Text(
              AppStrings.eventsLoadError,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ];
    }

    final events = _controller.events;
    if (events.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.only(top: 40),
          child: Text(AppStrings.eventsEmpty, textAlign: TextAlign.center),
        ),
      ];
    }

    return [
      for (final event in events) ...[
        EventCard(
          event: event,
          onSaveTap: () => _controller.toggleSaved(event),
        ),
        const SizedBox(height: AppDimens.eventsCardGap),
      ],
    ];
  }
}
