import 'package:equatable/equatable.dart';

import '../../../../domain/entities/category.dart';
import '../../../../domain/entities/financial_period.dart';
import '../../../../domain/entities/period_summary.dart';
import '../../../../domain/entities/transaction.dart';
import '../../../../domain/services/finance_statistics.dart';

/// State of the statistics feature: the selected period and its
/// transactions, the comparison with the previous period, and the
/// total saved amount. Chart bucketing and averages are pure
/// domain computations ([FinanceStatistics]) run by the page from
/// this raw data, the same way the dashboard runs
/// [TransactionStats] in its build.
class StatisticsState extends Equatable {
  const StatisticsState({
    required this.periods,
    required this.selectedPeriodId,
    required this.granularity,
    required this.summary,
    required this.allSummaries,
    required this.transactions,
    required this.categories,
    required this.totalSavedMinor,
    this.isLoading = false,
    this.errorCode,
  });

  factory StatisticsState.initial() => const StatisticsState(
    periods: <FinancialPeriod>[],
    selectedPeriodId: null,
    granularity: TimeGranularity.daily,
    summary: null,
    allSummaries: <PeriodSummary>[],
    transactions: <Transaction>[],
    categories: <Category>[],
    totalSavedMinor: 0,
    isLoading: true,
  );

  final List<FinancialPeriod> periods;

  /// The period being analyzed.
  final int? selectedPeriodId;

  /// Bucket size of the time-series chart.
  final TimeGranularity granularity;

  /// Income/expenses/net of the selected period.
  final PeriodSummary? summary;

  /// Summaries of all periods, newest first (for the comparison).
  final List<PeriodSummary> allSummaries;

  /// Transactions of the selected period, newest first.
  final List<Transaction> transactions;
  final List<Category> categories;

  /// Total amount saved across all savings goals (0 when there are
  /// no goals yet — goals themselves arrive in Phase 5).
  final int totalSavedMinor;

  final bool isLoading;
  final String? errorCode;

  FinancialPeriod? get selectedPeriod => periods
      .where((p) => p.id == selectedPeriodId)
      .firstOrNull;

  /// How the selected period compares with the previous one, or
  /// null when there is no previous period.
  PeriodComparison? get comparison => summary == null
      ? null
      : FinanceStatistics.compareWithPrevious(
          current: summary!,
          summaries: allSummaries,
        );

  StatisticsState copyWith({
    List<FinancialPeriod>? periods,
    int? selectedPeriodId,
    bool clearSelectedPeriod = false,
    TimeGranularity? granularity,
    PeriodSummary? summary,
    List<PeriodSummary>? allSummaries,
    List<Transaction>? transactions,
    List<Category>? categories,
    int? totalSavedMinor,
    bool? isLoading,
    String? errorCode,
    bool clearError = false,
  }) => StatisticsState(
    periods: periods ?? this.periods,
    selectedPeriodId: clearSelectedPeriod
        ? null
        : (selectedPeriodId ?? this.selectedPeriodId),
    granularity: granularity ?? this.granularity,
    summary: summary ?? this.summary,
    allSummaries: allSummaries ?? this.allSummaries,
    transactions: transactions ?? this.transactions,
    categories: categories ?? this.categories,
    totalSavedMinor: totalSavedMinor ?? this.totalSavedMinor,
    isLoading: isLoading ?? this.isLoading,
    errorCode: clearError ? null : (errorCode ?? this.errorCode),
  );

  @override
  List<Object?> get props => <Object?>[
    periods,
    selectedPeriodId,
    granularity,
    summary,
    allSummaries,
    transactions,
    categories,
    totalSavedMinor,
    isLoading,
    errorCode,
  ];
}
