import '../../entities/financial_period.dart';
import '../../repositories/period_repository.dart';

/// Renames a financial period. Only the name ever changes: dates,
/// balances and status are never edited, because they are derived
/// from the period's transactions and the reset chain.
class RenameFinancialPeriod {
  const RenameFinancialPeriod(this._repository);

  final PeriodRepository _repository;

  Future<FinancialPeriod> call({
    required int periodId,
    required String name,
  }) => _repository.renamePeriod(id: periodId, name: name.trim());
}
