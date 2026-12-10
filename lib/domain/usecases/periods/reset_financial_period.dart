import '../../../core/utils/app_dates.dart';
import '../../entities/financial_period.dart';
import '../../repositories/period_repository.dart';
import '../../repositories/settings_repository.dart';
import '../../services/period_rules.dart';

/// Manual reset: closes the current period and opens a new one initialized
/// with its opening balance (defaulting to the latest saved default starting
/// balance from [SettingsRepository], or 0 when none has been saved).
///
/// The reset never deletes transactions, never rewrites historical dates,
/// preserves accumulated savings, and never carries the previous period's
/// remaining balance into the new period automatically.
class ResetFinancialPeriod {
  const ResetFinancialPeriod(this._repository, [this._settingsRepository]);

  final PeriodRepository _repository;
  final SettingsRepository? _settingsRepository;

  Future<FinancialPeriod> call({
    String? name,
    DateTime? closingEndDate,
    required DateTime newStartDate,
    DateTime? newEndDate,
    int? newBudgetMinor,
    int? newOpeningBalanceMinor,
    int openingAdjustmentMinor = 0,
    String? notes,
  }) async {
    final trimmedName = (name ?? '').trim();
    final trimmedNotes = (notes ?? '').trim();
    final settings = _settingsRepository == null
        ? null
        : await _settingsRepository.load();
    final resolvedBudget = newBudgetMinor ?? settings?.defaultMonthlyBudgetMinor;
    final resolvedOpeningBalance =
        newOpeningBalanceMinor ?? (settings?.defaultOpeningBalanceMinor ?? 0);
    return _repository.resetPeriod(
      name: trimmedName.isEmpty
          ? PeriodRules.defaultNameFor(newStartDate)
          : trimmedName,
      closingEndDate: closingEndDate == null
          ? null
          : AppDates.startOfDay(closingEndDate),
      newStartDate: AppDates.startOfDay(newStartDate),
      newEndDate: newEndDate == null
          ? null
          : AppDates.startOfDay(newEndDate),
      newBudgetMinor: resolvedBudget,
      newOpeningBalanceMinor: resolvedOpeningBalance,
      openingAdjustmentMinor: openingAdjustmentMinor,
      notes: trimmedNotes.isEmpty ? null : trimmedNotes,
    );
  }
}
