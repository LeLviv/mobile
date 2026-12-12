import 'package:material_ui/material_ui.dart';

import 'event.dart';

enum TimeSlot {
  morning('до 12:00'),
  day('12:00 - 17:00'),
  evening('після 17:00');

  final String label;
  const TimeSlot(this.label);

  bool matches(int hour) => switch (this) {
    TimeSlot.morning => hour < 12,
    TimeSlot.day => hour >= 12 && hour < 17,
    TimeSlot.evening => hour >= 17,
  };
}

class EventsFilter {
  final DateTimeRange? dates;
  final TimeSlot? time;

  const EventsFilter({this.dates, this.time});

  bool get isEmpty => dates == null && time == null;

  EventsFilter copyWith({Object? dates = _keep, Object? time = _keep}) =>
      EventsFilter(
        dates: identical(dates, _keep) ? this.dates : dates as DateTimeRange?,
        time: identical(time, _keep) ? this.time : time as TimeSlot?,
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
    if (time != null && !time!.matches(e.start.hour)) return false;
    return true;
  }
}
