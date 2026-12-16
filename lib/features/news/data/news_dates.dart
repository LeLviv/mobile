import '../../../core/utils/uk_dates.dart';

class NewsDates {
  static String full(DateTime d) =>
      '${d.day} ${UkDates.monthName(d.month)} ${d.year}, '
      '${UkDates.twoDigits(d.hour)}:${UkDates.twoDigits(d.minute)}';
}
