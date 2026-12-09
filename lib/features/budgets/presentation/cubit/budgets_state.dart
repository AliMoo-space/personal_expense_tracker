import 'package:equatable/equatable.dart';

import '../../../../domain/entities/budget_progress.dart';
import '../../../../domain/entities/financial_period.dart';

/// Budgets of one period, for the history section of the budgets
/// page. Read-only: budgets of closed periods are never edited.
class PeriodBudgets extends Equatable {
  const PeriodBudgets({required this.period, required this.progress});

  final FinancialPeriod period;
  final List<BudgetProgress> progress;

  @override
  List<Object?> get props => <Object?>[period, progress];
}

/// State of the budgets feature: the selected period and its
/// budgets with progress, plus the budgets of all other periods as
/// history. [errorCode] is a failure code; the UI maps it to a
/// localized message.
class BudgetsState extends Equatable {
  const BudgetsState({
    required this.periods,
    required this.selectedPeriodId,
    required this.progress,
    required this.history,
    this.isLoading = false,
    this.isSaving = false,
    this.errorCode,
  });

  factory BudgetsState.initial() => const BudgetsState(
    periods: <FinancialPeriod>[],
    selectedPeriodId: null,
    progress: <BudgetProgress>[],
    history: <PeriodBudgets>[],
    isLoading: true,
  );

  final List<FinancialPeriod> periods;

  /// The period whose budgets are shown and edited.
  final int? selectedPeriodId;

  /// Progress of the selected period's budgets.
  final List<BudgetProgress> progress;

  /// Budgets of every other period that has any, newest first.
  final List<PeriodBudgets> history;

  final bool isLoading;
  final bool isSaving;
  final String? errorCode;

  FinancialPeriod? get selectedPeriod => periods
      .where((p) => p.id == selectedPeriodId)
      .firstOrNull;

  /// The overall budget progress of the selected period, if any.
  BudgetProgress? get overallProgress => progress
      .where((p) => p.budget.isOverall)
      .firstOrNull;

  BudgetsState copyWith({
    List<FinancialPeriod>? periods,
    int? selectedPeriodId,
    bool clearSelectedPeriod = false,
    List<BudgetProgress>? progress,
    List<PeriodBudgets>? history,
    bool? isLoading,
    bool? isSaving,
    String? errorCode,
    bool clearError = false,
  }) => BudgetsState(
    periods: periods ?? this.periods,
    selectedPeriodId: clearSelectedPeriod
        ? null
        : (selectedPeriodId ?? this.selectedPeriodId),
    progress: progress ?? this.progress,
    history: history ?? this.history,
    isLoading: isLoading ?? this.isLoading,
    isSaving: isSaving ?? this.isSaving,
    errorCode: clearError ? null : (errorCode ?? this.errorCode),
  );

  @override
  List<Object?> get props => <Object?>[
    periods,
    selectedPeriodId,
    progress,
    history,
    isLoading,
    isSaving,
    errorCode,
  ];
}
