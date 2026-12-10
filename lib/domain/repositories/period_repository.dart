import '../../core/errors/failures.dart';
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

  /// Deletes a period that has no transactions. Its budgets are
  /// deleted with it (database cascade) because they are meaningless
  /// without the period. Fails with [ValidationFailure]
  /// `period_has_transactions` when the period has any transaction:
  /// transactions are never deleted as part of deleting a period.
  /// Fails with [NotFoundFailure] `period_not_found` when the period
  /// does not exist. Deleting the active period leaves the app with
  /// no active period; the next period's stored opening balance
  /// still carries the money forward, so the total balance only
  /// drops by the deleted period's own opening when it was the only
  /// period left.
  Future<void> deletePeriod(int id);

  /// Renames a period. Only the name ever changes: dates, balances
  /// and status are never edited, because they are derived from the
  /// period's transactions and the reset chain. Fails with
  /// [ValidationFailure] `period_name_required` when the name is
  /// empty, and with [NotFoundFailure] `period_not_found` when the
  /// period does not exist.
  Future<FinancialPeriod> renamePeriod({
    required int id,
    required String name,
  });
}
