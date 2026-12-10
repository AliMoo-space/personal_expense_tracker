import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_expense_tracker/core/utils/money.dart';
import 'package:personal_expense_tracker/data/database/app_database.dart';
import 'package:personal_expense_tracker/data/repositories/period_repository_impl.dart';
import 'package:personal_expense_tracker/data/repositories/transaction_repository_impl.dart';
import 'package:personal_expense_tracker/domain/entities/category.dart';
import 'package:personal_expense_tracker/domain/entities/transaction.dart';

import '../../test_helpers.dart';

/// Phase 7 gap: the dashboard (§18 widget tests) had no dedicated
/// widget test, and no screen was ever pumped at a real phone size —
/// the test surface is 800x4000 by default, which hides overflow.
/// The greeting the header shows for the current device time:
/// morning before noon, evening from noon (decision D2).
String expectedGreetingAr() =>
    DateTime.now().hour < 12 ? 'صباح الخير' : 'مساء الخير';

String expectedGreetingEn() =>
    DateTime.now().hour < 12 ? 'Good morning' : 'Good evening';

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

    // In-body header (Phase 3): app name + time-based greeting +
    // "ملخص أموالك", no AppBar title.
    expect(find.text('تتبّع المصاريف'), findsOneWidget);
    expect(find.text(expectedGreetingAr()), findsOneWidget);
    expect(find.text('ملخص أموالك'), findsOneWidget);
    // Hero label is "الرصيد الفعلي" (D5), never the old label.
    expect(find.text('الرصيد الفعلي'), findsOneWidget);
    expect(find.text('الرصيد الإجمالي'), findsNothing);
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

  testWidgets('header and hero appear on the first-run welcome too',
      (WidgetTester tester) async {
    db = await pumpTestApp(tester);
    await tester.pumpAndSettle();

    expect(find.text('تتبّع المصاريف'), findsOneWidget);
    expect(find.text(expectedGreetingAr()), findsOneWidget);
    expect(find.text('ملخص أموالك'), findsOneWidget);
    expect(find.text('ابدأ تتبّع مصروفك'), findsOneWidget);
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

  testWidgets('dashboard in English (LTR) shows the header and hero',
      (WidgetTester tester) async {
    db = await pumpTestApp(
      tester,
      seed: seedPeriodWithTransactions,
      localeCode: 'en',
    );
    await tester.pumpAndSettle();

    expect(find.text('Expense Tracker'), findsOneWidget);
    expect(find.text(expectedGreetingEn()), findsOneWidget);
    expect(find.text('Money summary'), findsOneWidget);
    expect(find.text('Actual balance'), findsOneWidget);
    expect(find.text('Total balance'), findsNothing);
    expect(find.text('P1'), findsOneWidget);
    expect(find.text('Lunch'), findsOneWidget);

    // LTR layout does not overflow on a 360x640 phone screen.
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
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

  testWidgets('wiping all data from settings returns to the first-run '
      'welcome', (WidgetTester tester) async {
    db = await pumpTestApp(tester, seed: seedPeriodWithTransactions);
    await tester.pumpAndSettle();
    expect(find.text('Lunch'), findsOneWidget);

    await tester.tap(find.text('الإعدادات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إدارة البيانات').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('مسح كل البيانات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('امسح كل حاجة'));
    await tester.pumpAndSettle();

    expect(find.text('تم مسح كل البيانات'), findsOneWidget);
    // The app is back on the home tab, in its first-run state.
    expect(find.text('ابدأ تتبّع مصروفك'), findsOneWidget);
    expect(find.text('Lunch'), findsNothing);
  });

  testWidgets('first run shows a designed welcome, not a blank screen',
      (WidgetTester tester) async {
    db = await pumpTestApp(tester);
    await tester.pumpAndSettle();

    // One line explaining the idea, and a large button to start.
    expect(find.text('ابدأ تتبّع مصروفك'), findsOneWidget);
    expect(find.textContaining('دورات مالية'), findsOneWidget);
    expect(find.text('ابدأ دورتك المالية الأولى'), findsOneWidget);
    // No chart, no empty list — the welcome is the whole screen.
    expect(find.byType(BarChart), findsNothing);
  });

  testWidgets('a period with no transactions shows a designed zero state',
      (WidgetTester tester) async {
    Future<void> seedPeriodOnly(AppDatabase db) async {
      await PeriodRepositoryImpl(db).createFirstPeriod(
        name: 'P1',
        startDate: DateTime(2026, 1, 5),
        openingBalanceMinor: 1000000,
      );
    }

    db = await pumpTestApp(tester, seed: seedPeriodOnly);
    await tester.pumpAndSettle();

    // The hero and the opening balance are visible, and the zero
    // state invites the first transaction instead of an empty chart.
    expect(
      find.text(Money.format(1000000, currencyCode: 'EGP')),
      findsWidgets,
    );
    expect(find.text('لسه مفيش معاملات'), findsOneWidget);
    expect(find.text('أضف أول معاملة'), findsOneWidget);
    expect(find.byType(BarChart), findsNothing);
    expect(find.text('آخر المعاملات'), findsNothing);

    // The invitation opens the add form.
    await tester.tap(find.text('أضف أول معاملة'));
    await tester.pumpAndSettle();
    expect(find.text('إضافة معاملة'), findsOneWidget);
  });
}
