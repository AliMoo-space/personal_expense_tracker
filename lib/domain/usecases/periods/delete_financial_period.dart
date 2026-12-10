import '../../repositories/period_repository.dart';

/// Deletes a financial period. Only an empty period can be deleted:
/// the repository refuses when the period has any transaction, and
/// the period's budgets go with it (database cascade).
class DeleteFinancialPeriod {
  const DeleteFinancialPeriod(this._repository);

  final PeriodRepository _repository;

  Future<void> call(int periodId) => _repository.deletePeriod(periodId);
}
