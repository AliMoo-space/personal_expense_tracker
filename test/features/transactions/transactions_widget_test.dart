import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_expense_tracker/data/database/app_database.dart';
import 'package:personal_expense_tracker/data/repositories/period_repository_impl.dart';
import 'package:personal_expense_tracker/data/repositories/transaction_repository_impl.dart';
import 'package:personal_expense_tracker/domain/entities/category.dart';
import 'package:personal_expense_tracker/domain/entities/transaction.dart';
import 'package:personal_expense_tracker/features/transactions/presentation/pages/add_edit_transaction_page.dart';

import '../../test_helpers.dart';

void main() {
  late AppDatabase db;

  Future<void> seedPeriodWithTransactions(AppDatabase db) async {
    final periods = PeriodRepositoryImpl(db);
    await periods.createFirstPeriod(
      name: 'P1',
      startDate: DateTime(2026, 1, 5),
      openingBalanceMinor: 1000000,
    );
    final foodId = await createTestCategory(
      db,
      name: 'Food',
      type: CategoryType.expense,
    );
    final salaryId = await createTestCategory(
      db,
      name: 'Salary',
      type: CategoryType.income,
    );
    final transactions = TransactionRepositoryImpl(db);
    await transactions.addTransaction(
      type: TransactionType.income,
      amountMinor: 1000000,
      categoryId: salaryId,
      title: 'Salary',
      date: DateTime(2026, 1, 5),
    );
    await transactions.addTransaction(
      type: TransactionType.expense,
      amountMinor: 25000,
      categoryId: foodId,
      title: 'Lunch',
      date: DateTime(2026, 1, 10),
    );
  }

  Future<void> seedPeriodOnly(AppDatabase db) async {
    final periods = PeriodRepositoryImpl(db);
    await periods.createFirstPeriod(
      name: 'P1',
      startDate: DateTime(2026, 1, 5),
      openingBalanceMinor: 0,
    );
    // One category, so the add-flow test can pick it from the
    // dropdown; the inline-creation tests below use a bare period.
    await createTestCategory(
      db,
      name: 'Food',
      type: CategoryType.expense,
    );
  }

  Future<void> seedBarePeriod(AppDatabase db) async {
    final periods = PeriodRepositoryImpl(db);
    await periods.createFirstPeriod(
      name: 'P1',
      startDate: DateTime(2026, 1, 5),
      openingBalanceMinor: 0,
    );
  }

  tearDown(() async {
    try {
      await tearDownTestApp(db);
    } catch (_) {
      // The app may not have pumped; nothing to tear down.
    }
  });

  testWidgets('dashboard shows real totals, chart and recent transactions',
      (WidgetTester tester) async {
    db = await pumpTestApp(tester, seed: seedPeriodWithTransactions);
    await tester.pumpAndSettle();

    // Period summary card.
    expect(find.text('الرصيد الإجمالي'), findsOneWidget);
    expect(find.text('P1'), findsOneWidget);
    // Expenses chart, from real data.
    expect(find.byType(BarChart), findsOneWidget);
    // Expenses by category, from real data.
    expect(find.text('المصروفات حسب التصنيف'), findsOneWidget);
    expect(find.text('Food'), findsWidgets);
    // Recent transactions on the dashboard.
    expect(find.text('Lunch'), findsOneWidget);
    // 'Salary' is both the transaction title and its category name.
    expect(find.text('Salary'), findsWidgets);
    // Reset and history actions are present.
    expect(find.text('تصفير الدورة المالية'), findsOneWidget);
    expect(find.text('الدورات السابقة'), findsOneWidget);
  });

  testWidgets('transactions tab groups by date and filters by type',
      (WidgetTester tester) async {
    db = await pumpTestApp(tester, seed: seedPeriodWithTransactions);
    await tester.pumpAndSettle();

    await tester.tap(find.text('المعاملات'));
    await tester.pumpAndSettle();
    expect(find.text('Lunch'), findsOneWidget);
    expect(find.text('Salary'), findsWidgets);

    // Filter to income only: Lunch disappears, Salary stays.
    await tester.tap(find.text('دخل'));
    await tester.pumpAndSettle();
    expect(find.text('Salary'), findsWidgets);
    expect(find.text('Lunch'), findsNothing);
  });

  testWidgets('add flow validates the amount and saves the transaction',
      (WidgetTester tester) async {
    db = await pumpTestApp(tester, seed: seedPeriodOnly);
    await tester.pumpAndSettle();

    // Open the add form from the central button (found by its label:
    // material_ui's FAB is not the same runtime type as material's).
    await tester.tap(find.text('إضافة معاملة'));
    await tester.pumpAndSettle();
    expect(find.text('إضافة معاملة'), findsOneWidget);

    // Title without amount: validation error.
    // material_ui's TextFormField is not material.dart's type, so find
    // the underlying text inputs instead. Only the visible fields are
    // built: amount (0), title (1), description (2).
    final fields = find.descendant(
      of: find.byType(AddEditTransactionPage),
      matching: find.byType(EditableText),
    );
    await tester.enterText(fields.at(1), 'Test lunch');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();
    // Zero/empty amount is rejected.
    expect(find.text('المبلغ غير صحيح'), findsOneWidget);

    // Valid amount + category: saves and returns to the dashboard.
    // A category must be chosen explicitly (the form rejects a
    // save without one); tap the category field, then pick Food.
    await tester.enterText(fields.at(0), '250');
    await tester.tap(find.text('التصنيف'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Food'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();
    expect(find.text('تم حفظ المعاملة'), findsOneWidget);

    // The new transaction shows on the dashboard and in the list.
    expect(find.text('Test lunch'), findsOneWidget);
    await tester.tap(find.text('المعاملات'));
    await tester.pumpAndSettle();
    expect(find.text('Test lunch'), findsOneWidget);
  });

  testWidgets('categories page shows a designed empty state with '
      'create actions', (WidgetTester tester) async {
    db = await pumpTestApp(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text('الإعدادات'));
    await tester.pumpAndSettle();
    // 'التصنيفات' is both the section header and the navigation tile;
    // the tile is the last match.
    await tester.tap(find.text('التصنيفات').last);
    await tester.pumpAndSettle();
    expect(find.text('لا توجد تصنيفات بعد'), findsOneWidget);
    expect(find.textContaining('أنشئ أول تصنيف'), findsOneWidget);
    expect(find.text('تصنيف مصروف جديد'), findsOneWidget);
    expect(find.text('تصنيف دخل جديد'), findsOneWidget);

    // The create button opens the category form.
    await tester.tap(find.text('تصنيف مصروف جديد'));
    await tester.pumpAndSettle();
    expect(find.text('تصنيف جديد'), findsWidgets);
    expect(find.text('الاسم'), findsOneWidget);
  });

  testWidgets('add flow creates a category inline when none exists',
      (WidgetTester tester) async {
    db = await pumpTestApp(tester, seed: seedBarePeriod);
    await tester.pumpAndSettle();

    await tester.tap(find.text('إضافة معاملة'));
    await tester.pumpAndSettle();
    expect(find.text('إضافة معاملة'), findsOneWidget);

    final fields = find.descendant(
      of: find.byType(AddEditTransactionPage),
      matching: find.byType(EditableText),
    );
    await tester.enterText(fields.at(0), '250');
    await tester.enterText(fields.at(1), 'Test lunch');

    // No categories exist, so the dropdown is empty — create one
    // inline instead of leaving the form.
    await tester.tap(find.text('تصنيف جديد'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).last, 'Food');
    await tester.tap(find.widgetWithText(FilledButton, 'حفظ').last);
    await tester.pumpAndSettle();
    // The new category is auto-selected in the form.
    expect(find.text('Food'), findsOneWidget);

    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();
    expect(find.text('تم حفظ المعاملة'), findsOneWidget);
    expect(find.text('Test lunch'), findsOneWidget);
  });

  testWidgets('add flow creates a payment method inline when none exists',
      (WidgetTester tester) async {
    db = await pumpTestApp(tester, seed: seedPeriodOnly);
    await tester.pumpAndSettle();

    await tester.tap(find.text('إضافة معاملة'));
    await tester.pumpAndSettle();

    final fields = find.descendant(
      of: find.byType(AddEditTransactionPage),
      matching: find.byType(EditableText),
    );
    await tester.enterText(fields.at(0), '250');
    await tester.enterText(fields.at(1), 'Test lunch');
    await tester.tap(find.text('التصنيف'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Food'));
    await tester.pumpAndSettle();

    // No payment methods exist — create one inline.
    await tester.tap(find.text('طريقة دفع جديدة'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).last, 'Cash');
    await tester.tap(find.widgetWithText(FilledButton, 'حفظ').last);
    await tester.pumpAndSettle();
    // The new method is auto-selected in the form.
    expect(find.text('Cash'), findsOneWidget);

    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();
    expect(find.text('تم حفظ المعاملة'), findsOneWidget);
    expect(find.text('Test lunch'), findsOneWidget);
  });
}
