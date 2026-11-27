import 'package:intl/intl.dart';

class DateFormatters {
  DateFormatters._();

  static String monthYear(DateTime date) => DateFormat('MMMM yyyy').format(date);

  static String shortDayName(DateTime date) => DateFormat('E').format(date);

  static String dayNumber(DateTime date) => DateFormat('dd').format(date);

  static String fullDate(DateTime date) => DateFormat('MMM d, yyyy').format(date);

  static String isoDate(DateTime date) => DateFormat('yyyy-MM-dd').format(date);

  static String time12h(int hour, int minute) {
    final dt = DateTime(2000, 1, 1, hour, minute);
    return DateFormat('hh:mma').format(dt).toUpperCase();
  }

  static String clockHoursMinutes(int hour, int minute) {
    final dt = DateTime(2000, 1, 1, hour, minute);
    return DateFormat('hh:mm').format(dt);
  }

  static String clockPeriod(int hour) => hour >= 12 ? 'PM' : 'AM';

  static String dateTimeShort(DateTime date) =>
      DateFormat('MMM d, yyyy • hh:mm a').format(date);

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
