import '../entities/budget.dart';
import '../entities/budget_progress.dart';

/// Abstract store for budgets. Budgets belong to a financial period,
/// never to a calendar month. There is at most one budget per
/// (period, category) — and at most one overall budget per period.
/// Setting a budget that already exists replaces its limit.
abstract class BudgetRepository {
  /// Budgets of one period: overall first, then by category id.
  Future<List<Budget>> getBudgetsForPeriod(int periodId);

  /// All budgets of all periods, newest period first.
  Future<List<Budget>> getAllBudgets();

  /// Creates a budget or replaces the limit of the existing budget
  /// for the same period and category (null category = overall).
  /// Fails with [ValidationFailure] when the limit is not positive
  /// or when the period does not exist.
  Future<Budget> setBudget({
    required int periodId,
    int? categoryId,
    required int limitMinor,
  });

  /// Deletes a budget. Fails with [NotFoundFailure] when it does not
  /// exist.
  Future<void> deleteBudget(int id);

  /// Budgets of one period together with what was spent against
  /// each of them. Overall first, then highest usage first.
  Future<List<BudgetProgress>> getBudgetProgress(int periodId);
}
