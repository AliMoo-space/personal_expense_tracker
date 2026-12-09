import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_expense_tracker/data/database/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('schema creates tables and enforces a single active period', () async {
    final categoryId = await db
        .into(db.categories)
        .insert(
          CategoriesCompanion.insert(
            name: 'Food',
            type: 'expense',
            icon: 'restaurant',
            color: 0xFF0F766E,
          ),
        );
    expect(categoryId, greaterThan(0));

    final periodId = await db
        .into(db.financialPeriods)
        .insert(
          FinancialPeriodsCompanion.insert(
            name: 'Period 1',
            startDate: DateTime(2026, 1, 5),
            openingBalance: const Value<int>(0),
          ),
        );
    expect(periodId, greaterThan(0));

    // A second active period must fail (partial unique index).
    await expectLater(
      () => db
          .into(db.financialPeriods)
          .insert(
            FinancialPeriodsCompanion.insert(
              name: 'Period 2',
              startDate: DateTime(2026, 2, 12),
              openingBalance: const Value<int>(0),
            ),
          ),
      throwsA(isA<SqliteException>()),
    );

    final periods = await db.select(db.financialPeriods).get();
    expect(periods, hasLength(1));
    expect(periods.first.name, 'Period 1');

    // A transaction linked to the category and period can be stored.
    final transactionId = await db
        .into(db.transactions)
        .insert(
          TransactionsCompanion.insert(
            type: 'expense',
            amountMinor: 400000,
            categoryId: categoryId,
            periodId: Value<int?>(periodId),
            title: 'Groceries',
            date: DateTime(2026, 1, 10),
          ),
        );
    expect(transactionId, greaterThan(0));
  });
}
