import 'package:material_ui/material_ui.dart';

import 'event.dart';

class EventsFilter {
  final DateTimeRange? dates;
  final int? hour;

  const EventsFilter({this.dates, this.hour});

  bool get isEmpty => dates == null && hour == null;

  EventsFilter copyWith({Object? dates = _keep, Object? hour = _keep}) =>
      EventsFilter(
        dates: identical(dates, _keep) ? this.dates : dates as DateTimeRange?,
        hour: identical(hour, _keep) ? this.hour : hour as int?,
      );

  static const _keep = Object();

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
    return true;
  }
}
