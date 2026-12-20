import '../../../core/utils/uk_dates.dart';
import '../../../core/localization/locale_controller.dart';

class EventDates {
  static String time(DateTime d) =>
      '${UkDates.twoDigits(d.hour)}:${UkDates.twoDigits(d.minute)}';

  static List<String> get _months => LocaleController.instance.isEnglish
      ? const [
          'january',
          'february',
          'march',
          'april',
          'may',
          'june',
          'july',
          'august',
          'september',
          'october',
          'november',
          'december',
        ]
      : const [
          'січня',
          'лютого',
          'березня',
          'квітня',
          'травня',
          'червня',
          'липня',
          'серпня',
          'вересня',
          'жовтня',
          'листопада',
          'грудня',
        ];

  static String _d(int day) => day.toString().padLeft(2, '0');

  static String _date(DateTime date) =>
      '${_d(date.day)} ${_months[date.month - 1]}';

  static String range(DateTime start, DateTime end) {
    if (end.isBefore(start)) end = start;

    final sameYear = start.year == end.year;
    final sameMonth = sameYear && start.month == end.month;

    if (sameMonth && start.day == end.day) {
      return '${_date(start)} ${start.year}';
    }

    if (sameMonth) {
      return '${_d(start.day)} - ${_date(end)} ${end.year}';
    }

    if (sameYear) {
      return '${_date(start)} - ${_date(end)} ${end.year}';
    }

    return '${_date(start)} ${start.year} - '
        '${_date(end)} ${end.year}';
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
