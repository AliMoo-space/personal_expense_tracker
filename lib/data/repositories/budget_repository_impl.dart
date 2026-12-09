import 'package:drift/drift.dart';

import '../../core/errors/failures.dart';
import '../../domain/entities/budget.dart' as domain;
import '../../domain/entities/budget_progress.dart';
import '../../domain/repositories/budget_repository.dart';
import '../database/app_database.dart';
import '../database/tables.dart';

/// Drift implementation of [BudgetRepository].
///
/// One budget per (period, category) — [setBudget] replaces the
/// limit of an existing budget instead of creating a duplicate.
/// Spent amounts are computed from the period's transactions at read
/// time, so budgets of closed periods always reflect their final
/// numbers and are never rewritten by a later reset.
class BudgetRepositoryImpl implements BudgetRepository {
  BudgetRepositoryImpl(this._db);

  final AppDatabase _db;

  @override
  Future<List<domain.Budget>> getBudgetsForPeriod(int periodId) async {
    final rows = await (_db.select(_db.budgets)
          ..where((b) => b.periodId.equals(periodId))
          ..orderBy([
            (Budgets b) => OrderingTerm.asc(b.categoryId),
            (Budgets b) => OrderingTerm.asc(b.id),
          ]))
        .get();
    // Overall (null category) first: Drift sorts nulls first for
    // ascending order on most SQLite builds, but sort explicitly
    // so the order is guaranteed.
    final budgets = rows.map(_toEntity).toList()
      ..sort((a, b) {
        if (a.isOverall != b.isOverall) return a.isOverall ? -1 : 1;
        return a.id.compareTo(b.id);
      });
    return budgets;
  }

  @override
  Future<List<domain.Budget>> getAllBudgets() async {
    final rows = await (_db.select(_db.budgets)
          ..orderBy([
            (Budgets b) => OrderingTerm.desc(b.periodId),
            (Budgets b) => OrderingTerm.asc(b.id),
          ]))
        .get();
    return rows.map(_toEntity).toList();
  }

  @override
  Future<domain.Budget> setBudget({
    required int periodId,
    int? categoryId,
    required int limitMinor,
  }) async {
    if (limitMinor <= 0) {
      throw const ValidationFailure('budget_limit_invalid');
    }
    final period = await (_db.select(_db.financialPeriods)
          ..where((p) => p.id.equals(periodId)))
        .getSingleOrNull();
    if (period == null) {
      throw const NotFoundFailure('period_not_found');
    }
    if (categoryId != null) {
      final category = await (_db.select(_db.categories)
            ..where((c) => c.id.equals(categoryId)))
          .getSingleOrNull();
      if (category == null) {
        throw const NotFoundFailure('category_not_found');
      }
    }
    return _db.transaction(() async {
      final existing = await (_db.select(_db.budgets)
            ..where((b) => b.periodId.equals(periodId))
            ..where(
              (b) => categoryId == null
                  ? b.categoryId.isNull()
                  : b.categoryId.equals(categoryId),
            ))
          .getSingleOrNull();
      if (existing != null) {
        await (_db.update(_db.budgets)
              ..where((b) => b.id.equals(existing.id)))
            .write(BudgetsCompanion(limitMinor: Value<int>(limitMinor)));
        final updated = await (_db.select(_db.budgets)
              ..where((b) => b.id.equals(existing.id)))
            .getSingle();
        return _toEntity(updated);
      }
      final id = await _db.into(_db.budgets).insert(
        BudgetsCompanion.insert(
          periodId: periodId,
          categoryId: categoryId == null
              ? const Value<int?>(null)
              : Value<int>(categoryId),
          limitMinor: limitMinor,
        ),
      );
      final created = await (_db.select(_db.budgets)
            ..where((b) => b.id.equals(id)))
          .getSingle();
      return _toEntity(created);
    });
  }

  @override
  Future<void> deleteBudget(int id) async {
    final deleted = await (_db.delete(_db.budgets)
          ..where((b) => b.id.equals(id)))
        .go();
    if (deleted == 0) {
      throw const NotFoundFailure('budget_not_found');
    }
  }

  @override
  Future<List<BudgetProgress>> getBudgetProgress(int periodId) async {
    final budgets = await getBudgetsForPeriod(periodId);
    if (budgets.isEmpty) return <BudgetProgress>[];
    final rows = await (_db.select(_db.transactions)
          ..where((t) => t.periodId.equals(periodId))
          ..where((t) => t.type.equals('expense')))
        .get();
    var overallSpent = 0;
    final byCategory = <int, int>{};
    for (final row in rows) {
      overallSpent += row.amountMinor;
      byCategory[row.categoryId] =
          (byCategory[row.categoryId] ?? 0) + row.amountMinor;
    }
    final progress = budgets
        .map(
          (budget) => BudgetProgress(
            budget: budget,
            spentMinor: budget.isOverall
                ? overallSpent
                : (byCategory[budget.categoryId] ?? 0),
          ),
        )
        .toList();
    // Overall first, then highest usage first.
    progress.sort((a, b) {
      if (a.budget.isOverall != b.budget.isOverall) {
        return a.budget.isOverall ? -1 : 1;
      }
      return b.usageRatio.compareTo(a.usageRatio);
    });
    return progress;
  }

  domain.Budget _toEntity(Budget row) => domain.Budget(
    id: row.id,
    periodId: row.periodId,
    categoryId: row.categoryId,
    limitMinor: row.limitMinor,
    createdAt: row.createdAt,
  );
}
