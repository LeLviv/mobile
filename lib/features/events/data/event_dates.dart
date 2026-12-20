import '../../../core/utils/uk_dates.dart';

class EventDates {
  static String time(DateTime d) =>
      '${UkDates.twoDigits(d.hour)}:${UkDates.twoDigits(d.minute)}';

  static String range(DateTime start, DateTime end) {
    if (end.isBefore(start)) end = start;

    final sameYear = start.year == end.year;
    final sameMonth = sameYear && start.month == end.month;

    if (sameMonth && start.day == end.day) {
      return '${UkDates.twoDigits(start.day)} ${UkDates.monthName(start.month)} ${start.year}';
    }
    if (sameMonth) {
      return '${UkDates.twoDigits(start.day)} - ${UkDates.twoDigits(end.day)} '
          '${UkDates.monthName(end.month)} ${end.year}';
    }
    if (sameYear) {
      return '${UkDates.twoDigits(start.day)} ${UkDates.monthName(start.month)} - '
          '${UkDates.twoDigits(end.day)} ${UkDates.monthName(end.month)} ${end.year}';
    }
    return '${UkDates.twoDigits(start.day)} ${UkDates.monthName(start.month)} ${start.year} - '
        '${UkDates.twoDigits(end.day)} ${UkDates.monthName(end.month)} ${end.year}';
  }

  static String rangeWithTime(DateTime start, DateTime end) {
    final date = range(start, end);
    if (end.isBefore(start)) end = start;
    final sameDay =
        start.year == end.year &&
        start.month == end.month &&
        start.day == end.day;
    final startTime = time(start);
    final timeLabel = sameDay && end.isAfter(start)
        ? '$startTime - ${time(end)}'
        : startTime;
    return '$date • $timeLabel';
  }
}
