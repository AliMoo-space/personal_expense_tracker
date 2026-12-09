import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_expense_tracker/data/database/app_database.dart';
import 'package:personal_expense_tracker/data/repositories/budget_repository_impl.dart';
import 'package:personal_expense_tracker/data/repositories/period_repository_impl.dart';
import 'package:personal_expense_tracker/data/repositories/transaction_repository_impl.dart';
import 'package:personal_expense_tracker/domain/entities/category.dart';
import 'package:personal_expense_tracker/domain/entities/transaction.dart';

import '../../test_helpers.dart';

void main() {
  late AppDatabase db;

  Future<void> seedBudgets(AppDatabase db) async {
    final now = DateTime.now();
    final periods = PeriodRepositoryImpl(db);
    await periods.createFirstPeriod(
      name: 'P1',
      startDate: now.subtract(const Duration(days: 10)),
      openingBalanceMinor: 0,
    );
    final foodId = await createTestCategory(
      db,
      name: 'Food',
      type: CategoryType.expense,
    );
    final transportId = await createTestCategory(
      db,
      name: 'Transportation',
      type: CategoryType.expense,
    );
    final salaryId = await createTestCategory(
      db,
      name: 'Salary',
      type: CategoryType.income,
    );
    // A category with no budget yet, for the add-dialog test.
    await createTestCategory(
      db,
      name: 'Shopping',
      type: CategoryType.expense,
    );
    final transactions = TransactionRepositoryImpl(db);
    await transactions.addTransaction(
      type: TransactionType.income,
      amountMinor: 1000000,
      categoryId: salaryId,
      title: 'Salary',
      date: now.subtract(const Duration(days: 9)),
    );
    await transactions.addTransaction(
      type: TransactionType.expense,
      amountMinor: 45000,
      categoryId: foodId,
      title: 'Groceries',
      date: now.subtract(const Duration(days: 5)),
    );
    await transactions.addTransaction(
      type: TransactionType.expense,
      amountMinor: 30000,
      categoryId: transportId,
      title: 'Bus',
      date: now.subtract(const Duration(days: 3)),
    );
    final budgets = BudgetRepositoryImpl(db);
    final period = (await periods.getActivePeriod())!;
    await budgets.setBudget(periodId: period.id, limitMinor: 200000);
    await budgets.setBudget(
      periodId: period.id,
      categoryId: foodId,
      limitMinor: 50000,
    );
    await budgets.setBudget(
      periodId: period.id,
      categoryId: transportId,
      limitMinor: 20000,
    );
  }

  setUp(() async {
    // Pumps the app with the seed; the db is closed in tearDown.
  });

  testWidgets('budgets page shows progress and status warnings',
      (WidgetTester tester) async {
    db = await pumpTestApp(tester, seed: seedBudgets);
    addTearDown(() => tearDownTestApp(db));

    await tester.tap(find.text('الميزانيات'));
    await tester.pumpAndSettle();

    // Overall budget: 75000 of 200000 spent (38%), on track.
    expect(find.text('الميزانية الإجمالية'), findsOneWidget);
    expect(find.text('38%'), findsOneWidget);
    // Food: 45000 of 50000 (90%) — near the limit.
    expect(find.text('اقتربت من الحد'), findsOneWidget);
    // Transportation: 30000 of 20000 (150%) — over budget.
    expect(find.text('تجاوزت الميزانية'), findsOneWidget);
  });

  testWidgets('adding a budget from the dialog saves it',
      (WidgetTester tester) async {
    db = await pumpTestApp(tester, seed: seedBudgets);
    addTearDown(() => tearDownTestApp(db));

    await tester.tap(find.text('الميزانيات'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('ميزانية جديدة'));
    await tester.pumpAndSettle();
    expect(find.text('ميزانية جديدة'), findsWidgets);

    // Pick the Shopping category in the dialog's dropdown.
    await tester.tap(find.byType(DropdownButtonFormField<int?>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Shopping').last);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(EditableText), '500');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(find.text('تم حفظ الميزانية'), findsOneWidget);
    expect(find.text('Shopping'), findsOneWidget);
  });

  testWidgets('budgets page without periods shows an empty state',
      (WidgetTester tester) async {
    db = await pumpTestApp(tester);
    addTearDown(() => tearDownTestApp(db));

    await tester.tap(find.text('الميزانيات'));
    await tester.pumpAndSettle();

    expect(find.text('لا توجد ميزانيات بعد'), findsOneWidget);
  });
}
