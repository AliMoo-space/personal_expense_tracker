import '../../../core/utils/app_dates.dart';
import '../../entities/financial_period.dart';
import '../../repositories/period_repository.dart';
import '../../services/period_rules.dart';

/// Creates the very first financial period with its configured start date,
/// optional scheduled end date, and opening balance (defaulting to 0).
class StartFirstPeriod {
  const StartFirstPeriod(this._repository);

  final PeriodRepository _repository;

  Future<FinancialPeriod> call({
    String? name,
    required DateTime startDate,
    DateTime? endDate,
    int budgetMinor = 0,
    int openingBalanceMinor = 0,
    String? notes,
  }) async {
    PeriodRules.validateBudgetMinor(budgetMinor);
    PeriodRules.validateOpeningBalanceMinor(openingBalanceMinor);
    final trimmedName = (name ?? '').trim();
    return _repository.createFirstPeriod(
      name: trimmedName.isEmpty
          ? PeriodRules.defaultNameFor(startDate)
          : trimmedName,
      startDate: AppDates.startOfDay(startDate),
      endDate: endDate == null ? null : AppDates.startOfDay(endDate),
      budgetMinor: budgetMinor,
      openingBalanceMinor: openingBalanceMinor,
      notes: (notes ?? '').trim().isEmpty ? null : notes!.trim(),
    );
  }
}
