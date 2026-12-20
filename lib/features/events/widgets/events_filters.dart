import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../models/event_topic.dart';
import '../models/events_filter.dart';

class EventsFilters extends StatelessWidget {
  final EventsFilter filter;
  final Future<void> Function() onDateTap;
  final Future<void> Function() onTimeTap;
  final Future<void> Function() onTopicTap;

  const EventsFilters({
    super.key,
    required this.filter,
    required this.onDateTap,
    required this.onTimeTap,
    required this.onTopicTap,
  });

  static const double _gap = 8;
  static const double _fontSize = 18;

  static String _two(int v) => v.toString().padLeft(2, '0');

  static String _dateLabel(DateTimeRange r) {
    String f(DateTime d) => '${_two(d.day)}.${_two(d.month)}';
    return r.start == r.end ? f(r.start) : '${f(r.start)}-${f(r.end)}';
  }

  @override
  Widget build(BuildContext context) {
    final topic = filter.topic;

    return Row(
      children: [
        Expanded(
          child: _FilterChip(
            label: filter.dates == null
                ? AppStrings.eventsFilterDate
                : _dateLabel(filter.dates!),
            active: filter.dates != null,
            onTap: onDateTap,
          ),
        ),
        const SizedBox(width: _gap),
        Expanded(
          child: _FilterChip(
            label: filter.hour == null
                ? AppStrings.eventsFilterTime
                : '${_two(filter.hour!)}:00',
            active: filter.hour != null,
            onTap: onTimeTap,
          ),
        ),
        const SizedBox(width: _gap),
        Expanded(
          child: _FilterChip(
            label: topic == null
                ? AppStrings.eventsFilterTopic
                : EventTopics.label(topic),
            active: topic != null,
            onTap: onTopicTap,
          ),
        ),
      ],
    );
  }
}

class _FilterChip extends StatefulWidget {
  final String label;
  final bool active;
  final Future<void> Function() onTap;

  const _FilterChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  State<_FilterChip> createState() => _FilterChipState();
}

class _FilterChipState extends State<_FilterChip> {
  static const _duration = Duration(milliseconds: 120);

  bool _open = false;

  Future<void> _handleTap() async {
    setState(() => _open = true);
    try {
      await widget.onTap();
    } finally {
      if (mounted) setState(() => _open = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppDimens.eventsFilterHeight / 2);
    final outlined = widget.active || _open;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _handleTap,
      child: AnimatedContainer(
        duration: _duration,
        curve: Curves.easeOut,
        height: AppDimens.eventsFilterHeight,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: outlined ? AppColors.chatBackground : AppColors.homePrimary,
          borderRadius: radius,
          border: Border.all(color: AppColors.homePrimary, width: 1.5),
        ),
        child: Text(
          widget.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: outlined ? AppColors.homePrimary : Colors.white,
            fontSize: EventsFilters._fontSize,
          ),
        ),
      ),
    );
  }
}
