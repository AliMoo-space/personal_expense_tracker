import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_expense_tracker/core/errors/failures.dart';
import 'package:personal_expense_tracker/data/database/app_database.dart';
import 'package:personal_expense_tracker/data/repositories/period_repository_impl.dart';
import 'package:personal_expense_tracker/data/repositories/transaction_repository_impl.dart';
import 'package:personal_expense_tracker/domain/entities/transaction.dart';
import 'package:personal_expense_tracker/domain/repositories/period_repository.dart';

void main() {
  late AppDatabase db;
  late PeriodRepository periods;
  late TransactionRepositoryImpl transactions;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    periods = PeriodRepositoryImpl(db);
    transactions = TransactionRepositoryImpl(db);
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
}
