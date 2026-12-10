import '../../../core/utils/app_dates.dart';
import '../../entities/financial_period.dart';
import '../../repositories/period_repository.dart';
import '../../repositories/settings_repository.dart';
import '../../services/period_rules.dart';

/// Ensures a first financial period exists on fresh app launch so the user
/// lands directly on the live dashboard with opening balance 0 (or the saved
/// default starting balance) instead of a blocking onboarding screen.
///
/// Idempotent: returns `null` without modifying anything if at least one
/// period already exists in the database.
class EnsureInitialPeriod {
  const EnsureInitialPeriod(this._periods, this._settings);

  final PeriodRepository _periods;
  final SettingsRepository _settings;

  Future<FinancialPeriod?> call({DateTime? now}) async {
    final existing = await _periods.getAllPeriods();
    if (existing.isNotEmpty) return null;
    final settings = await _settings.load();
    final start = AppDates.startOfDay(now ?? DateTime.now());
    final end = PeriodRules.defaultEndDateFor(start);
    final opening = settings.defaultOpeningBalanceMinor;
    PeriodRules.validateOpeningBalanceMinor(opening);
    return _periods.createFirstPeriod(
      name: PeriodRules.defaultNameFor(start),
      startDate: start,
      endDate: end,
      openingBalanceMinor: opening,
    );
  }
}
