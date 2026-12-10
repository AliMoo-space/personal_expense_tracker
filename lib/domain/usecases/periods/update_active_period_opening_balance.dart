import '../../entities/financial_period.dart';
import '../../repositories/period_repository.dart';
import '../../repositories/settings_repository.dart';
import '../../services/period_rules.dart';

/// Updates the active financial period's opening balance and persists the
/// value as the default starting balance for future periods.
///
/// Archived/closed periods, transactions, accumulated savings, and the
/// saved default monthly salary setting are never modified.
class UpdateActivePeriodOpeningBalance {
  const UpdateActivePeriodOpeningBalance(
    this._periodRepository, [
    this._settingsRepository,
  ]);

  final PeriodRepository _periodRepository;
  final SettingsRepository? _settingsRepository;

  Future<FinancialPeriod> call({
    required int periodId,
    required int openingBalanceMinor,
    bool updateDefault = true,
  }) async {
    PeriodRules.validateOpeningBalanceMinor(openingBalanceMinor);
    final updated = await _periodRepository.updatePeriodOpeningBalance(
      id: periodId,
      openingBalanceMinor: openingBalanceMinor,
    );
    if (updateDefault && _settingsRepository != null) {
      final currentSettings = await _settingsRepository.load();
      await _settingsRepository.save(
        currentSettings.copyWith(
          defaultOpeningBalanceMinor: openingBalanceMinor,
        ),
      );
    }
    return updated;
  }
}
