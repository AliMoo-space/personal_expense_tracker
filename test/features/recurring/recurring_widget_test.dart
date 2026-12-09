import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_expense_tracker/data/database/app_database.dart';
import 'package:personal_expense_tracker/data/repositories/category_repository_impl.dart';
import 'package:personal_expense_tracker/data/repositories/period_repository_impl.dart';
import 'package:personal_expense_tracker/data/repositories/recurring_repository_impl.dart';
import 'package:personal_expense_tracker/domain/entities/recurring_transaction.dart';

import '../../test_helpers.dart';

void main() {
  late AppDatabase db;

  Future<void> seedRule(AppDatabase db) async {
    final now = DateTime.now();
    final periods = PeriodRepositoryImpl(db);
    await periods.createFirstPeriod(
      name: 'P1',
      startDate: now.subtract(const Duration(days: 30)),
      openingBalanceMinor: 0,
    );
    final categories = CategoryRepositoryImpl(db);
    await categories.ensureDefaults();
    final foodId = (await categories.getAllCategories())
        .firstWhere((c) => c.name == 'Food')
        .id;
    final rules = RecurringRepositoryImpl(db);
    await rules.createRecurring(
      title: 'Rent',
      type: 'expense',
      amountMinor: 300000,
      categoryId: foodId,
      frequency: RecurrenceFrequency.monthly,
      startDate: now.subtract(const Duration(days: 10)),
    );
  }

  Future<void> openRecurringPage(WidgetTester tester) async {
    await tester.tap(find.text('الإعدادات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('المعاملات المتكررة'));
    await tester.pumpAndSettle();
  }

  testWidgets('recurring page shows the rule with its frequency',
      (WidgetTester tester) async {
    db = await pumpTestApp(tester, seed: seedRule);
    addTearDown(() => tearDownTestApp(db));

    await openRecurringPage(tester);

    expect(find.text('Rent'), findsOneWidget);
    expect(find.textContaining('شهري'), findsOneWidget);
    expect(find.byType(Switch), findsOneWidget);
  });

  testWidgets('pausing a rule with the switch deactivates it',
      (WidgetTester tester) async {
    db = await pumpTestApp(tester, seed: seedRule);
    addTearDown(() => tearDownTestApp(db));

    await openRecurringPage(tester);

    final Switch switchWidget = tester.widget(find.byType(Switch));
    expect(switchWidget.value, isTrue);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    final Switch switchedOff = tester.widget(find.byType(Switch));
    expect(switchedOff.value, isFalse);
  });

  testWidgets('adding a rule from the form saves it',
      (WidgetTester tester) async {
    db = await pumpTestApp(tester, seed: seedRule);
    addTearDown(() => tearDownTestApp(db));

    await openRecurringPage(tester);

    await tester.tap(find.byTooltip('معاملة متكررة جديدة'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).first,
      'Gym',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      '150',
    );
    // Category is required: open the category dropdown and pick Food.
    await tester.tap(find.byType(DropdownButtonFormField<int>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Food').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(find.text('Gym'), findsOneWidget);
    expect(find.text('Rent'), findsOneWidget);
  });

  testWidgets('the form refuses to save without a category',
      (WidgetTester tester) async {
    db = await pumpTestApp(tester, seed: seedRule);
    addTearDown(() => tearDownTestApp(db));

    await openRecurringPage(tester);

    await tester.tap(find.byTooltip('معاملة متكررة جديدة'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).first,
      'Gym',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      '150',
    );
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    // Still on the form: the validation error is shown.
    expect(find.text('اختر تصنيفًا'), findsOneWidget);
  });
}
