class EventDates {
  static const _months = [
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

  static String range(DateTime start, DateTime end) {
    if (end.isBefore(start)) end = start;

    final sameYear = start.year == end.year;
    final sameMonth = sameYear && start.month == end.month;

    if (sameMonth && start.day == end.day) {
      return '${_d(start.day)} ${_months[start.month - 1]} ${start.year}';
    }
    if (sameMonth) {
      return '${_d(start.day)} - ${_d(end.day)} '
          '${_months[end.month - 1]} ${end.year}';
    }
    if (sameYear) {
      return '${_d(start.day)} ${_months[start.month - 1]} - '
          '${_d(end.day)} ${_months[end.month - 1]} ${end.year}';
    }
    return '${_d(start.day)} ${_months[start.month - 1]} ${start.year} - '
        '${_d(end.day)} ${_months[end.month - 1]} ${end.year}';
  }
}
