import '../entities/financial_period.dart';
import '../entities/period_summary.dart';

/// Abstract store for financial periods. The Drift implementation
/// enforces every rule inside a single database transaction for resets.
abstract class PeriodRepository {
  /// The single active period, or null when no period exists yet.
  Future<FinancialPeriod?> getActivePeriod();

  /// All periods, newest first.
  Future<List<FinancialPeriod>> getAllPeriods();

  Future<FinancialPeriod?> getPeriodById(int id);

  /// The period whose date range contains [date], or null.
  Future<FinancialPeriod?> findPeriodForDate(DateTime date);

  /// Income, expenses and net movement of one period.
  Future<PeriodSummary> getSummary(int periodId);

  /// Summaries for all periods, newest first.
  Future<List<PeriodSummary>> getAllSummaries();

  /// The real, accumulated balance: the first period's opening balance
  /// plus the net movement of every transaction ever recorded. A reset
  /// never changes this number.
  Future<int> getTotalBalanceMinor();

  /// Creates the very first period. Fails when any period already
  /// exists. [openingBalanceMinor] is entered by the user (0 default)
  /// and must be >= 0.
  Future<FinancialPeriod> createFirstPeriod({
    required String name,
    required DateTime startDate,
    required int openingBalanceMinor,
    String? notes,
  });

  /// The manual reset, in one atomic step: closes the active period
  /// (end date, closing balance, closed timestamp) and opens the new
  /// one with opening balance = previous closing balance +
  /// [openingAdjustmentMinor]. No transaction is deleted or moved and
  /// no date is rewritten. Fails when there is no active period or
  /// when the new dates violate [PeriodRules].
  Future<FinancialPeriod> resetPeriod({
    required String name,
    required DateTime newStartDate,
    DateTime? newEndDate,
    int openingAdjustmentMinor,
    String? notes,
  });
}
