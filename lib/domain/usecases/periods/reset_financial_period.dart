import '../../../core/utils/app_dates.dart';
import '../../entities/financial_period.dart';
import '../../repositories/period_repository.dart';
import '../../services/period_rules.dart';

/// The manual reset: closes the current period and opens a new one.
///
/// The reset never deletes transactions, never rewrites dates and never
/// zeroes the real balance — it only closes one accounting period and
/// opens the next. The new period's opening balance is the previous
/// period's closing balance plus the optional documented adjustment.
class ResetFinancialPeriod {
  const ResetFinancialPeriod(this._repository);

  final PeriodRepository _repository;

  Future<FinancialPeriod> call({
    String? name,
    required DateTime newStartDate,
    DateTime? newEndDate,
    int openingAdjustmentMinor = 0,
    String? notes,
  }) async {
    final trimmedName = (name ?? '').trim();
    final trimmedNotes = (notes ?? '').trim();
    return _repository.resetPeriod(
      name: trimmedName.isEmpty
          ? PeriodRules.defaultNameFor(newStartDate)
          : trimmedName,
      newStartDate: AppDates.startOfDay(newStartDate),
      newEndDate: newEndDate == null
          ? null
          : AppDates.startOfDay(newEndDate),
      openingAdjustmentMinor: openingAdjustmentMinor,
      notes: trimmedNotes.isEmpty ? null : trimmedNotes,
    );
  }
}
