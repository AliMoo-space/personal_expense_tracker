import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_expense_tracker/data/database/app_database.dart';
import 'package:personal_expense_tracker/data/repositories/period_repository_impl.dart';
import 'package:personal_expense_tracker/data/repositories/transaction_repository_impl.dart';
import 'package:personal_expense_tracker/domain/entities/category.dart';
import 'package:personal_expense_tracker/domain/entities/transaction.dart';

import '../../test_helpers.dart';

/// Phase 7 gap: §18 calls for widget tests of Financial History and
/// Start New Financial Period, but only the periods cubit was tested.
/// These tests drive the real screens: history lists both periods,
/// the reset screen shows the current summary and its impact preview,
/// and the empty state opens the first-period form.
void main() {
  late AppDatabase db;

  Future<void> seedTwoPeriods(AppDatabase db) async {
    final periods = PeriodRepositoryImpl(db);
    await periods.createFirstPeriod(
      name: 'P1',
      startDate: DateTime(2026, 1, 5),
      openingBalanceMinor: 0,
    );
    final salaryId = await createTestCategory(
      db,
      name: 'Salary',
      type: CategoryType.income,
    );
    await TransactionRepositoryImpl(db).addTransaction(
      type: TransactionType.income,
      amountMinor: 1000000,
      categoryId: salaryId,
      title: 'Salary',
      date: DateTime(2026, 1, 5),
    );
    await periods.resetPeriod(
      name: 'P2',
      newStartDate: DateTime(2026, 2, 12),
    );
  }

  Future<void> seedOnePeriod(AppDatabase db) async {
    final periods = PeriodRepositoryImpl(db);
    await periods.createFirstPeriod(
      name: 'P1',
      startDate: DateTime(2026, 1, 5),
      openingBalanceMinor: 0,
    );
    final salaryId = await createTestCategory(
      db,
      name: 'Salary',
      type: CategoryType.income,
    );
    await TransactionRepositoryImpl(db).addTransaction(
      type: TransactionType.income,
      amountMinor: 1000000,
      categoryId: salaryId,
      title: 'Salary',
      date: DateTime(2026, 1, 5),
    );
  }

  Future<void> seedOneEmptyPeriod(AppDatabase db) async {
    final periods = PeriodRepositoryImpl(db);
    await periods.createFirstPeriod(
      name: 'P1',
      startDate: DateTime(2026, 1, 5),
      openingBalanceMinor: 50000,
    );
  }

  Future<void> seedTwoEmptyPeriods(AppDatabase db) async {
    final periods = PeriodRepositoryImpl(db);
    await periods.createFirstPeriod(
      name: 'P1',
      startDate: DateTime(2026, 1, 5),
      openingBalanceMinor: 50000,
    );
    await periods.resetPeriod(
      name: 'P2',
      newStartDate: DateTime(2026, 2, 12),
    );
  }

  Future<void> openHistory(WidgetTester tester) async {
    await tester.tap(find.text('الدورات السابقة'));
    await tester.pumpAndSettle();
    expect(find.text('سجل الدورات المالية'), findsOneWidget);
  }

  Future<void> openPeriodMenu(
    WidgetTester tester, {
    required String action,
  }) async {
    await tester.tap(find.byIcon(Icons.more_vert).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(action));
    await tester.pumpAndSettle();
  }

  tearDown(() async {
    try {
      await tearDownTestApp(db);
    } catch (_) {
      // The app may not have pumped; nothing to tear down.
    }
  });

  testWidgets('financial history lists the closed and active periods',
      (WidgetTester tester) async {
    db = await pumpTestApp(tester, seed: seedTwoPeriods);
    await tester.pumpAndSettle();

    await tester.tap(find.text('الدورات السابقة'));
    await tester.pumpAndSettle();

    expect(find.text('سجل الدورات المالية'), findsOneWidget);
    expect(find.text('P1'), findsOneWidget);
    expect(find.text('P2'), findsOneWidget);
  });

  testWidgets('reset screen shows the current summary and impact preview',
      (WidgetTester tester) async {
    db = await pumpTestApp(tester, seed: seedOnePeriod);
    await tester.pumpAndSettle();

    await tester.tap(find.text('تصفير الدورة المالية'));
    await tester.pumpAndSettle();

    expect(find.text('P1'), findsWidgets);
    expect(find.text('تأثير التصفير'), findsOneWidget);
    expect(find.text('تأكيد التصفير'), findsOneWidget);
  });

  testWidgets('empty state opens the first-period form',
      (WidgetTester tester) async {
    db = await pumpTestApp(tester);
    await tester.pumpAndSettle();

    expect(find.text('ابدأ تتبّع مصروفك'), findsOneWidget);
    await tester.tap(find.text('ابدأ دورتك المالية الأولى'));
    await tester.pumpAndSettle();

    // Both the button and the form's title carry the same text.
    expect(find.text('ابدأ دورتك المالية الأولى'), findsWidgets);
  });

  testWidgets('deleting the empty active period returns to the welcome',
      (WidgetTester tester) async {
    db = await pumpTestApp(tester, seed: seedOneEmptyPeriod);
    await tester.pumpAndSettle();

    await openHistory(tester);
    expect(find.text('P1'), findsOneWidget);
    await openPeriodMenu(tester, action: 'حذف');

    // Two-step confirmation: the dialog names what goes, and warns
    // that this is the active period.
    expect(find.text('حذف الدورة؟'), findsOneWidget);
    expect(find.textContaining('الدورة النشطة'), findsOneWidget);
    await tester.tap(find.text('حذف').last);
    await tester.pumpAndSettle();

    // The period is gone and the history is empty.
    expect(find.text('P1'), findsNothing);
    expect(find.text('لا توجد دورات مالية'), findsOneWidget);

    // Back home: no active period, so the first-run welcome is back.
    // (Material back button, not Cupertino: pageBack() looks for the
    // Cupertino one and finds none.)
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('ابدأ تتبّع مصروفك'), findsOneWidget);
  });

  testWidgets('deleting a period with transactions is blocked',
      (WidgetTester tester) async {
    db = await pumpTestApp(tester, seed: seedOnePeriod);
    await tester.pumpAndSettle();

    await openHistory(tester);
    expect(find.text('P1'), findsOneWidget);
    await openPeriodMenu(tester, action: 'حذف');

    // No confirm button: the dialog explains why the delete is
    // refused instead of deleting anything.
    expect(find.text('لا يمكن حذف هذه الدورة'), findsOneWidget);
    expect(find.textContaining('1 معاملة'), findsOneWidget);
    expect(find.text('حذف'), findsNothing);
    await tester.tap(find.text('إغلاق'));
    await tester.pumpAndSettle();

    expect(find.text('P1'), findsOneWidget);
  });

  testWidgets('deleting an empty closed period keeps the active one',
      (WidgetTester tester) async {
    db = await pumpTestApp(tester, seed: seedTwoEmptyPeriods);
    await tester.pumpAndSettle();

    await openHistory(tester);
    expect(find.text('P1'), findsOneWidget);
    expect(find.text('P2'), findsOneWidget);
    // Newest first: P2 is on top, P1 (closed, empty) is the second
    // tile, so its menu is the last one on the page.
    await tester.tap(find.byIcon(Icons.more_vert).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('حذف'));
    await tester.pumpAndSettle();

    expect(find.text('حذف الدورة؟'), findsOneWidget);
    await tester.tap(find.text('حذف').last);
    await tester.pumpAndSettle();

    expect(find.text('P1'), findsNothing);
    expect(find.text('P2'), findsOneWidget);
  });

  testWidgets('renaming a period changes only its name',
      (WidgetTester tester) async {
    db = await pumpTestApp(tester, seed: seedOneEmptyPeriod);
    await tester.pumpAndSettle();

    await openHistory(tester);
    await openPeriodMenu(tester, action: 'تعديل اسم الدورة');

    expect(find.text('تعديل اسم الدورة'), findsWidgets);
    await tester.enterText(find.byType(TextFormField), 'يناير');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(find.text('يناير'), findsOneWidget);
    expect(find.text('P1'), findsNothing);
  });
}
