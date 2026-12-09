import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_expense_tracker/data/database/app_database.dart';
import 'package:personal_expense_tracker/data/repositories/period_repository_impl.dart';
import 'package:personal_expense_tracker/data/repositories/transaction_repository_impl.dart';
import 'package:personal_expense_tracker/domain/entities/transaction.dart';
import 'package:personal_expense_tracker/domain/repositories/period_repository.dart';

/// The acceptance scenario from the spec (section 5H), end to end:
/// 1.  Start a period on 5 January.
/// 2.  Income of 10,000 EGP.
/// 3.  Expenses of 4,000 EGP.
/// 4.  Net movement is 6,000 EGP.
/// 5.  Close the period on 11 February.
/// 6.  Start a new period on 12 February.
/// 7.  The new period's net starts at 0.
/// 8.  The real accumulated balance is NOT zeroed.
/// 9.  Record new transactions.
/// 10. Go back to the first period and see all of its data.
/// 11. Both periods' totals are correct.
/// 12. No old data was deleted or changed.
/// 13. (Persistence across restarts is covered by the Drift database
///     itself; this test re-reads everything from the database after
///     each step instead of trusting in-memory state.)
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

  test('acceptance scenario: reset keeps history and real balance', () async {
    // 1. Start a period on 5 January (opening balance 0).
    final first = await periods.createFirstPeriod(
      name: 'الدورة الأولى',
      startDate: DateTime(2026, 1, 5),
      openingBalanceMinor: 0,
    );

    final salaryId = await addCategory('Salary', 'income');
    final foodId = await addCategory('Food', 'expense');

    // 2. Income of 10,000 EGP (= 1,000,000 piasters).
    await transactions.addTransaction(
      type: TransactionType.income,
      amountMinor: 1000000,
      categoryId: salaryId,
      title: 'Salary',
      date: DateTime(2026, 1, 10),
    );
    // 3. Expenses of 4,000 EGP (= 400,000 piasters).
    await transactions.addTransaction(
      type: TransactionType.expense,
      amountMinor: 400000,
      categoryId: foodId,
      title: 'Groceries',
      date: DateTime(2026, 1, 20),
    );

    // 4. Net movement is 6,000 EGP.
    final firstSummary = await periods.getSummary(first.id);
    expect(firstSummary.totalIncomeMinor, 1000000);
    expect(firstSummary.totalExpenseMinor, 400000);
    expect(firstSummary.netMinor, 600000);
    expect(firstSummary.transactionCount, 2);
    expect(await periods.getTotalBalanceMinor(), 600000);

    // 5-6. Close on 11 February, start a new period on 12 February.
    final second = await periods.resetPeriod(
      name: 'الدورة الثانية',
      newStartDate: DateTime(2026, 2, 12),
    );
    final closedFirst = await periods.getPeriodById(first.id);
    expect(closedFirst!.isActive, isFalse);
    expect(closedFirst.endDate, DateTime(2026, 2, 11));
    expect(closedFirst.closingBalanceMinor, 600000);

    // 7. The new period's net starts at 0.
    final secondSummary = await periods.getSummary(second.id);
    expect(secondSummary.netMinor, 0);
    expect(secondSummary.transactionCount, 0);
    // New opening balance = previous closing balance.
    expect(second.openingBalanceMinor, 600000);

    // 8. The real accumulated balance is NOT zeroed.
    expect(await periods.getTotalBalanceMinor(), 600000);

    // 9. Record new transactions in the new period.
    await transactions.addTransaction(
      type: TransactionType.income,
      amountMinor: 500000,
      categoryId: salaryId,
      title: 'Freelance',
      date: DateTime(2026, 2, 15),
    );
    await transactions.addTransaction(
      type: TransactionType.expense,
      amountMinor: 100000,
      categoryId: foodId,
      title: 'Market',
      date: DateTime(2026, 2, 18),
    );
    final secondSummaryAfter = await periods.getSummary(second.id);
    expect(secondSummaryAfter.totalIncomeMinor, 500000);
    expect(secondSummaryAfter.totalExpenseMinor, 100000);
    expect(secondSummaryAfter.netMinor, 400000);
    expect(await periods.getTotalBalanceMinor(), 1000000);

    // 10-11. Go back to the first period: all of its data is intact.
    final firstAgain = await periods.getSummary(first.id);
    expect(firstAgain.totalIncomeMinor, 1000000);
    expect(firstAgain.totalExpenseMinor, 400000);
    expect(firstAgain.netMinor, 600000);
    expect(firstAgain.transactionCount, 2);
    expect(firstAgain.closingBalanceMinor, 600000);

    // 12. No old data was deleted or changed: original dates and
    // period snapshots are untouched.
    final firstTransactions = await transactions.getTransactionsForPeriod(
      first.id,
    );
    expect(firstTransactions, hasLength(2));
    expect(
      firstTransactions.map((t) => t.date),
      containsAll(<DateTime>[DateTime(2026, 1, 10), DateTime(2026, 1, 20)]),
    );
    expect(firstTransactions.every((t) => t.periodId == first.id), isTrue);

    // Exactly one active period, and it is the second one.
    final all = await periods.getAllPeriods();
    expect(all, hasLength(2));
    expect(all.where((p) => p.isActive), hasLength(1));
    expect((await periods.getActivePeriod())!.id, second.id);

    // A late transaction dated inside the closed first period is kept
    // in that period (flagged), and the period is never reopened.
    final late = await transactions.addTransaction(
      type: TransactionType.expense,
      amountMinor: 5000,
      categoryId: foodId,
      title: 'Late receipt',
      date: DateTime(2026, 1, 25),
    );
    expect(late.wasClosedPeriod, isTrue);
    expect(late.transaction.periodId, first.id);
    expect((await periods.getPeriodById(first.id))!.isActive, isFalse);
    expect((await periods.getSummary(first.id)).transactionCount, 3);
    // The late expense also reduces the real total balance:
    // 10,000 - 4,000 + 5,000 - 1,000 - 50 = 9,950 EGP.
    expect(await periods.getTotalBalanceMinor(), 995000);
  });
}
