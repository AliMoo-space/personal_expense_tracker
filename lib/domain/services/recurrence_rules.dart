import '../../core/utils/app_dates.dart';
import '../entities/recurring_transaction.dart';

/// Pure rules of recurring transactions. No Flutter, no database.
///
/// Monthly and yearly steps are anchored to the day-of-month of the
/// start date and clamp to the last day of shorter months
/// (Jan 31 -> Feb 28 -> Mar 31), so a monthly rule never drifts to
/// the 28th and never skips a month.
abstract final class RecurrenceRules {
  /// The next due date after [date] for [frequency], anchored to
  /// [anchor] (the rule's start date) for monthly/yearly steps.
  static DateTime nextDueDate(
    DateTime date,
    RecurrenceFrequency frequency,
    DateTime anchor,
  ) {
    final day = AppDates.startOfDay(date);
    return switch (frequency) {
      RecurrenceFrequency.daily => day.add(const Duration(days: 1)),
      RecurrenceFrequency.weekly => day.add(const Duration(days: 7)),
      RecurrenceFrequency.monthly => _addMonths(day, 1, anchor.day),
      RecurrenceFrequency.yearly => _addMonths(day, 12, anchor.day),
    };
  }

  /// All due dates in [from, to] (both inclusive) for a rule that
  /// starts on [startDate] with [frequency]. Stops at [endDate]
  /// (inclusive) when set. Returns an empty list when [to] is
  /// before the start date. The first due date is the start date
  /// itself.
  static List<DateTime> dueDatesBetween({
    required DateTime startDate,
    required RecurrenceFrequency frequency,
    required DateTime from,
    required DateTime to,
    DateTime? endDate,
  }) {
    final start = AppDates.startOfDay(startDate);
    final fromDay = AppDates.startOfDay(from);
    final toDay = AppDates.startOfDay(to);
    final end = endDate == null ? null : AppDates.startOfDay(endDate);
    if (toDay.isBefore(start) || toDay.isBefore(fromDay)) {
      return <DateTime>[];
    }
    final result = <DateTime>[];
    var due = start;
    while (!due.isAfter(toDay) && (end == null || !due.isAfter(end))) {
      if (!due.isBefore(fromDay)) result.add(due);
      due = nextDueDate(due, frequency, start);
    }
    return result;
  }

  /// The next due date strictly after [from] (the first date that
  /// still has to be generated), or null when the rule ended.
  static DateTime? nextDueAfter({
    required DateTime startDate,
    required RecurrenceFrequency frequency,
    required DateTime from,
    DateTime? endDate,
  }) {
    final start = AppDates.startOfDay(startDate);
    final fromDay = AppDates.startOfDay(from);
    final end = endDate == null ? null : AppDates.startOfDay(endDate);
    if (end != null && !fromDay.isBefore(end)) return null;
    var due = start;
    while (!due.isAfter(fromDay)) {
      due = nextDueDate(due, frequency, start);
      if (end != null && due.isAfter(end)) return null;
    }
    return due;
  }

  static DateTime _addMonths(DateTime date, int months, int anchorDay) {
    final totalMonths = (date.year * 12 + (date.month - 1)) + months;
    final year = totalMonths ~/ 12;
    final month = totalMonths % 12 + 1;
    final lastDay = DateTime(year, month + 1, 0).day;
    final day = anchorDay > lastDay ? lastDay : anchorDay;
    return DateTime(year, month, day);
  }
}
