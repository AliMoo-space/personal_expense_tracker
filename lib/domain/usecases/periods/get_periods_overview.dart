import '../../entities/periods_overview.dart';
import '../../repositories/period_repository.dart';

/// Loads the dashboard view of periods: active period + its summary,
/// the real accumulated balance, and every period's summary.
class GetPeriodsOverview {
  const GetPeriodsOverview(this._repository);

  final PeriodRepository _repository;

  Future<PeriodsOverview> call() async {
    final active = await _repository.getActivePeriod();
    final summaries = await _repository.getAllSummaries();
    final totalBalance = await _repository.getTotalBalanceMinor();
    final activeSummary = active == null
        ? null
        : summaries
              .where((summary) => summary.period.id == active.id)
              .firstOrNull;
    return PeriodsOverview(
      activePeriod: active,
      activeSummary: activeSummary,
      totalBalanceMinor: totalBalance,
      allSummaries: summaries,
    );
  }
}
