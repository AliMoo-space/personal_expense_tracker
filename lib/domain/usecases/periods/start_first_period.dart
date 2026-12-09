import '../../../core/errors/failures.dart';
import '../../../core/utils/app_dates.dart';
import '../../entities/financial_period.dart';
import '../../repositories/period_repository.dart';
import '../../services/period_rules.dart';

/// Creates the very first financial period. The opening balance is
/// entered by the user (0 when left empty) and is the seed of the real,
/// accumulated balance.
class StartFirstPeriod {
  const StartFirstPeriod(this._repository);

  final PeriodRepository _repository;

  Future<FinancialPeriod> call({
    String? name,
    required DateTime startDate,
    required int openingBalanceMinor,
    String? notes,
  }) async {
    if (openingBalanceMinor < 0) {
      throw const ValidationFailure('period_opening_balance_negative');
    }
    final trimmedName = (name ?? '').trim();
    return _repository.createFirstPeriod(
      name: trimmedName.isEmpty
          ? PeriodRules.defaultNameFor(startDate)
          : trimmedName,
      startDate: AppDates.startOfDay(startDate),
      openingBalanceMinor: openingBalanceMinor,
      notes: (notes ?? '').trim().isEmpty ? null : notes!.trim(),
    );
  }
}
