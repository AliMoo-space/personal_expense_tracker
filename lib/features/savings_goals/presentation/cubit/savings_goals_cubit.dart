import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../../../domain/entities/savings_goal.dart';
import '../../../../domain/repositories/savings_repository.dart';
import 'savings_goals_state.dart';

/// Owns savings-goal state: the list of goals and the movements of
/// the goal open in the details page. All money rules live in the
/// domain/data layers; this cubit only orchestrates and turns
/// failures into error codes for the UI.
///
/// Deposits and withdrawals never touch transactions or period
/// totals — saving is setting money aside, not spending it.
class SavingsGoalsCubit extends Cubit<SavingsGoalsState> {
  SavingsGoalsCubit(this._goals) : super(SavingsGoalsState.initial());

  final SavingsRepository _goals;

  Future<void> load() async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final goals = await _goals.getAllGoals();
      emit(
        state.copyWith(
          goals: goals,
          selectedGoal: _refreshSelected(goals),
          isLoading: false,
        ),
      );
    } on Failure catch (failure) {
      emit(state.copyWith(isLoading: false, errorCode: failure.message));
    } catch (_) {
      emit(state.copyWith(isLoading: false, errorCode: 'error_generic'));
    }
  }

  /// Opens a goal in the details page and loads its movements.
  Future<void> selectGoal(SavingsGoal goal) async {
    emit(
      state.copyWith(selectedGoal: goal, isLoading: true, clearError: true),
    );
    try {
      final movements = await _goals.getMovements(goal.id);
      emit(state.copyWith(movements: movements, isLoading: false));
    } on Failure catch (failure) {
      emit(state.copyWith(isLoading: false, errorCode: failure.message));
    } catch (_) {
      emit(state.copyWith(isLoading: false, errorCode: 'error_generic'));
    }
  }

  void clearSelection() {
    emit(state.copyWith(clearSelectedGoal: true, movements: <GoalMovement>[]));
  }

  /// Creates a goal. Returns false on failure.
  Future<bool> createGoal({
    required String name,
    required int targetMinor,
    DateTime? targetDate,
    String? icon,
  }) async {
    emit(state.copyWith(isSaving: true, clearError: true));
    try {
      await _goals.createGoal(
        name: name,
        targetMinor: targetMinor,
        targetDate: targetDate,
        icon: icon,
      );
      await _reload();
      return true;
    } on Failure catch (failure) {
      emit(state.copyWith(isSaving: false, errorCode: failure.message));
      return false;
    } catch (_) {
      emit(state.copyWith(isSaving: false, errorCode: 'error_generic'));
      return false;
    }
  }

  /// Updates a goal (name, target, target date, icon). The saved
  /// amount is never edited directly. Returns false on failure.
  Future<bool> updateGoal({
    required int id,
    required String name,
    required int targetMinor,
    DateTime? targetDate,
    String? icon,
  }) async {
    emit(state.copyWith(isSaving: true, clearError: true));
    try {
      final updated = await _goals.updateGoal(
        id: id,
        name: name,
        targetMinor: targetMinor,
        targetDate: targetDate,
        icon: icon,
      );
      await _reload();
      if (state.selectedGoal?.id == id) {
        emit(state.copyWith(selectedGoal: updated));
      }
      return true;
    } on Failure catch (failure) {
      emit(state.copyWith(isSaving: false, errorCode: failure.message));
      return false;
    } catch (_) {
      emit(state.copyWith(isSaving: false, errorCode: 'error_generic'));
      return false;
    }
  }

  Future<bool> deleteGoal(int id) async {
    emit(state.copyWith(isSaving: true, clearError: true));
    try {
      await _goals.deleteGoal(id);
      await _reload();
      if (state.selectedGoal?.id == id) {
        emit(
          state.copyWith(
            clearSelectedGoal: true,
            movements: <GoalMovement>[],
          ),
        );
      }
      return true;
    } on Failure catch (failure) {
      emit(state.copyWith(isSaving: false, errorCode: failure.message));
      return false;
    } catch (_) {
      emit(state.copyWith(isSaving: false, errorCode: 'error_generic'));
      return false;
    }
  }

  /// Adds money to a goal. Returns false on failure.
  Future<bool> deposit({
    required int goalId,
    required int amountMinor,
    String? note,
  }) async {
    return _move(
      goalId: goalId,
      type: GoalMovementType.deposit,
      amountMinor: amountMinor,
      note: note,
    );
  }

  /// Takes money out of a goal. Returns false on failure
  /// (including when the amount exceeds the saved balance).
  Future<bool> withdraw({
    required int goalId,
    required int amountMinor,
    String? note,
  }) async {
    return _move(
      goalId: goalId,
      type: GoalMovementType.withdraw,
      amountMinor: amountMinor,
      note: note,
    );
  }

  Future<bool> _move({
    required int goalId,
    required GoalMovementType type,
    required int amountMinor,
    String? note,
  }) async {
    emit(state.copyWith(isSaving: true, clearError: true));
    try {
      final updated = type == GoalMovementType.deposit
          ? await _goals.deposit(
              goalId: goalId,
              amountMinor: amountMinor,
              note: note,
            )
          : await _goals.withdraw(
              goalId: goalId,
              amountMinor: amountMinor,
              note: note,
            );
      await _reload();
      if (state.selectedGoal?.id == goalId) {
        final movements = await _goals.getMovements(goalId);
        emit(
          state.copyWith(selectedGoal: updated, movements: movements),
        );
      }
      return true;
    } on Failure catch (failure) {
      emit(state.copyWith(isSaving: false, errorCode: failure.message));
      return false;
    } catch (_) {
      emit(state.copyWith(isSaving: false, errorCode: 'error_generic'));
      return false;
    }
  }

  /// Read-only reload without flashing the loading spinner.
  Future<void> refresh() async {
    try {
      final goals = await _goals.getAllGoals();
      final selected = _refreshSelected(goals);
      emit(
        state.copyWith(
          goals: goals,
          selectedGoal: selected,
          clearSelectedGoal: selected == null,
        ),
      );
    } on Failure catch (failure) {
      emit(state.copyWith(errorCode: failure.message));
    } catch (_) {
      emit(state.copyWith(errorCode: 'error_generic'));
    }
  }

  Future<void> _reload() async {
    final goals = await _goals.getAllGoals();
    emit(
      state.copyWith(
        goals: goals,
        selectedGoal: _refreshSelected(goals),
        isSaving: false,
      ),
    );
  }

  SavingsGoal? _refreshSelected(List<SavingsGoal> goals) {
    final selectedId = state.selectedGoal?.id;
    if (selectedId == null) return state.selectedGoal;
    return goals.where((g) => g.id == selectedId).firstOrNull;
  }

  void clearError() => emit(state.copyWith(clearError: true));
}
