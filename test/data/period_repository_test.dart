import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_expense_tracker/core/errors/failures.dart';
import 'package:personal_expense_tracker/data/database/app_database.dart';
import 'package:personal_expense_tracker/data/repositories/budget_repository_impl.dart';
import 'package:personal_expense_tracker/data/repositories/period_repository_impl.dart';
import 'package:personal_expense_tracker/data/repositories/transaction_repository_impl.dart';
import 'package:personal_expense_tracker/domain/entities/transaction.dart';
import 'package:personal_expense_tracker/domain/repositories/budget_repository.dart';
import 'package:personal_expense_tracker/domain/repositories/period_repository.dart';

void main() {
  late AppDatabase db;
  late PeriodRepository periods;
  late TransactionRepositoryImpl transactions;
  late BudgetRepository budgets;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    periods = PeriodRepositoryImpl(db);
    transactions = TransactionRepositoryImpl(db);
    budgets = BudgetRepositoryImpl(db);
  });

  tearDown(() async {
    await db.close();
  });

  Future<int> addCategory(String name, String type) => db
      .into(db.categories)
      .insert(
        CategoriesCompanion.insert(
          name: name,
          type: type,
          icon: 'circle',
          color: 0xFF0F766E,
        ),
      );

  test('createFirstPeriod then a second one fails', () async {
    final first = await periods.createFirstPeriod(
      name: 'Period 1',
      startDate: DateTime(2026, 1, 5),
      openingBalanceMinor: 100000,
    );
    expect(first.id, greaterThan(0));
    expect(first.openingBalanceMinor, 100000);
    expect(first.isActive, isTrue);

    await expectLater(
      () => periods.createFirstPeriod(
        name: 'Period 2',
        startDate: DateTime(2026, 2, 12),
        openingBalanceMinor: 0,
      ),
      throwsA(isA<ValidationFailure>()),
    );
    expect(await periods.getTotalBalanceMinor(), 100000);
  });

  test('reset closes the old period and opens a new one atomically', () async {
    final first = await periods.createFirstPeriod(
      name: 'Period 1',
      startDate: DateTime(2026, 1, 5),
      openingBalanceMinor: 100000,
    );
    final categoryId = await addCategory('Salary', 'income');
    await transactions.addTransaction(
      type: TransactionType.income,
      amountMinor: 500000,
      categoryId: categoryId,
      title: 'Salary',
      date: DateTime(2026, 1, 10),
    );

    final second = await periods.resetPeriod(
      name: 'Period 2',
      newStartDate: DateTime(2026, 2, 12),
    );
    expect(second.isActive, isTrue);
    // Opening = previous closing: 100000 + 500000.
    expect(second.openingBalanceMinor, 600000);

    final closed = await periods.getPeriodById(first.id);
    expect(closed!.isActive, isFalse);
    expect(closed.endDate, DateTime(2026, 2, 11));
    expect(closed.closingBalanceMinor, 600000);
    expect(closed.closedAt, isNotNull);

    // Exactly one active period.
    final all = await periods.getAllPeriods();
    expect(all.where((p) => p.isActive), hasLength(1));
    expect(await periods.getActivePeriod(), isNotNull);
    // The real balance is unchanged by the reset.
    expect(await periods.getTotalBalanceMinor(), 600000);
    // New period net starts at 0.
    final summary = await periods.getSummary(second.id);
    expect(summary.netMinor, 0);
    expect(summary.transactionCount, 0);
  });

  test('reset with an explicit previous end date requires a later start', () async {
    await periods.createFirstPeriod(
      name: 'Period 1',
      startDate: DateTime(2026, 1, 5),
      openingBalanceMinor: 0,
    );
    // Close it once with an explicit end via a first reset.
    final second = await periods.resetPeriod(
      name: 'Period 2',
      newStartDate: DateTime(2026, 2, 12),
      newEndDate: DateTime(2026, 3, 10),
    );
    expect(second.endDate, DateTime(2026, 3, 10));

    await expectLater(
      () => periods.resetPeriod(
        name: 'Period 3',
        newStartDate: DateTime(2026, 3, 10),
      ),
      throwsA(isA<ValidationFailure>()),
    );
    // Failed reset changed nothing: Period 2 is still active.
    expect((await periods.getActivePeriod())!.id, second.id);

    final third = await periods.resetPeriod(
      name: 'Period 3',
      newStartDate: DateTime(2026, 3, 11),
    );
    final closedSecond = await periods.getPeriodById(second.id);
    expect(closedSecond!.endDate, DateTime(2026, 3, 10));
    expect(third.openingBalanceMinor, 0);
  });

  test('reset with an opening adjustment documents it', () async {
    await periods.createFirstPeriod(
      name: 'Period 1',
      startDate: DateTime(2026, 1, 5),
      openingBalanceMinor: 200000,
    );
    final second = await periods.resetPeriod(
      name: 'Period 2',
      newStartDate: DateTime(2026, 2, 12),
      openingAdjustmentMinor: -5000,
      notes: 'Cash correction',
    );
    expect(second.openingBalanceMinor, 195000);
    expect(second.notes, contains('opening_adjustment_minor=-5000'));
    expect(second.notes, contains('Cash correction'));
    expect(await periods.getTotalBalanceMinor(), 195000);
  });

  test('reset without an active period fails', () async {
    await expectLater(
      () => periods.resetPeriod(
        name: 'Period 1',
        newStartDate: DateTime(2026, 1, 5),
      ),
      throwsA(isA<NotFoundFailure>()),
    );
  });

  test('summary math and total balance across periods', () async {
    await periods.createFirstPeriod(
      name: 'Period 1',
      startDate: DateTime(2026, 1, 5),
      openingBalanceMinor: 10000,
    );
    final incomeId = await addCategory('Salary', 'income');
    final expenseId = await addCategory('Food', 'expense');
    await transactions.addTransaction(
      type: TransactionType.income,
      amountMinor: 1000000,
      categoryId: incomeId,
      title: 'Salary',
      date: DateTime(2026, 1, 10),
    );
    await transactions.addTransaction(
      type: TransactionType.expense,
      amountMinor: 400000,
      categoryId: expenseId,
      title: 'Groceries',
      date: DateTime(2026, 1, 20),
    );
    final active = (await periods.getActivePeriod())!;
    final summary = await periods.getSummary(active.id);
    expect(summary.totalIncomeMinor, 1000000);
    expect(summary.totalExpenseMinor, 400000);
    expect(summary.netMinor, 600000);
    expect(summary.closingBalanceMinor, 610000);
    expect(summary.transactionCount, 2);
    expect(await periods.getTotalBalanceMinor(), 610000);
  });

  test('deleting an empty period removes it and its budgets', () async {
    final first = await periods.createFirstPeriod(
      name: 'Period 1',
      startDate: DateTime(2026, 1, 5),
      openingBalanceMinor: 100000,
    );
    await budgets.setBudget(periodId: first.id, limitMinor: 50000);
    final second = await periods.resetPeriod(
      name: 'Period 2',
      newStartDate: DateTime(2026, 2, 12),
    );
    expect(await budgets.getBudgetsForPeriod(first.id), hasLength(1));

    await periods.deletePeriod(first.id);

    expect(await periods.getPeriodById(first.id), isNull);
    // Budgets cascade with the period at the database level.
    expect(await budgets.getBudgetsForPeriod(first.id), isEmpty);
    // The surviving period is untouched.
    expect((await periods.getActivePeriod())!.id, second.id);
    expect(await periods.getTotalBalanceMinor(), 100000);
  });

  test('deleting a period with transactions is refused, data intact',
      () async {
    final first = await periods.createFirstPeriod(
      name: 'Period 1',
      startDate: DateTime(2026, 1, 5),
      openingBalanceMinor: 100000,
    );
    final categoryId = await addCategory('Salary', 'income');
    await transactions.addTransaction(
      type: TransactionType.income,
      amountMinor: 500000,
      categoryId: categoryId,
      title: 'Salary',
      date: DateTime(2026, 1, 10),
    );

    await expectLater(
      () => periods.deletePeriod(first.id),
      throwsA(
        isA<ValidationFailure>().having(
          (f) => f.message,
          'message',
          'period_has_transactions',
        ),
      ),
    );

    // Nothing was deleted: the period, its transaction and the
    // balance are all exactly as before.
    expect(await periods.getPeriodById(first.id), isNotNull);
    expect(
      (await periods.getSummary(first.id)).transactionCount,
      1,
    );
    expect(await periods.getTotalBalanceMinor(), 600000);
  });

  test('deleting the empty active period leaves no active period',
      () async {
    final first = await periods.createFirstPeriod(
      name: 'Period 1',
      startDate: DateTime(2026, 1, 5),
      openingBalanceMinor: 50000,
    );
    await periods.deletePeriod(first.id);

    expect(await periods.getActivePeriod(), isNull);
    expect(await periods.getAllPeriods(), isEmpty);
    expect(await periods.getTotalBalanceMinor(), 0);
  });

  test('deleting a missing period fails with not found', () async {
    await expectLater(
      () => periods.deletePeriod(999),
      throwsA(isA<NotFoundFailure>()),
    );
  });

  test('total balance stays consistent after deleting an empty period',
      () async {
    await periods.createFirstPeriod(
      name: 'Period 1',
      startDate: DateTime(2026, 1, 5),
      openingBalanceMinor: 100000,
    );
    final second = await periods.resetPeriod(
      name: 'Period 2',
      newStartDate: DateTime(2026, 2, 12),
    );
    final categoryId = await addCategory('Salary', 'income');
    await transactions.addTransaction(
      type: TransactionType.income,
      amountMinor: 50000,
      categoryId: categoryId,
      title: 'Salary',
      date: DateTime(2026, 2, 15),
    );
    expect(await periods.getTotalBalanceMinor(), 150000);

    // Period 1 is empty, so it can go; Period 2's stored opening
    // balance still carries the money forward.
    final first = (await periods.getAllPeriods()).firstWhere(
      (p) => p.id != second.id,
    );
    await periods.deletePeriod(first.id);

    expect(await periods.getTotalBalanceMinor(), 150000);
    expect((await periods.getActivePeriod())!.id, second.id);
  });

  test('renaming changes only the name', () async {
    final first = await periods.createFirstPeriod(
      name: 'Period 1',
      startDate: DateTime(2026, 1, 5),
      openingBalanceMinor: 100000,
      notes: 'keep me',
    );
    final renamed = await periods.renamePeriod(
      id: first.id,
      name: '  January  ',
    );

    expect(renamed.name, 'January');
    expect(renamed.startDate, first.startDate);
    expect(renamed.endDate, first.endDate);
    expect(renamed.openingBalanceMinor, first.openingBalanceMinor);
    expect(renamed.closingBalanceMinor, first.closingBalanceMinor);
    expect(renamed.status, first.status);
    expect(renamed.notes, first.notes);
    expect((await periods.getPeriodById(first.id))!.name, 'January');
  });

  test('renaming with an empty or too-long name fails', () async {
    final first = await periods.createFirstPeriod(
      name: 'Period 1',
      startDate: DateTime(2026, 1, 5),
      openingBalanceMinor: 0,
    );
    await expectLater(
      () => periods.renamePeriod(id: first.id, name: '   '),
      throwsA(
        isA<ValidationFailure>().having(
          (f) => f.message,
          'message',
          'period_name_required',
        ),
      ),
    );
    await expectLater(
      () => periods.renamePeriod(id: first.id, name: 'x' * 121),
      throwsA(
        isA<ValidationFailure>().having(
          (f) => f.message,
          'message',
          'period_name_too_long',
        ),
      ),
    );
    expect((await periods.getPeriodById(first.id))!.name, 'Period 1');
  });

  test('renaming a missing period fails with not found', () async {
    await expectLater(
      () => periods.renamePeriod(id: 999, name: 'Nope'),
      throwsA(isA<NotFoundFailure>()),
    );
  });
}
