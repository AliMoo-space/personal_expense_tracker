import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_expense_tracker/core/errors/failures.dart';
import 'package:personal_expense_tracker/data/database/app_database.dart';
import 'package:personal_expense_tracker/data/repositories/budget_repository_impl.dart';
import 'package:personal_expense_tracker/data/repositories/category_repository_impl.dart';
import 'package:personal_expense_tracker/data/repositories/period_repository_impl.dart';
import 'package:personal_expense_tracker/data/repositories/transaction_repository_impl.dart';
import 'package:personal_expense_tracker/domain/entities/category.dart';
import 'package:personal_expense_tracker/domain/entities/transaction.dart';
import 'package:personal_expense_tracker/domain/repositories/budget_repository.dart';
import 'package:personal_expense_tracker/domain/services/budget_math.dart';

void main() {
  late AppDatabase db;
  late BudgetRepository budgets;
  late PeriodRepositoryImpl periods;
  late TransactionRepositoryImpl transactions;
  late CategoryRepositoryImpl categories;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    budgets = BudgetRepositoryImpl(db);
    periods = PeriodRepositoryImpl(db);
    transactions = TransactionRepositoryImpl(db);
    categories = CategoryRepositoryImpl(db);
  });

  tearDown(() async {
    await db.close();
  });

  Future<int> periodId() async {
    final period = await periods.createFirstPeriod(
      name: 'P1',
      startDate: DateTime(2026, 1, 5),
      openingBalanceMinor: 0,
    );
    return period.id;
  }

  Future<int> categoryId(String name, String type) async {
    // No categories are seeded: create the one this test needs,
    // reusing it when the same test asks for it again.
    final existing = await categories.getAllCategories();
    final found = existing.where((c) => c.name == name).firstOrNull;
    if (found != null) return found.id;
    final created = await categories.addCategory(
      name: name,
      type: type == 'income' ? CategoryType.income : CategoryType.expense,
      icon: 'circle',
      color: 0xFF0F766E,
    );
    return created.id;
  }

  Future<void> addExpense({
    required int categoryId,
    required int amountMinor,
    required DateTime date,
  }) async {
    await transactions.addTransaction(
      type: TransactionType.expense,
      amountMinor: amountMinor,
      categoryId: categoryId,
      title: 'Expense',
      date: date,
    );
  }

  test('setBudget creates and replaces the limit for the same slot', () async {
    final pid = await periodId();
    final foodId = await categoryId('Food', 'expense');

    final created = await budgets.setBudget(
      periodId: pid,
      categoryId: foodId,
      limitMinor: 50000,
    );
    expect(created.limitMinor, 50000);
    expect(created.categoryId, foodId);

    final replaced = await budgets.setBudget(
      periodId: pid,
      categoryId: foodId,
      limitMinor: 80000,
    );
    expect(replaced.id, created.id);
    expect(replaced.limitMinor, 80000);

    // Still a single budget for this period+category.
    final all = await budgets.getBudgetsForPeriod(pid);
    expect(all, hasLength(1));
  });

  test('overall and category budgets coexist', () async {
    final pid = await periodId();
    final foodId = await categoryId('Food', 'expense');

    await budgets.setBudget(
      periodId: pid,
      categoryId: null,
      limitMinor: 200000,
    );
    await budgets.setBudget(
      periodId: pid,
      categoryId: foodId,
      limitMinor: 50000,
    );
    final all = await budgets.getBudgetsForPeriod(pid);
    expect(all, hasLength(2));
    // Overall first.
    expect(all.first.isOverall, isTrue);
    expect(all.last.categoryId, foodId);
  });

  test('setBudget rejects a non-positive limit and unknown period', () async {
    final pid = await periodId();
    await expectLater(
      () => budgets.setBudget(periodId: pid, limitMinor: 0),
      throwsA(isA<ValidationFailure>()),
    );
    await expectLater(
      () => budgets.setBudget(periodId: 999, limitMinor: 10000),
      throwsA(isA<NotFoundFailure>()),
    );
  });

  test('getBudgetProgress computes spent, remaining and status', () async {
    final pid = await periodId();
    final foodId = await categoryId('Food', 'expense');
    final transportId = await categoryId('Transportation', 'expense');
    await addExpense(
      categoryId: foodId,
      amountMinor: 45000,
      date: DateTime(2026, 1, 10),
    );
    await addExpense(
      categoryId: transportId,
      amountMinor: 120000,
      date: DateTime(2026, 1, 11),
    );

    await budgets.setBudget(
      periodId: pid,
      categoryId: null,
      limitMinor: 200000,
    );
    await budgets.setBudget(
      periodId: pid,
      categoryId: foodId,
      limitMinor: 50000,
    );
    await budgets.setBudget(
      periodId: pid,
      categoryId: transportId,
      limitMinor: 100000,
    );

    final progress = await budgets.getBudgetProgress(pid);
    expect(progress, hasLength(3));
    final overall = progress.first;
    expect(overall.budget.isOverall, isTrue);
    expect(overall.spentMinor, 165000);
    expect(overall.remainingMinor, 35000);
    expect(overall.usageRatio, closeTo(0.825, 0.001));
    expect(overall.status, BudgetStatus.nearLimit);

    final food = progress.firstWhere(
      (p) => p.budget.categoryId == foodId,
    );
    expect(food.spentMinor, 45000);
    expect(food.status, BudgetStatus.nearLimit);

    final transport = progress.firstWhere(
      (p) => p.budget.categoryId == transportId,
    );
    expect(transport.spentMinor, 120000);
    expect(transport.remainingMinor, -20000);
    expect(transport.status, BudgetStatus.overLimit);
  });

  test('deleteBudget removes the budget; deleting again fails', () async {
    final pid = await periodId();
    final created = await budgets.setBudget(
      periodId: pid,
      limitMinor: 100000,
    );
    await budgets.deleteBudget(created.id);
    expect(await budgets.getBudgetsForPeriod(pid), isEmpty);
    await expectLater(
      () => budgets.deleteBudget(created.id),
      throwsA(isA<NotFoundFailure>()),
    );
  });

  test('budgets of a closed period are unchanged by a reset', () async {
    final firstId = await periodId();
    final foodId = await categoryId('Food', 'expense');
    await addExpense(
      categoryId: foodId,
      amountMinor: 30000,
      date: DateTime(2026, 1, 10),
    );
    await budgets.setBudget(
      periodId: firstId,
      categoryId: foodId,
      limitMinor: 50000,
    );

    final second = await periods.resetPeriod(
      name: 'P2',
      newStartDate: DateTime(2026, 2, 12),
    );

    // The old period's budget is untouched, with its own spent total.
    final oldProgress = await budgets.getBudgetProgress(firstId);
    expect(oldProgress, hasLength(1));
    expect(oldProgress.first.spentMinor, 30000);
    expect(oldProgress.first.budget.limitMinor, 50000);
    // The new period starts with no budgets of its own.
    expect(await budgets.getBudgetsForPeriod(second.id), isEmpty);
  });
}
