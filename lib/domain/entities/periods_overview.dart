import 'package:equatable/equatable.dart';

import 'financial_period.dart';
import 'period_summary.dart';

/// Everything the dashboard and the reset screen need about periods:
/// the active period and its summary, the real accumulated balance,
/// and the summaries of all periods (newest first).
class PeriodsOverview extends Equatable {
  const PeriodsOverview({
    required this.activePeriod,
    required this.activeSummary,
    required this.totalBalanceMinor,
    required this.allSummaries,
  });

  final FinancialPeriod? activePeriod;
  final PeriodSummary? activeSummary;

  /// The real, accumulated balance. Never zeroed by a reset.
  final int totalBalanceMinor;
  final List<PeriodSummary> allSummaries;

  bool get hasActivePeriod => activePeriod != null;

  @override
  List<Object?> get props => <Object?>[
    activePeriod,
    activeSummary,
    totalBalanceMinor,
    allSummaries,
  ];
}
