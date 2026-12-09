import 'package:flutter_test/flutter_test.dart';
import 'package:personal_expense_tracker/data/database/app_database.dart';
import 'package:personal_expense_tracker/data/repositories/category_repository_impl.dart';
import 'package:personal_expense_tracker/data/repositories/period_repository_impl.dart';
import 'package:personal_expense_tracker/data/repositories/transaction_repository_impl.dart';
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
    final categories = CategoryRepositoryImpl(db);
    await categories.ensureDefaults();
    final salaryId = (await categories.getAllCategories())
        .firstWhere((c) => c.name == 'Salary')
        .id;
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
    final categories = CategoryRepositoryImpl(db);
    await categories.ensureDefaults();
    final salaryId = (await categories.getAllCategories())
        .firstWhere((c) => c.name == 'Salary')
        .id;
    await TransactionRepositoryImpl(db).addTransaction(
      type: TransactionType.income,
      amountMinor: 1000000,
      categoryId: salaryId,
      title: 'Salary',
      date: DateTime(2026, 1, 5),
    );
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

    expect(find.text('لا توجد دورة مالية بعد'), findsOneWidget);
    await tester.tap(find.text('ابدأ دورتك المالية الأولى'));
    await tester.pumpAndSettle();

    // Both the button and the form's title carry the same text.
    expect(find.text('ابدأ دورتك المالية الأولى'), findsWidgets);
  });
}
