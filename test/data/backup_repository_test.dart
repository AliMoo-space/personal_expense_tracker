import 'package:drift/drift.dart' hide isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_expense_tracker/data/database/app_database.dart';
import 'package:personal_expense_tracker/data/repositories/backup_repository_impl.dart';
import 'package:personal_expense_tracker/data/repositories/period_repository_impl.dart';
import 'package:personal_expense_tracker/data/repositories/savings_repository_impl.dart';
import 'package:personal_expense_tracker/data/repositories/settings_repository_impl.dart';
import 'package:personal_expense_tracker/data/repositories/transaction_repository_impl.dart';
import 'package:personal_expense_tracker/domain/entities/backup.dart';
import 'package:personal_expense_tracker/domain/entities/transaction.dart';
import 'package:personal_expense_tracker/domain/services/backup_codec.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // This test intentionally opens two in-memory databases in one
  // test (export from one, import into another); silence Drift's
  // multiple-database warning, which is only a debug-build notice.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late BackupRepositoryImpl backup;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('currency', 'USD');
    db = AppDatabase.forTesting(NativeDatabase.memory());
    backup = BackupRepositoryImpl(db, SettingsRepositoryImpl(prefs));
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

  Future<int> addPaymentMethod(String name, String type) => db
      .into(db.paymentMethods)
      .insert(PaymentMethodsCompanion.insert(name: name, type: type));

  /// Seeds two periods, transactions in both, a budget, a savings
  /// goal with a deposit, a recurring rule with one occurrence, and
  /// a payment method. Returns the ids needed by later assertions.
  Future<Map<String, int>> seed() async {
    final periods = PeriodRepositoryImpl(db);
    final transactions = TransactionRepositoryImpl(db);
    final savings = SavingsRepositoryImpl(db);
    final first = await periods.createFirstPeriod(
      name: 'Jan',
      startDate: DateTime(2026, 1, 5),
      openingBalanceMinor: 1000000,
    );
    final foodId = await addCategory('Food', 'expense');
    final salaryId = await addCategory('Salary', 'income');
    final cashId = await addPaymentMethod('Cash', 'cash');
    await transactions.addTransaction(
      type: TransactionType.income,
      amountMinor: 1000000,
      categoryId: salaryId,
      title: 'Salary',
      date: DateTime(2026, 1, 6),
      paymentMethodId: cashId,
    );
    await transactions.addTransaction(
      type: TransactionType.expense,
      amountMinor: 400000,
      categoryId: foodId,
      title: 'Groceries',
      date: DateTime(2026, 1, 7),
    );
    final second = await periods.resetPeriod(
      name: 'Feb',
      newStartDate: DateTime(2026, 2, 12),
    );
    await transactions.addTransaction(
      type: TransactionType.expense,
      amountMinor: 50000,
      categoryId: foodId,
      title: 'Bus',
      date: DateTime(2026, 2, 15),
    );
    await db
        .into(db.budgets)
        .insert(
          BudgetsCompanion.insert(
            periodId: first.id,
            categoryId: Value<int>(foodId),
            limitMinor: 500000,
          ),
        );
    final goal = await savings.createGoal(
      name: 'Phone',
      targetMinor: 2000000,
    );
    await savings.deposit(goalId: goal.id, amountMinor: 500000);
    final recurringId = await db
        .into(db.recurringTransactions)
        .insert(
          RecurringTransactionsCompanion.insert(
            type: 'expense',
            title: 'Rent',
            amountMinor: 300000,
            categoryId: foodId,
            frequency: 'monthly',
            startDate: DateTime(2026, 1, 5),
          ),
        );
    await db
        .into(db.recurringOccurrences)
        .insert(
          RecurringOccurrencesCompanion.insert(
            recurringId: recurringId,
            dueDate: DateTime(2026, 1, 5),
          ),
        );
    return <String, int>{
      'firstPeriod': first.id,
      'secondPeriod': second.id,
      'food': foodId,
      'salary': salaryId,
      'cash': cashId,
      'goal': goal.id,
      'recurring': recurringId,
    };
  }

  Future<int> count(TableInfo<Table, dynamic> table) async =>
      (await db.select(table).get()).length;

  test('export then import restores every table and the settings',
      () async {
    final ids = await seed();
    final document = await backup.exportBackup();
    expect(document.periods.length, 2);
    expect(document.transactions.length, 3);
    expect(document.settings['currencyCode'], 'USD');

    // Import into a fresh, empty database with different settings.
    SharedPreferences.setMockInitialValues(<String, Object>{
      'currency': 'EGP',
    });
    final prefs2 = await SharedPreferences.getInstance();
    final db2 = AppDatabase.forTesting(NativeDatabase.memory());
    final backup2 = BackupRepositoryImpl(db2, SettingsRepositoryImpl(prefs2));
    addTearDown(() async => db2.close());
    await backup2.importBackup(
      BackupCodec.decode(BackupCodec.encode(document)),
    );

    expect(await count(db2.financialPeriods), 2);
    expect(await count(db2.transactions), 3);
    expect(await count(db2.categories), 2);
    expect(await count(db2.budgets), 1);
    expect(await count(db2.savingsGoals), 1);
    expect(await count(db2.goalMovements), 1);
    expect(await count(db2.recurringTransactions), 1);
    expect(await count(db2.recurringOccurrences), 1);
    expect(await count(db2.paymentMethods), 1);
    // Relationships survived with the original ids.
    final txs = await db2.select(db2.transactions).get();
    final salary = txs.firstWhere((t) => t.title == 'Salary');
    expect(salary.amountMinor, 1000000);
    expect(salary.categoryId, ids['salary']);
    expect(salary.periodId, ids['firstPeriod']);
    final bus = txs.firstWhere((t) => t.title == 'Bus');
    expect(bus.periodId, ids['secondPeriod']);
    // The second period is still the single active one.
    final periods = await db2.select(db2.financialPeriods).get();
    expect(
      periods.where((p) => p.status == 'active').length,
      1,
    );
    expect(
      periods.firstWhere((p) => p.status == 'active').id,
      ids['secondPeriod'],
    );
    // Totals survived: 1,000,000 opening + 1,000,000 income
    // - 450,000 expenses.
    final periodsRepo = PeriodRepositoryImpl(db2);
    expect(await periodsRepo.getTotalBalanceMinor(), 1550000);
    // Settings were restored from the backup, not the fresh prefs.
    expect(prefs2.getString('currency'), 'USD');
  });

  test('a failed import leaves the current data untouched', () async {
    await seed();
    final document = await backup.exportBackup();
    // Two categories with the same (name, type) pass the codec
    // (it only checks duplicate ids) but violate the database's
    // unique index — the restore must roll back completely.
    final tampered = BackupDocument(
      schemaVersion: document.schemaVersion,
      appId: document.appId,
      exportedAt: document.exportedAt,
      settings: document.settings,
      periods: document.periods,
      transactions: document.transactions,
      categories: <Map<String, dynamic>>[
        ...document.categories,
        <String, dynamic>{
          'id': 99,
          'name': 'Food',
          'type': 'expense',
          'icon': 'circle',
          'color': 1,
          'isDefault': false,
          'createdAt': '2026-01-05T00:00:00.000',
        },
      ],
      budgets: document.budgets,
      savingsGoals: document.savingsGoals,
      goalMovements: document.goalMovements,
      recurringTransactions: document.recurringTransactions,
      recurringOccurrences: document.recurringOccurrences,
      paymentMethods: document.paymentMethods,
      appSettings: document.appSettings,
    );
    await expectLater(
      () => backup.importBackup(tampered),
      throwsA(anything),
    );
    expect(await count(db.transactions), 3);
    expect(await count(db.categories), 2);
    expect(await count(db.financialPeriods), 2);
    final periodsRepo = PeriodRepositoryImpl(db);
    expect(await periodsRepo.getTotalBalanceMinor(), 1550000);
  });

  test('CSV exports contain headers and resolved names', () async {
    await seed();
    final txCsv = await backup.exportTransactionsCsv();
    expect(
      txCsv.split('\n').first,
      'id,date,time,type,title,description,category,payment_method,period,amount_minor,amount,currency,notes',
    );
    expect(txCsv, contains('Salary'));
    expect(txCsv, contains('Food'));
    expect(txCsv, contains('Cash'));
    expect(txCsv, contains('Jan'));
    expect(txCsv, contains('10000.00'));
    final periodsCsv = await backup.exportPeriodsCsv();
    expect(
      periodsCsv.split('\n').first,
      'id,name,start_date,end_date,status,opening_balance_minor,income_minor,expense_minor,net_minor,transaction_count',
    );
    expect(periodsCsv, contains('Jan'));
    expect(periodsCsv, contains('Feb'));
  });

  test('clearAllData empties every data table but keeps the settings',
      () async {
    await seed();
    expect(await count(db.financialPeriods), 2);
    expect(await count(db.transactions), 3);
    expect(await count(db.categories), 2);
    expect(await count(db.budgets), 1);
    expect(await count(db.savingsGoals), 1);
    expect(await count(db.goalMovements), 1);
    expect(await count(db.recurringTransactions), 1);
    expect(await count(db.recurringOccurrences), 1);
    expect(await count(db.paymentMethods), 1);

    await backup.clearAllData();

    expect(await count(db.financialPeriods), 0);
    expect(await count(db.transactions), 0);
    expect(await count(db.categories), 0);
    expect(await count(db.budgets), 0);
    expect(await count(db.savingsGoals), 0);
    expect(await count(db.goalMovements), 0);
    expect(await count(db.recurringTransactions), 0);
    expect(await count(db.recurringOccurrences), 0);
    expect(await count(db.paymentMethods), 0);
    // Settings survive the wipe: currency is still USD.
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('currency'), 'USD');
    expect(await PeriodRepositoryImpl(db).getTotalBalanceMinor(), 0);
  });
}
