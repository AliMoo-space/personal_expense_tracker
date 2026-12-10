import '../../entities/financial_period.dart';
import '../../repositories/period_repository.dart';
import '../../repositories/settings_repository.dart';

/// Automatically closes overdue active periods whose scheduled end date
/// has elapsed (`today > endDate`) and opens subsequent periods
/// chronologically initialized with the latest saved default opening balance.
///
/// Legacy open-ended periods (`endDate == null`) are never auto-closed.
/// Idempotent: calling repeatedly on the same day creates no duplicates.
class ProcessOverduePeriods {
  const ProcessOverduePeriods(this._periodRepository, this._settingsRepository);

  final PeriodRepository _periodRepository;
  final SettingsRepository _settingsRepository;

  Future<List<FinancialPeriod>> call({DateTime? now}) async {
    final settings = await _settingsRepository.load();
    return _periodRepository.processOverduePeriods(
      defaultBudgetMinor: settings.defaultMonthlyBudgetMinor,
      defaultOpeningBalanceMinor: settings.defaultOpeningBalanceMinor,
      now: now,
    );
  }
}
