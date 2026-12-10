import 'package:intl/intl.dart';

import 'digits.dart';

/// Date helpers. All dates are handled as local calendar dates; the
/// database stores them as [DateTime] values (Drift stores them as epoch).
abstract final class AppDates {
  static DateTime startOfDay(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static DateTime endOfDay(DateTime date) =>
      DateTime(date.year, date.month, date.day, 23, 59, 59, 999);

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Formats [date] with [format] for display, normalizing the
  /// result to Western digits (see [Digits.formatDate]). This is the
  /// single entry point for every displayed date in the app: month
  /// and day names stay in the format's locale, only the digits
  /// become Western (0-9).
  static String format(DateFormat format, DateTime date) =>
      Digits.formatDate(format, date);

  /// Whole days from [from] to [to] (negative when [to] is before [from]).
  /// Computed via UTC calendar dates so local DST transitions never cause
  /// off-by-one day errors.
  static int daysBetween(DateTime from, DateTime to) =>
      DateTime.utc(to.year, to.month, to.day)
          .difference(DateTime.utc(from.year, from.month, from.day))
          .inDays;

  /// Adds [days] calendar days to [date] at local start of day without
  /// DST drift.
  static DateTime addDays(DateTime date, int days) =>
      DateTime(date.year, date.month, date.day + days);

  /// Adds [months] calendar months to [date] at local start of day, clamping
  /// the day of month when the target month has fewer days (e.g. Jan 31 + 1
  /// month -> Feb 28/29).
  static DateTime addMonthsClamped(DateTime date, int months) {
    final totalMonths = (date.year * 12) + (date.month - 1) + months;
    final targetYear = totalMonths ~/ 12;
    final targetMonth = (totalMonths % 12) + 1;
    final lastDayOfTargetMonth = DateTime(targetYear, targetMonth + 1, 0).day;
    final targetDay = date.day <= lastDayOfTargetMonth
        ? date.day
        : lastDayOfTargetMonth;
    return DateTime(targetYear, targetMonth, targetDay);
  }
}
