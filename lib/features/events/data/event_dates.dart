import '../../../core/utils/uk_dates.dart';

class EventDates {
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
}
