import 'package:drift/drift.dart';

import '../../core/errors/failures.dart';
import '../../core/utils/money.dart';
import '../../domain/entities/savings_goal.dart' as domain;
import '../../domain/repositories/savings_repository.dart';
import '../database/app_database.dart';
import '../database/tables.dart';

/// Drift implementation of [SavingsRepository].
///
/// Deposits and withdrawals never touch the transactions table:
/// saving is not spending. Each movement records the change and
/// updates the saved amount in the same database transaction, so
/// the saved amount is always the sum of its documented movements.
class SavingsRepositoryImpl implements SavingsRepository {
  SavingsRepositoryImpl(this._db);

  final AppDatabase _db;

  @override
  Future<List<domain.SavingsGoal>> getAllGoals() async {
    final rows = await (_db.select(_db.savingsGoals)
          ..orderBy([
            (SavingsGoals g) => OrderingTerm.desc(g.createdAt),
            (SavingsGoals g) => OrderingTerm.desc(g.id),
          ]))
        .get();
    return rows.map(_toGoal).toList();
  }

  @override
  Future<domain.SavingsGoal?> getGoalById(int id) async {
    final row = await (_db.select(_db.savingsGoals)
          ..where((g) => g.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : _toGoal(row);
  }

  @override
  Future<int> getTotalSavedMinor() async {
    final row = await _db
        .customSelect(
          'SELECT COALESCE(SUM(saved_minor), 0) AS total '
          'FROM savings_goals',
        )
        .getSingle();
    return row.read<int>('total');
  }

  @override
  Future<domain.SavingsGoal> createGoal({
    required String name,
    required int targetMinor,
    DateTime? targetDate,
    String? icon,
  }) async {
    _validateGoalInput(name: name, targetMinor: targetMinor);
    final id = await _db.into(_db.savingsGoals).insert(
      SavingsGoalsCompanion.insert(
        name: name.trim(),
        targetMinor: targetMinor,
        targetDate: targetDate == null
            ? const Value<DateTime?>(null)
            : Value<DateTime?>(targetDate),
        icon: icon == null
            ? const Value<String?>(null)
            : Value<String?>(icon),
      ),
    );
    final row = await (_db.select(_db.savingsGoals)
          ..where((g) => g.id.equals(id)))
        .getSingle();
    return _toGoal(row);
  }

  @override
  Future<domain.SavingsGoal> updateGoal({
    required int id,
    required String name,
    required int targetMinor,
    DateTime? targetDate,
    String? icon,
  }) async {
    _validateGoalInput(name: name, targetMinor: targetMinor);
    final existing = await (_db.select(_db.savingsGoals)
          ..where((g) => g.id.equals(id)))
        .getSingleOrNull();
    if (existing == null) {
      throw const NotFoundFailure('savings_not_found');
    }
    await (_db.update(_db.savingsGoals)..where((g) => g.id.equals(id)))
        .write(
          SavingsGoalsCompanion(
            name: Value<String>(name.trim()),
            targetMinor: Value<int>(targetMinor),
            targetDate: Value<DateTime?>(targetDate),
            icon: Value<String?>(icon),
          ),
        );
    final row = await (_db.select(_db.savingsGoals)
          ..where((g) => g.id.equals(id)))
        .getSingle();
    return _toGoal(row);
  }

  @override
  Future<void> deleteGoal(int id) async {
    final deleted = await (_db.delete(_db.savingsGoals)
          ..where((g) => g.id.equals(id)))
        .go();
    if (deleted == 0) {
      throw const NotFoundFailure('savings_not_found');
    }
  }

  @override
  Future<domain.SavingsGoal> deposit({
    required int goalId,
    required int amountMinor,
    String? note,
  }) async {
    return _move(
      goalId: goalId,
      type: domain.GoalMovementType.deposit,
      amountMinor: amountMinor,
      note: note,
    );
  }

  @override
  Future<domain.SavingsGoal> withdraw({
    required int goalId,
    required int amountMinor,
    String? note,
  }) async {
    return _move(
      goalId: goalId,
      type: domain.GoalMovementType.withdraw,
      amountMinor: amountMinor,
      note: note,
    );
  }

  @override
  Future<List<domain.GoalMovement>> getMovements(int goalId) async {
    final rows = await (_db.select(_db.goalMovements)
          ..where((m) => m.goalId.equals(goalId))
          ..orderBy([
            (GoalMovements m) => OrderingTerm.desc(m.createdAt),
            (GoalMovements m) => OrderingTerm.desc(m.id),
          ]))
        .get();
    return rows.map(_toMovement).toList();
  }

  /// Records a movement and updates the saved amount in one
  /// database transaction: either both happen or neither does.
  Future<domain.SavingsGoal> _move({
    required int goalId,
    required domain.GoalMovementType type,
    required int amountMinor,
    String? note,
  }) async {
    if (!Money.isValidAmountMinor(amountMinor)) {
      throw const ValidationFailure('savings_amount_invalid');
    }
    return _db.transaction(() async {
      final goal = await (_db.select(_db.savingsGoals)
            ..where((g) => g.id.equals(goalId)))
          .getSingleOrNull();
      if (goal == null) {
        throw const NotFoundFailure('savings_not_found');
      }
      if (type == domain.GoalMovementType.withdraw &&
          amountMinor > goal.savedMinor) {
        throw const ValidationFailure('savings_insufficient');
      }
      await _db.into(_db.goalMovements).insert(
        GoalMovementsCompanion.insert(
          goalId: goalId,
          type: type.name,
          amountMinor: amountMinor,
          note: note == null || note.trim().isEmpty
              ? const Value<String?>(null)
              : Value<String?>(note.trim()),
        ),
      );
      final newSaved = type == domain.GoalMovementType.deposit
          ? goal.savedMinor + amountMinor
          : goal.savedMinor - amountMinor;
      await (_db.update(_db.savingsGoals)
            ..where((g) => g.id.equals(goalId)))
          .write(SavingsGoalsCompanion(savedMinor: Value<int>(newSaved)));
      final updated = await (_db.select(_db.savingsGoals)
            ..where((g) => g.id.equals(goalId)))
          .getSingle();
      return _toGoal(updated);
    });
  }

  void _validateGoalInput({
    required String name,
    required int targetMinor,
  }) {
    if (name.trim().isEmpty) {
      throw const ValidationFailure('savings_name_required');
    }
    if (!Money.isValidAmountMinor(targetMinor)) {
      throw const ValidationFailure('savings_target_invalid');
    }
  }

  domain.SavingsGoal _toGoal(SavingsGoal row) => domain.SavingsGoal(
    id: row.id,
    name: row.name,
    targetMinor: row.targetMinor,
    savedMinor: row.savedMinor,
    targetDate: row.targetDate,
    icon: row.icon,
    createdAt: row.createdAt,
  );

  domain.GoalMovement _toMovement(GoalMovement row) =>
      domain.GoalMovement(
        id: row.id,
        goalId: row.goalId,
        type: row.type == 'deposit'
            ? domain.GoalMovementType.deposit
            : domain.GoalMovementType.withdraw,
        amountMinor: row.amountMinor,
        note: row.note,
        createdAt: row.createdAt,
      );
}
