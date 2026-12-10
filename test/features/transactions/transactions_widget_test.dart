import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_expense_tracker/core/utils/money.dart';
import 'package:personal_expense_tracker/data/database/app_database.dart';
import 'package:personal_expense_tracker/data/repositories/category_repository_impl.dart';
import 'package:personal_expense_tracker/data/repositories/period_repository_impl.dart';
import 'package:personal_expense_tracker/data/repositories/transaction_repository_impl.dart';
import 'package:personal_expense_tracker/domain/entities/category.dart';
import 'package:personal_expense_tracker/domain/entities/transaction.dart';
import 'package:personal_expense_tracker/features/transactions/presentation/widgets/add_edit_transaction_sheet.dart';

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
      icon: 'restaurant',
    );
    final salaryId = await createTestCategory(
      db,
      name: 'Salary',
      type: CategoryType.income,
      icon: 'work',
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
      description: 'Office lunch',
      notes: 'Paid cash',
    );
  }

  Future<void> seedPeriodOnly(AppDatabase db) async {
    final periods = PeriodRepositoryImpl(db);
    await periods.createFirstPeriod(
      name: 'P1',
      startDate: DateTime(2026, 1, 5),
      openingBalanceMinor: 0,
    );
    await createTestCategory(
      db,
      name: 'Food',
      type: CategoryType.expense,
      icon: 'restaurant',
    );
    await createTestCategory(
      db,
      name: 'Salary',
      type: CategoryType.income,
      icon: 'work',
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

  testWidgets('dashboard shows real totals and recent transactions',
      (WidgetTester tester) async {
    db = await pumpTestApp(tester, seed: seedPeriodWithTransactions);
    await tester.pumpAndSettle();

    expect(find.text('الرصيد المتاح'), findsOneWidget);
    expect(find.text('P1'), findsOneWidget);
    expect(find.text('إضافة مصروف'), findsOneWidget);
    expect(find.text('إضافة دخل'), findsOneWidget);
    expect(find.text('Lunch'), findsOneWidget);
    expect(find.text('Salary'), findsWidgets);
  });

  testWidgets('transactions tab groups by date and filters by type',
      (WidgetTester tester) async {
    db = await pumpTestApp(tester, seed: seedPeriodWithTransactions);
    await tester.pumpAndSettle();

    await tester.tap(find.text('المعاملات'));
    await tester.pumpAndSettle();
    expect(find.text('Lunch'), findsOneWidget);
    expect(find.text('Salary'), findsWidgets);

    await tester.tap(find.text('دخل'));
    await tester.pumpAndSettle();
    expect(find.text('Salary'), findsWidgets);
    expect(find.text('Lunch'), findsNothing);
  });

  testWidgets(
    'add flow validates amount/category and saves expense in 5 steps '
    'defaulting empty title to category name',
    (WidgetTester tester) async {
      db = await pumpTestApp(tester, seed: seedPeriodOnly);
      await tester.pumpAndSettle();

      // Open modal from central FAB without leaving Home.
      await tester.tap(find.text('إضافة معاملة'));
      await tester.pumpAndSettle();
      expect(find.byType(AddEditTransactionSheet), findsOneWidget);

      // Saving with empty amount & no category shows both errors and keeps modal open.
      await tester.tap(find.text('حفظ المعاملة'));
      await tester.pumpAndSettle();
      expect(find.text('المبلغ غير صحيح'), findsOneWidget);
      expect(find.text('اختر تصنيفًا'), findsOneWidget);
      expect(find.byType(AddEditTransactionSheet), findsOneWidget);

      // Enter amount using Arabic digits (normalized to Western 250) and pick Food.
      final amountField = find.descendant(
        of: find.byType(AddEditTransactionSheet),
        matching: find.byType(EditableText),
      ).first;
      await tester.enterText(amountField, '٢٥٠');
      await tester.pumpAndSettle();
      expect(find.text('250'), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(AddEditTransactionSheet),
          matching: find.text('Food'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('حفظ المعاملة'));
      await tester.pumpAndSettle();

      expect(find.byType(AddEditTransactionSheet), findsNothing);
      expect(find.text('تم حفظ المعاملة'), findsOneWidget);
      // Title defaulted to the selected category name ('Food').
      final saved = await TransactionRepositoryImpl(db).getAllTransactions();
      expect(saved, hasLength(1));
      expect(saved.first.title, 'Food');
      expect(saved.first.amountMinor, 25000);
      expect(saved.first.type, TransactionType.expense);
    },
  );

  testWidgets('switching to income switches categories and saves income',
      (WidgetTester tester) async {
    db = await pumpTestApp(tester, seed: seedPeriodOnly);
    await tester.pumpAndSettle();

    await tester.tap(find.text('إضافة معاملة'));
    await tester.pumpAndSettle();

    // Expense shows Food, not Salary.
    expect(
      find.descendant(
        of: find.byType(AddEditTransactionSheet),
        matching: find.text('Food'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(AddEditTransactionSheet),
        matching: find.text('Salary'),
      ),
      findsNothing,
    );

    // Switch to Income: shows Salary, not Food.
    await tester.tap(
      find.descendant(
        of: find.byType(AddEditTransactionSheet),
        matching: find.text('دخل'),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(AddEditTransactionSheet),
        matching: find.text('Salary'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(AddEditTransactionSheet),
        matching: find.text('Food'),
      ),
      findsNothing,
    );

    final amountField = find.descendant(
      of: find.byType(AddEditTransactionSheet),
      matching: find.byType(EditableText),
    ).first;
    await tester.enterText(amountField, '5000');
    await tester.tap(
      find.descendant(
        of: find.byType(AddEditTransactionSheet),
        matching: find.text('Salary'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('حفظ المعاملة'));
    await tester.pumpAndSettle();

    final saved = await TransactionRepositoryImpl(db).getAllTransactions();
    expect(saved, hasLength(1));
    expect(saved.first.type, TransactionType.income);
    expect(saved.first.amountMinor, 500000);
    expect(saved.first.title, 'Salary');
  });

  testWidgets('edit flow pre-fills existing transaction data and updates it',
      (WidgetTester tester) async {
    db = await pumpTestApp(tester, seed: seedPeriodWithTransactions);
    await tester.pumpAndSettle();

    // Tap Lunch on Home -> opens TransactionDetailsPage.
    await tester.tap(find.text('Lunch'));
    await tester.pumpAndSettle();

    // Tap Edit icon -> opens AddEditTransactionSheet pre-filled.
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();

    expect(find.byType(AddEditTransactionSheet), findsOneWidget);
    expect(find.text('تعديل المعاملة'), findsOneWidget);
    expect(find.text('250'), findsOneWidget);
    expect(find.text('Lunch'), findsWidgets);
    expect(find.text('Office lunch'), findsWidgets);
    expect(find.text('Paid cash'), findsWidgets);

    // Update amount and title.
    final fields = find.descendant(
      of: find.byType(AddEditTransactionSheet),
      matching: find.byType(EditableText),
    );
    await tester.enterText(fields.at(0), '320');
    await tester.enterText(fields.at(1), 'Team lunch');
    await tester.pumpAndSettle();

    await tester.tap(find.text('حفظ المعاملة'));
    await tester.pumpAndSettle();

    expect(find.byType(AddEditTransactionSheet), findsNothing);
    expect(find.text('تم تحديث المعاملة'), findsOneWidget);
    expect(find.text('Team lunch'), findsOneWidget);

    final all = await TransactionRepositoryImpl(db).getAllTransactions();
    final updated = all.firstWhere((t) => t.title == 'Team lunch');
    expect(updated.amountMinor, 32000);
  });

  testWidgets(
    'suggested categories never auto-create and prevent duplicates',
    (WidgetTester tester) async {
      db = await pumpTestApp(tester, seed: seedBarePeriod);
      await tester.pumpAndSettle();

      // Verify zero categories exist initially.
      expect(await CategoryRepositoryImpl(db).getAllCategories(), isEmpty);

      await tester.tap(find.text('إضافة معاملة'));
      await tester.pumpAndSettle();

      // Still zero categories in DB even after opening the modal.
      expect(await CategoryRepositoryImpl(db).getAllCategories(), isEmpty);

      // Open suggested categories dialog and explicitly select الطعام & المواصلات.
      await tester.tap(find.text('إضافة تصنيفات مقترحة'));
      await tester.pumpAndSettle();
      expect(find.text('تصنيفات مقترحة'), findsOneWidget);

      await tester.tap(find.text('الطعام'));
      await tester.tap(find.text('المواصلات'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('إضافة المحدد (2)'));
      await tester.pumpAndSettle();

      final categories = await CategoryRepositoryImpl(db).getAllCategories();
      expect(
        categories.map((c) => c.name).toSet(),
        <String>{'الطعام', 'المواصلات'},
      );

      // Reopening shows them as already added (cannot duplicate).
      await tester.tap(find.text('إضافة تصنيفات مقترحة'));
      await tester.pumpAndSettle();
      expect(find.text('مضاف بالفعل'), findsNWidgets(2));
    },
  );

  testWidgets('save failure retains user inputs and shows error inline',
      (WidgetTester tester) async {
    // Period starts in 2030, so today's date (2026) has no covering period.
    Future<void> seedFuturePeriod(AppDatabase db) async {
      await PeriodRepositoryImpl(db).createFirstPeriod(
        name: 'Future Period',
        startDate: DateTime(2030, 1, 1),
        openingBalanceMinor: 0,
      );
      await createTestCategory(
        db,
        name: 'Food',
        type: CategoryType.expense,
      );
    }

    db = await pumpTestApp(tester, seed: seedFuturePeriod);
    await tester.pumpAndSettle();

    await tester.tap(find.text('إضافة معاملة'));
    await tester.pumpAndSettle();

    // Expand Additional Details and fill title + amount.
    await tester.tap(find.text('تفاصيل إضافية'));
    await tester.pumpAndSettle();

    final fields = find.descendant(
      of: find.byType(AddEditTransactionSheet),
      matching: find.byType(EditableText),
    );
    await tester.enterText(fields.at(0), '95');
    await tester.enterText(fields.at(1), 'Coffee shop');
    await tester.tap(
      find.descendant(
        of: find.byType(AddEditTransactionSheet),
        matching: find.text('Food'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('حفظ المعاملة'));
    await tester.pumpAndSettle();

    // Sheet remains open, error shown, inputs preserved.
    expect(find.byType(AddEditTransactionSheet), findsOneWidget);
    expect(find.text('لا توجد دورة مالية تغطي هذا التاريخ'), findsOneWidget);
    expect(find.text('95'), findsOneWidget);
    expect(find.text('Coffee shop'), findsOneWidget);
  });

  testWidgets('categories page shows a designed empty state with '
      'create actions', (WidgetTester tester) async {
    db = await pumpTestApp(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.text('الإعدادات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('التصنيفات').last);
    await tester.pumpAndSettle();
    expect(find.text('لا توجد تصنيفات بعد'), findsOneWidget);
    expect(find.textContaining('أنشئ أول تصنيف'), findsOneWidget);
    expect(find.text('تصنيف مصروف جديد'), findsOneWidget);
    expect(find.text('تصنيف دخل جديد'), findsOneWidget);
    expect(find.text('تصنيف ادخار جديد'), findsOneWidget);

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
    expect(find.byType(AddEditTransactionSheet), findsOneWidget);

    // Expand Additional Details to enter custom title.
    await tester.tap(find.text('تفاصيل إضافية'));
    await tester.pumpAndSettle();

    final fields = find.descendant(
      of: find.byType(AddEditTransactionSheet),
      matching: find.byType(EditableText),
    );
    await tester.enterText(fields.at(0), '250');
    await tester.enterText(fields.at(1), 'Test lunch');

    await tester.tap(find.text('تصنيف جديد'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).last, 'Food');
    await tester.tap(find.widgetWithText(FilledButton, 'حفظ').last);
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(AddEditTransactionSheet),
        matching: find.text('Food'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('حفظ المعاملة'));
    await tester.pumpAndSettle();
    expect(find.text('تم حفظ المعاملة'), findsOneWidget);
    expect(find.text('Test lunch'), findsOneWidget);
  });

  testWidgets('add flow creates a payment method inline under additional details',
      (WidgetTester tester) async {
    db = await pumpTestApp(tester, seed: seedPeriodOnly);
    await tester.pumpAndSettle();

    await tester.tap(find.text('إضافة معاملة'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('تفاصيل إضافية'));
    await tester.pumpAndSettle();

    final fields = find.descendant(
      of: find.byType(AddEditTransactionSheet),
      matching: find.byType(EditableText),
    );
    await tester.enterText(fields.at(0), '250');
    await tester.enterText(fields.at(1), 'Test lunch');
    await tester.tap(
      find.descendant(
        of: find.byType(AddEditTransactionSheet),
        matching: find.text('Food'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('طريقة دفع جديدة'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).last, 'Cash');
    await tester.tap(find.widgetWithText(FilledButton, 'حفظ').last);
    await tester.pumpAndSettle();
    expect(find.text('Cash'), findsOneWidget);

    await tester.tap(find.text('حفظ المعاملة'));
    await tester.pumpAndSettle();
    expect(find.text('تم حفظ المعاملة'), findsOneWidget);
    expect(find.text('Test lunch'), findsOneWidget);
  });

  testWidgets('modal bottom sheet does not overflow on a 360x640 phone screen '
      'in Arabic RTL', (WidgetTester tester) async {
    db = await pumpTestApp(tester, seed: seedPeriodOnly);
    await tester.pumpAndSettle();

    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpAndSettle();

    await tester.tap(find.text('إضافة معاملة'));
    await tester.pumpAndSettle();
    expect(find.byType(AddEditTransactionSheet), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Scroll to and expand additional details on small screen; verify no overflow.
    await tester.ensureVisible(find.text('تفاصيل إضافية'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تفاصيل إضافية'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('modal bottom sheet does not overflow on a 360x640 phone screen '
      'in English LTR', (WidgetTester tester) async {
    db = await pumpTestApp(tester, seed: seedPeriodOnly, localeCode: 'en');
    await tester.pumpAndSettle();

    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add transaction'));
    await tester.pumpAndSettle();
    expect(find.byType(AddEditTransactionSheet), findsOneWidget);
    expect(find.text('Save transaction'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.text('Additional details'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Additional details'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'recording a savings transaction reduces available balance, keeps total funds '
    'unchanged, and excludes savings from expenses and charts',
    (WidgetTester tester) async {
      Future<void> seedBudgetAndExpense(AppDatabase db) async {
        final periods = PeriodRepositoryImpl(db);
        await periods.createFirstPeriod(
          name: 'May Cycle',
          startDate: DateTime(2026, 1, 1),
          endDate: DateTime(2027, 12, 31),
          openingBalanceMinor: 1000000,
        );
        final foodId = await createTestCategory(
          db,
          name: 'Food',
          type: CategoryType.expense,
          icon: 'restaurant',
        );
        await createTestCategory(
          db,
          name: 'Emergency fund',
          type: CategoryType.savings,
          icon: 'savings',
        );
        await TransactionRepositoryImpl(db).addTransaction(
          type: TransactionType.expense,
          amountMinor: 800000,
          categoryId: foodId,
          title: 'Monthly living',
          date: DateTime(2026, 5, 10),
        );
      }

      db = await pumpTestApp(
        tester,
        seed: seedBudgetAndExpense,
        localeCode: 'en',
      );
      await tester.pumpAndSettle();

      // Before savings: Available = 2,000, Accumulated = 0, Total Funds = 2,000.
      expect(find.text(Money.format(200000, currencyCode: 'EGP')), findsWidgets);

      // Open Add Transaction modal and switch to Savings (3rd option).
      await tester.tap(find.text('Add transaction'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AddEditTransactionSheet),
          matching: find.text('Savings'),
        ),
      );
      await tester.pumpAndSettle();

      // Savings transfer hint appears and only savings categories show.
      expect(
        find.textContaining('not counted as an expense'),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(AddEditTransactionSheet),
          matching: find.text('Emergency fund'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(AddEditTransactionSheet),
          matching: find.text('Food'),
        ),
        findsNothing,
      );

      // Enter 2000, pick Emergency fund, and save.
      final amountField = find.descendant(
        of: find.byType(AddEditTransactionSheet),
        matching: find.byType(EditableText),
      ).first;
      await tester.enterText(amountField, '2000');
      await tester.tap(
        find.descendant(
          of: find.byType(AddEditTransactionSheet),
          matching: find.text('Emergency fund'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save transaction'));
      await tester.pumpAndSettle();

      // Verify saved in DB as TransactionType.savings linked to the active period.
      final all = await TransactionRepositoryImpl(db).getAllTransactions();
      final savedSavings = all.firstWhere(
        (t) => t.type == TransactionType.savings,
      );
      expect(savedSavings.amountMinor, 200000);
      expect(savedSavings.title, 'Emergency fund');
      expect(savedSavings.periodId, isPositive);

      // After savings:
      // - Available Balance = 0 (10,000 - 8,000 - 2,000)
      // - Accumulated Savings = 2,000
      // - Total Funds = 2,000 (unchanged!)
      // - Expenses remain 8,000 (never 10,000!)
      expect(find.text(Money.format(0, currencyCode: 'EGP')), findsWidgets);
      expect(find.text(Money.format(200000, currencyCode: 'EGP')), findsWidgets);
      expect(find.text(Money.format(800000, currencyCode: 'EGP')), findsWidgets);
      expect(
        find.text('↗ ${Money.format(200000, currencyCode: 'EGP')}'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'transactions tab filters by savings and summary bar does not count '
    'savings as expense',
    (WidgetTester tester) async {
      Future<void> seedThreeTypes(AppDatabase db) async {
        final periods = PeriodRepositoryImpl(db);
        await periods.createFirstPeriod(
          name: 'P1',
          startDate: DateTime(2026, 1, 5),
          endDate: DateTime(2026, 2, 4),
          budgetMinor: 1000000,
        );
        final foodId = await createTestCategory(
          db,
          name: 'Food',
          type: CategoryType.expense,
        );
        final freelanceId = await createTestCategory(
          db,
          name: 'Freelance',
          type: CategoryType.income,
        );
        final savingsId = await createTestCategory(
          db,
          name: 'Monthly savings',
          type: CategoryType.savings,
          icon: 'savings',
        );
        final repo = TransactionRepositoryImpl(db);
        await repo.addTransaction(
          type: TransactionType.income,
          amountMinor: 50000,
          categoryId: freelanceId,
          title: 'Design gig',
          date: DateTime(2026, 1, 6),
        );
        await repo.addTransaction(
          type: TransactionType.expense,
          amountMinor: 800000,
          categoryId: foodId,
          title: 'Rent & food',
          date: DateTime(2026, 1, 8),
        );
        await repo.addTransaction(
          type: TransactionType.savings,
          amountMinor: 200000,
          categoryId: savingsId,
          title: 'Jan transfer',
          date: DateTime(2026, 1, 10),
        );
      }

      db = await pumpTestApp(tester, seed: seedThreeTypes, localeCode: 'en');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Transactions'));
      await tester.pumpAndSettle();

      // Summary bar shows Income 500, Expenses 8,000 (NOT 10,000), Savings 2,000.
      expect(find.text(Money.format(50000, currencyCode: 'EGP')), findsOneWidget);
      expect(find.text(Money.format(800000, currencyCode: 'EGP')), findsOneWidget);
      expect(find.text(Money.format(200000, currencyCode: 'EGP')), findsOneWidget);
      expect(find.text('Design gig'), findsOneWidget);
      expect(find.text('Rent & food'), findsOneWidget);
      expect(find.text('Jan transfer'), findsOneWidget);

      // Tap Savings filter pill -> only Jan transfer remains visible.
      await tester.tap(find.text('Savings').first);
      await tester.pumpAndSettle();
      expect(find.text('Jan transfer'), findsOneWidget);
      expect(find.text('Rent & food'), findsNothing);
      expect(find.text('Design gig'), findsNothing);

      // Open details of the savings transaction.
      await tester.tap(find.text('Jan transfer'));
      await tester.pumpAndSettle();
      expect(
        find.text('↗ ${Money.format(200000, currencyCode: 'EGP')}'),
        findsOneWidget,
      );
      expect(find.text('Savings'), findsWidgets);

      // Verify zero overflow on 360x640 phone screen.
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );
}
