import 'package:material_ui/material_ui.dart';

import 'event.dart';
import 'event_topic.dart';

class EventsFilter {
  final DateTimeRange? dates;
  final int? hour;
  final String? topic;

  const EventsFilter({this.dates, this.hour, this.topic});

  bool get isEmpty => dates == null && hour == null && topic == null;

  static const _keep = Object();

  EventsFilter copyWith({
    Object? dates = _keep,
    Object? hour = _keep,
    Object? topic = _keep,
  }) => EventsFilter(
    dates: identical(dates, _keep) ? this.dates : dates as DateTimeRange?,
    hour: identical(hour, _keep) ? this.hour : hour as int?,
    topic: identical(topic, _keep) ? this.topic : topic as String?,
  );

  bool matches(Event e) {
    final range = dates;
    if (range != null) {
      final from = DateUtils.dateOnly(range.start);
      final to = DateUtils.dateOnly(range.end);
      final eStart = DateUtils.dateOnly(e.start);
      final eEnd = DateUtils.dateOnly(e.end);
      if (eStart.isAfter(to) || eEnd.isBefore(from)) return false;
    }
    if (hour != null && e.start.hour != hour) return false;
    if (topic != null && EventTopics.normalize(e.category) != topic) {
      return false;
    }
    return true;
  }
}
