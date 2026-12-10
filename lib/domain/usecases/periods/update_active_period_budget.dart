import '../../entities/financial_period.dart';
import '../../repositories/period_repository.dart';

/// Updates the active financial period's monthly budget/salary independently.
///
/// Archived/closed periods cannot be modified, and changing the active
/// period's budget does not alter the saved default monthly salary setting.
class UpdateActivePeriodBudget {
  const UpdateActivePeriodBudget(this._repository);

  final PeriodRepository _repository;

  Future<FinancialPeriod> call({
    required int periodId,
    required int budgetMinor,
  }) => _repository.updatePeriodBudget(
    id: periodId,
    budgetMinor: budgetMinor,
  );
}
