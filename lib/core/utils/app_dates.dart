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
  static int daysBetween(DateTime from, DateTime to) =>
      startOfDay(to).difference(startOfDay(from)).inDays;
}
