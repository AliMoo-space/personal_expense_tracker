import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../../../domain/entities/budget_progress.dart';
import '../../../../domain/entities/financial_period.dart';
import '../../../../domain/repositories/budget_repository.dart';
import '../../../../domain/repositories/period_repository.dart';
import 'budgets_state.dart';

/// Owns budget state: the selected period, its budgets with live
/// progress, and the budgets of earlier periods as history. All
/// money rules live in the domain/data layers; this cubit only
/// orchestrates and turns failures into error codes for the UI.
///
/// Budgets of a closed period are shown read-only in the history and
/// are never changed by a later reset — the repository computes their
/// spent amounts from their own period's transactions.
class BudgetsCubit extends Cubit<BudgetsState> {
  BudgetsCubit(this._budgets, this._periods)
    : super(BudgetsState.initial());

  final BudgetRepository _budgets;
  final PeriodRepository _periods;

  Future<void> load() async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final periods = await _periods.getAllPeriods();
      final active = await _periods.getActivePeriod();
      // A kept selection may point at a period deleted from the
      // history screen; fall back to the active (or newest) period
      // instead of showing a ghost period.
      final keptId = state.selectedPeriodId;
      final selectedId =
          keptId != null && periods.any((p) => p.id == keptId)
          ? keptId
          : active?.id ?? periods.firstOrNull?.id;
      final progress = selectedId == null
          ? <BudgetProgress>[]
          : await _budgets.getBudgetProgress(selectedId);
      final history = await _loadHistory(
        periods: periods,
        exceptId: selectedId,
      );
      emit(
        state.copyWith(
          periods: periods,
          selectedPeriodId: selectedId,
          clearSelectedPeriod: selectedId == null,
          progress: progress,
          history: history,
          isLoading: false,
        ),
      );
    } on Failure catch (failure) {
      emit(state.copyWith(isLoading: false, errorCode: failure.message));
    } catch (_) {
      emit(state.copyWith(isLoading: false, errorCode: 'error_generic'));
    }
  }

  Future<void> selectPeriod(int periodId) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final progress = await _budgets.getBudgetProgress(periodId);
      final history = await _loadHistory(
        periods: state.periods,
        exceptId: periodId,
      );
      emit(
        state.copyWith(
          selectedPeriodId: periodId,
          progress: progress,
          history: history,
          isLoading: false,
        ),
      );
    } on Failure catch (failure) {
      emit(state.copyWith(isLoading: false, errorCode: failure.message));
    } catch (_) {
      emit(state.copyWith(isLoading: false, errorCode: 'error_generic'));
    }
  }

  /// Creates or replaces the budget of the selected period for
  /// [categoryId] (null = overall budget). Returns false on failure.
  Future<bool> setBudget({
    int? categoryId,
    required int limitMinor,
  }) async {
    final periodId = state.selectedPeriodId;
    if (periodId == null) return false;
    emit(state.copyWith(isSaving: true, clearError: true));
    try {
      await _budgets.setBudget(
        periodId: periodId,
        categoryId: categoryId,
        limitMinor: limitMinor,
      );
      await _reloadSelected();
      return true;
    } on Failure catch (failure) {
      emit(state.copyWith(isSaving: false, errorCode: failure.message));
      return false;
    } catch (_) {
      emit(state.copyWith(isSaving: false, errorCode: 'error_generic'));
      return false;
    }
  }

  Future<bool> deleteBudget(int id) async {
    emit(state.copyWith(isSaving: true, clearError: true));
    try {
      await _budgets.deleteBudget(id);
      await _reloadSelected();
      return true;
    } on Failure catch (failure) {
      emit(state.copyWith(isSaving: false, errorCode: failure.message));
      return false;
    } catch (_) {
      emit(state.copyWith(isSaving: false, errorCode: 'error_generic'));
      return false;
    }
  }

  /// Reloads periods, selected period progress, and history without showing
  /// the loading spinner, for use after mutations or pull-to-refresh.
  Future<void> refresh() async {
    try {
      final periods = await _periods.getAllPeriods();
      final active = await _periods.getActivePeriod();
      final keptId = state.selectedPeriodId;
      final selectedId =
          keptId != null && periods.any((p) => p.id == keptId)
          ? keptId
          : active?.id ?? periods.firstOrNull?.id;
      final progress = selectedId == null
          ? <BudgetProgress>[]
          : await _budgets.getBudgetProgress(selectedId);
      final history = await _loadHistory(
        periods: periods,
        exceptId: selectedId,
      );
      emit(
        state.copyWith(
          periods: periods,
          selectedPeriodId: selectedId,
          clearSelectedPeriod: selectedId == null,
          progress: progress,
          history: history,
        ),
      );
    } on Failure catch (failure) {
      emit(state.copyWith(errorCode: failure.message));
    } catch (_) {
      emit(state.copyWith(errorCode: 'error_generic'));
    }
  }

  Future<void> _reloadSelected() async {
    final periodId = state.selectedPeriodId;
    if (periodId == null) {
      emit(state.copyWith(isSaving: false));
      return;
    }
    final progress = await _budgets.getBudgetProgress(periodId);
    final history = await _loadHistory(
      periods: state.periods,
      exceptId: periodId,
    );
    emit(
      state.copyWith(progress: progress, history: history, isSaving: false),
    );
  }

  Future<List<PeriodBudgets>> _loadHistory({
    required List<FinancialPeriod> periods,
    required int? exceptId,
  }) async {
    final all = await _budgets.getAllBudgets();
    final periodIds = <int>{
      for (final b in all)
        if (b.periodId != exceptId) b.periodId,
    };
    final history = <PeriodBudgets>[];
    for (final period in periods) {
      if (!periodIds.contains(period.id)) continue;
      history.add(
        PeriodBudgets(
          period: period,
          progress: await _budgets.getBudgetProgress(period.id),
        ),
      );
    }
    return history;
  }

  void clearError() => emit(state.copyWith(clearError: true));
}
