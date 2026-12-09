import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_expense_tracker/core/utils/money.dart';
import 'package:personal_expense_tracker/data/database/app_database.dart';
import 'package:personal_expense_tracker/data/repositories/category_repository_impl.dart';
import 'package:personal_expense_tracker/data/repositories/period_repository_impl.dart';
import 'package:personal_expense_tracker/data/repositories/transaction_repository_impl.dart';
import 'package:personal_expense_tracker/domain/entities/transaction.dart';

import '../../test_helpers.dart';

/// Phase 7 gap: the dashboard (§18 widget tests) had no dedicated
/// widget test, and no screen was ever pumped at a real phone size —
/// the test surface is 800x4000 by default, which hides overflow.
void main() {
  late AppDatabase db;

  Future<void> seedPeriodWithTransactions(AppDatabase db) async {
    final periods = PeriodRepositoryImpl(db);
    await periods.createFirstPeriod(
      name: 'P1',
      startDate: DateTime(2026, 1, 5),
      openingBalanceMinor: 1000000,
    );
    final categories = CategoryRepositoryImpl(db);
    await categories.ensureDefaults();
    final foodId = (await categories.getAllCategories())
        .firstWhere((c) => c.name == 'Food')
        .id;
    final salaryId = (await categories.getAllCategories())
        .firstWhere((c) => c.name == 'Salary')
        .id;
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

  tearDown(() async {
    try {
      await tearDownTestApp(db);
    } catch (_) {
      // The app may not have pumped; nothing to tear down.
    }
  });

  testWidgets('dashboard shows the balance hero and period figures',
      (WidgetTester tester) async {
    db = await pumpTestApp(tester, seed: seedPeriodWithTransactions);
    await tester.pumpAndSettle();

    // Opening 1,000,000 + net (1,000,000 − 25,000) = 1,975,000.
    expect(
      find.text(Money.format(1975000, currencyCode: 'EGP')),
      findsOneWidget,
    );
    expect(find.text('P1'), findsOneWidget);
    expect(
      find.text(Money.format(1000000, currencyCode: 'EGP')),
      findsWidgets,
    );
    expect(
      find.text(Money.format(25000, currencyCode: 'EGP')),
      findsWidgets,
    );
    expect(find.text('Lunch'), findsOneWidget);
    expect(find.text('تصفير الدورة المالية'), findsOneWidget);
    expect(find.text('الدورات السابقة'), findsOneWidget);
  });

  testWidgets('dashboard does not overflow on a 360x640 phone screen',
      (WidgetTester tester) async {
    db = await pumpTestApp(tester, seed: seedPeriodWithTransactions);
    await tester.pumpAndSettle();

    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Scroll through the whole dashboard: any overflow anywhere
    // surfaces as a FlutterError on pump.
    final list = find.byType(ListView).first;
    for (var i = 0; i < 6; i++) {
      await tester.drag(list, const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('transactions tab does not overflow on a 360x640 phone screen',
      (WidgetTester tester) async {
    db = await pumpTestApp(tester, seed: seedPeriodWithTransactions);
    await tester.pumpAndSettle();

    await tester.tap(find.text('المعاملات'));
    await tester.pumpAndSettle();

    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final list = find.byType(ListView).first;
    for (var i = 0; i < 4; i++) {
      await tester.drag(list, const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
