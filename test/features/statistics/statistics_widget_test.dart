import 'package:flutter_test/flutter_test.dart';
import 'package:personal_expense_tracker/data/database/app_database.dart';
import 'package:personal_expense_tracker/data/repositories/category_repository_impl.dart';
import 'package:personal_expense_tracker/data/repositories/period_repository_impl.dart';
import 'package:personal_expense_tracker/data/repositories/transaction_repository_impl.dart';
import 'package:personal_expense_tracker/domain/entities/transaction.dart';

import '../../test_helpers.dart';

void main() {
  late AppDatabase db;

  Future<void> seedTwoPeriods(AppDatabase db) async {
    final now = DateTime.now();
    final periods = PeriodRepositoryImpl(db);
    await periods.createFirstPeriod(
      name: 'P1',
      startDate: now.subtract(const Duration(days: 30)),
      openingBalanceMinor: 100000,
    );
    final categories = CategoryRepositoryImpl(db);
    await categories.ensureDefaults();
    final all = await categories.getAllCategories();
    final foodId = all.firstWhere((c) => c.name == 'Food').id;
    final salaryId = all.firstWhere((c) => c.name == 'Salary').id;
    final transactions = TransactionRepositoryImpl(db);
    await transactions.addTransaction(
      type: TransactionType.income,
      amountMinor: 500000,
      categoryId: salaryId,
      title: 'Salary P1',
      date: now.subtract(const Duration(days: 28)),
    );
    await transactions.addTransaction(
      type: TransactionType.expense,
      amountMinor: 40000,
      categoryId: foodId,
      title: 'Groceries P1',
      date: now.subtract(const Duration(days: 25)),
    );
    await periods.resetPeriod(
      name: 'P2',
      newStartDate: now.subtract(const Duration(days: 10)),
    );
    await transactions.addTransaction(
      type: TransactionType.income,
      amountMinor: 600000,
      categoryId: salaryId,
      title: 'Salary P2',
      date: now.subtract(const Duration(days: 9)),
    );
    await transactions.addTransaction(
      type: TransactionType.expense,
      amountMinor: 25000,
      categoryId: foodId,
      title: 'Groceries P2',
      date: now.subtract(const Duration(days: 5)),
    );
    final transportId = all
        .firstWhere((c) => c.name == 'Transportation')
        .id;
    await transactions.addTransaction(
      type: TransactionType.expense,
      amountMinor: 10000,
      categoryId: transportId,
      title: 'Bus P2',
      date: now.subtract(const Duration(days: 3)),
    );
  }

  Future<void> seedPeriodOnly(AppDatabase db) async {
    final periods = PeriodRepositoryImpl(db);
    await periods.createFirstPeriod(
      name: 'P1',
      startDate: DateTime.now().subtract(const Duration(days: 10)),
      openingBalanceMinor: 0,
    );
  }

  testWidgets('statistics page shows charts, comparison and savings',
      (WidgetTester tester) async {
    db = await pumpTestApp(tester, seed: seedTwoPeriods);
    addTearDown(() => tearDownTestApp(db));

    await tester.tap(find.text('الإحصائيات'));
    await tester.pumpAndSettle();

    expect(find.text('الدخل مقابل المصروفات'), findsOneWidget);
    expect(find.text('متوسط الإنفاق اليومي'), findsOneWidget);
    expect(find.text('أعلى التصنيفات إنفاقًا'), findsOneWidget);
    expect(find.text('Food'), findsOneWidget);
    // Comparison with the previous period (P1 exists).
    expect(find.text('مقارنة بالدورة السابقة'), findsOneWidget);
    // No savings goals yet — honest zero state, no fake numbers.
    expect(find.text('إجمالي الادخار'), findsOneWidget);
    expect(find.text('لا توجد أهداف ادخار بعد.'), findsOneWidget);

    // Switching granularity recomputes the chart.
    await tester.tap(find.text('أسبوعي'));
    await tester.pumpAndSettle();
    expect(find.text('الدخل مقابل المصروفات'), findsOneWidget);
  });

  testWidgets('statistics page with no transactions shows an empty state',
      (WidgetTester tester) async {
    db = await pumpTestApp(tester, seed: seedPeriodOnly);
    addTearDown(() => tearDownTestApp(db));

    await tester.tap(find.text('الإحصائيات'));
    await tester.pumpAndSettle();

    expect(find.text('لا توجد معاملات في هذه الدورة.'), findsOneWidget);
  });

  testWidgets('statistics page without periods shows an empty state',
      (WidgetTester tester) async {
    db = await pumpTestApp(tester);
    addTearDown(() => tearDownTestApp(db));

    await tester.tap(find.text('الإحصائيات'));
    await tester.pumpAndSettle();

    expect(find.text('لا توجد بيانات للتحليل بعد'), findsOneWidget);
  });
}
