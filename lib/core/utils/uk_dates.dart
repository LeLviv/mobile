abstract final class UkDates {
  static const monthsGenitive = [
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

  static String twoDigits(int value) => value.toString().padLeft(2, '0');

  static String monthName(int month) => monthsGenitive[month - 1];
}
