import '../entities/savings_goal.dart';

/// Abstract store for savings goals.
///
/// Money moved into a goal is set aside from the real balance: it
/// is never recorded as a transaction, never counted as an expense,
/// and never changes any period's totals. Every deposit and
/// withdrawal is recorded as a [GoalMovement] in the same database
/// transaction that updates the saved amount, so the saved amount
/// is always the sum of its documented movements.
abstract class SavingsRepository {
  /// All goals, newest first.
  Future<List<SavingsGoal>> getAllGoals();

  Future<SavingsGoal?> getGoalById(int id);

  /// Sum of the saved amount of all goals, in minor units. 0 when
  /// there are no goals yet.
  Future<int> getTotalSavedMinor();

  /// Creates a goal. Fails with [ValidationFailure] when the name
  /// is empty or the target is not positive.
  Future<SavingsGoal> createGoal({
    required String name,
    required int targetMinor,
    DateTime? targetDate,
    String? icon,
  });

  /// Updates a goal's name, target, target date and icon. The saved
  /// amount is never edited directly — only deposits and
  /// withdrawals change it. Fails with [NotFoundFailure] when the
  /// goal does not exist.
  Future<SavingsGoal> updateGoal({
    required int id,
    required String name,
    required int targetMinor,
    DateTime? targetDate,
    String? icon,
  });

  /// Deletes a goal together with its movements. Fails with
  /// [NotFoundFailure] when it does not exist.
  Future<void> deleteGoal(int id);

  /// Adds money to a goal: records a deposit movement and increases
  /// the saved amount, in one database transaction. Fails with
  /// [ValidationFailure] when the amount is not positive.
  Future<SavingsGoal> deposit({
    required int goalId,
    required int amountMinor,
    String? note,
  });

  /// Takes money out of a goal: records a withdrawal movement and
  /// decreases the saved amount, in one database transaction.
  /// Fails with [ValidationFailure] when the amount is not positive
  /// or larger than the saved amount.
  Future<SavingsGoal> withdraw({
    required int goalId,
    required int amountMinor,
    String? note,
  });

  /// Movements of one goal, newest first.
  Future<List<GoalMovement>> getMovements(int goalId);
}
