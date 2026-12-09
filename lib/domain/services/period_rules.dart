import '../../core/errors/failures.dart';
import '../../core/utils/app_dates.dart';
import '../entities/financial_period.dart';

/// Pure rules of the financial-period system. No Flutter, no database.
///
/// Every rule here is unit-tested; the repository and use cases only
/// call these rules, they never re-implement them.
abstract final class PeriodRules {
  /// The period a [date] belongs to: the period whose
  /// [startDate, endDate] range contains the date (calendar days,
  /// both ends inclusive). An open period has no end, so it contains
  /// every date from its start onwards. Returns null when no period
  /// covers the date (e.g. before the first period started).
  static FinancialPeriod? resolvePeriodForDate(
    DateTime date,
    List<FinancialPeriod> periods,
  ) {
    final day = AppDates.startOfDay(date);
    for (final period in periods) {
      final start = AppDates.startOfDay(period.startDate);
      final end = period.endDate == null
          ? null
          : AppDates.startOfDay(period.endDate!);
      if (!day.isBefore(start) && (end == null || !day.isAfter(end))) {
        return period;
      }
    }
    return null;
  }

  /// Two date ranges overlap when they share at least one calendar day.
  /// A null end date means "open-ended".
  static bool rangesOverlap(
    DateTime startA,
    DateTime? endA,
    DateTime startB,
    DateTime? endB,
  ) {
    final aStart = AppDates.startOfDay(startA);
    final bStart = AppDates.startOfDay(startB);
    final aEnd = endA == null ? null : AppDates.startOfDay(endA);
    final bEnd = endB == null ? null : AppDates.startOfDay(endB);
    if (aEnd != null && aEnd.isBefore(bStart)) return false;
    if (bEnd != null && bEnd.isBefore(aStart)) return false;
    return true;
  }

  /// Validates the dates of a new period against the periods that
  /// already exist. Throws [ValidationFailure] on any violation:
  /// end before start, or overlap with an existing period.
  static void validateNewPeriodDates({
    required DateTime startDate,
    required DateTime? endDate,
    required List<FinancialPeriod> existingPeriods,
  }) {
    final start = AppDates.startOfDay(startDate);
    if (endDate != null &&
        AppDates.startOfDay(endDate).isBefore(start)) {
      throw const ValidationFailure('period_end_before_start');
    }
    for (final existing in existingPeriods) {
      if (rangesOverlap(
        start,
        endDate,
        existing.startDate,
        existing.endDate,
      )) {
        throw const ValidationFailure('period_overlaps_existing');
      }
    }
  }

  /// Validates a reset: the new period must start strictly after the
  /// active period. When the active period has an explicit end date,
  /// the new start must be after that end date; when it has none, the
  /// new start must be after its start date (the old period is then
  /// auto-closed the day before the new start).
  static void validateResetStartDate({
    required DateTime newStartDate,
    required FinancialPeriod activePeriod,
  }) {
    final start = AppDates.startOfDay(newStartDate);
    final activeStart = AppDates.startOfDay(activePeriod.startDate);
    if (activePeriod.endDate != null) {
      if (!start.isAfter(AppDates.startOfDay(activePeriod.endDate!))) {
        throw const ValidationFailure(
          'period_new_start_before_previous_end',
        );
      }
    } else if (!start.isAfter(activeStart)) {
      throw const ValidationFailure(
        'period_new_start_before_previous_end',
      );
    }
  }

  /// The end date the active period gets when it is closed by a reset:
  /// its explicit end date when set, otherwise the day before the new
  /// period starts.
  static DateTime closingEndDateFor({
    required FinancialPeriod activePeriod,
    required DateTime newStartDate,
  }) {
    if (activePeriod.endDate != null) {
      return AppDates.startOfDay(activePeriod.endDate!);
    }
    return AppDates.startOfDay(newStartDate).subtract(
      const Duration(days: 1),
    );
  }

  /// Closing balance of a period: opening balance + net movement.
  static int closingBalance({
    required int openingBalanceMinor,
    required int totalIncomeMinor,
    required int totalExpenseMinor,
  }) => openingBalanceMinor + totalIncomeMinor - totalExpenseMinor;

  /// Opening balance of a new period after a reset: the previous
  /// period's closing balance plus any documented opening adjustment
  /// (which may be negative, e.g. a correction).
  static int openingBalanceAfterReset({
    required int previousClosingBalanceMinor,
    required int openingAdjustmentMinor,
  }) => previousClosingBalanceMinor + openingAdjustmentMinor;

  /// Default display name for a period when the user leaves the name
  /// empty: the start date, e.g. `2026-01-05`. Locale-independent so
  /// the stored name never depends on the display language.
  static String defaultNameFor(DateTime startDate) {
    final day = AppDates.startOfDay(startDate);
    final month = day.month.toString().padLeft(2, '0');
    final date = day.day.toString().padLeft(2, '0');
    return '${day.year}-$month-$date';
  }
}
