import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';

import '../../core/utils/app_dates.dart';
import '../../core/utils/digits.dart';
import '../entities/period_summary.dart';
import '../entities/transaction.dart';

/// The granularity of the statistics time series.
enum TimeGranularity { daily, weekly, monthly, yearly }

/// Income and expenses of one time bucket, for the statistics chart.
class TimeBucket extends Equatable {
  const TimeBucket({
    required this.label,
    required this.start,
    required this.end,
    required this.incomeMinor,
    required this.expenseMinor,
  });

  /// Short label, e.g. `5`, `5/1`, `Jan`, `2026`.
  final String label;

  /// Inclusive bucket bounds (start of day).
  final DateTime start;
  final DateTime end;
  final int incomeMinor;
  final int expenseMinor;

  @override
  List<Object?> get props => <Object?>[
    label,
    start,
    end,
    incomeMinor,
    expenseMinor,
  ];
}

/// How a period compares with the previous one. Deltas are
/// current minus previous; a change ratio is null when the previous
/// value was 0 (no meaningful percentage exists).
class PeriodComparison extends Equatable {
  const PeriodComparison({required this.current, required this.previous});

  final PeriodSummary current;
  final PeriodSummary previous;

  int get incomeDeltaMinor =>
      current.totalIncomeMinor - previous.totalIncomeMinor;
  int get expenseDeltaMinor =>
      current.totalExpenseMinor - previous.totalExpenseMinor;
  int get netDeltaMinor => current.netMinor - previous.netMinor;

  double? get incomeChangeRatio => _changeRatio(
    current.totalIncomeMinor,
    previous.totalIncomeMinor,
  );
  double? get expenseChangeRatio => _changeRatio(
    current.totalExpenseMinor,
    previous.totalExpenseMinor,
  );

  static double? _changeRatio(int currentValue, int previousValue) {
    if (previousValue == 0) return null;
    return (currentValue - previousValue) / previousValue;
  }

  @override
  List<Object?> get props => <Object?>[current, previous];
}

/// Pure statistics computations over transaction lists. No Flutter,
/// no database, so every function here is unit-tested directly.
abstract final class FinanceStatistics {
  /// Buckets the transactions of [start]..[end] (inclusive) by
  /// [granularity]. Buckets with no transactions are included with
  /// zero totals so the chart spans the whole range. Returns an empty
  /// list when the end is before the start.
  static List<TimeBucket> bucketTransactions({
    required List<Transaction> transactions,
    required DateTime start,
    required DateTime end,
    required TimeGranularity granularity,
    required String locale,
  }) {
    final firstDay = AppDates.startOfDay(start);
    final lastDay = AppDates.startOfDay(end);
    if (lastDay.isBefore(firstDay)) return <TimeBucket>[];
    final bounds = _bucketBounds(
      first: firstDay,
      last: lastDay,
      granularity: granularity,
    );
    final spansYears =
        bounds.any((b) => b.start.year != firstDay.year) ||
        lastDay.year != firstDay.year;
    return bounds
        .map((bound) {
          var income = 0;
          var expense = 0;
          for (final t in transactions) {
            final day = AppDates.startOfDay(t.date);
            if (day.isBefore(bound.start) || day.isAfter(bound.end)) {
              continue;
            }
            if (t.type == TransactionType.income) {
              income += t.amountMinor;
            } else if (t.type == TransactionType.expense) {
              expense += t.amountMinor;
            }
          }
          return TimeBucket(
            label: _labelFor(
              bound.start,
              granularity,
              locale,
              spansYears,
            ),
            start: bound.start,
            end: bound.end,
            incomeMinor: income,
            expenseMinor: expense,
          );
        })
        .toList();
  }

  /// Average daily spending (minor units per day) over
  /// [start]..[end] inclusive. 0 when the range is empty.
  static double averageDailyExpense({
    required List<Transaction> transactions,
    required DateTime start,
    required DateTime end,
  }) {
    final firstDay = AppDates.startOfDay(start);
    final lastDay = AppDates.startOfDay(end);
    final days = AppDates.daysBetween(firstDay, lastDay) + 1;
    if (days <= 0) return 0;
    var total = 0;
    for (final t in transactions) {
      if (t.type != TransactionType.expense) continue;
      final day = AppDates.startOfDay(t.date);
      if (day.isBefore(firstDay) || day.isAfter(lastDay)) continue;
      total += t.amountMinor;
    }
    return total / days;
  }

  /// Builds the comparison of [current] with [previous], or null
  /// when there is no previous period.
  static PeriodComparison? comparePeriods({
    required PeriodSummary current,
    PeriodSummary? previous,
  }) => previous == null
      ? null
      : PeriodComparison(current: current, previous: previous);

  /// Compares [current] with the period that precedes it in
  /// [summaries] (newest first). Returns null when [current] is the
  /// oldest period or is not in the list.
  static PeriodComparison? compareWithPrevious({
    required PeriodSummary current,
    required List<PeriodSummary> summaries,
  }) {
    final index = summaries.indexWhere(
      (s) => s.period.id == current.period.id,
    );
    if (index < 0 || index + 1 >= summaries.length) return null;
    return PeriodComparison(
      current: current,
      previous: summaries[index + 1],
    );
  }

  static List<({DateTime start, DateTime end})> _bucketBounds({
    required DateTime first,
    required DateTime last,
    required TimeGranularity granularity,
  }) {
    switch (granularity) {
      case TimeGranularity.daily:
        final days = AppDates.daysBetween(first, last) + 1;
        return <({DateTime start, DateTime end})>[
          for (var i = 0; i < days; i++)
            (
              start: AppDates.addDays(first, i),
              end: AppDates.addDays(first, i),
            ),
        ];
      case TimeGranularity.weekly:
        final bounds = <({DateTime start, DateTime end})>[];
        var cursor = first;
        while (!cursor.isAfter(last)) {
          final end = AppDates.addDays(cursor, 6);
          bounds.add((
            start: cursor,
            end: end.isAfter(last) ? last : end,
          ));
          cursor = AppDates.addDays(end, 1);
        }
        return bounds;
      case TimeGranularity.monthly:
        final bounds = <({DateTime start, DateTime end})>[];
        var cursor = DateTime(first.year, first.month, 1);
        while (!cursor.isAfter(last)) {
          final monthEnd = AppDates.addDays(
            DateTime(cursor.year, cursor.month + 1, 1),
            -1,
          );
          bounds.add((
            start: cursor.isBefore(first) ? first : cursor,
            end: monthEnd.isAfter(last) ? last : monthEnd,
          ));
          cursor = DateTime(cursor.year, cursor.month + 1, 1);
        }
        return bounds;
      case TimeGranularity.yearly:
        final bounds = <({DateTime start, DateTime end})>[];
        var cursor = DateTime(first.year, 1, 1);
        while (!cursor.isAfter(last)) {
          final yearEnd = DateTime(cursor.year, 12, 31);
          bounds.add((
            start: cursor.isBefore(first) ? first : cursor,
            end: yearEnd.isAfter(last) ? last : yearEnd,
          ));
          cursor = DateTime(cursor.year + 1, 1, 1);
        }
        return bounds;
    }
  }

  static String _labelFor(
    DateTime bucketStart,
    TimeGranularity granularity,
    String locale,
    bool spansYears,
  ) {
    switch (granularity) {
      case TimeGranularity.daily:
        return '${bucketStart.day}';
      case TimeGranularity.weekly:
        return '${bucketStart.day}/${bucketStart.month}';
      case TimeGranularity.monthly:
        // Labels are normalized to Western digits via Digits: with an
        // Arabic locale the `yy` year would otherwise render in
        // Eastern Arabic digits.
        return spansYears
            ? Digits.formatDate(DateFormat('MMM yy', locale), bucketStart)
            : Digits.formatDate(DateFormat('MMM', locale), bucketStart);
      case TimeGranularity.yearly:
        return '${bucketStart.year}';
    }
  }
}
