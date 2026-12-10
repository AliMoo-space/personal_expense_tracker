import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_expense_tracker/core/constants/app_constants.dart';
import 'package:personal_expense_tracker/core/di/injection.dart';
import 'package:personal_expense_tracker/core/utils/money.dart';
import 'package:personal_expense_tracker/data/database/app_database.dart';
import 'package:personal_expense_tracker/data/repositories/payment_method_repository_impl.dart';
import 'package:personal_expense_tracker/data/repositories/period_repository_impl.dart';
import 'package:personal_expense_tracker/data/repositories/savings_repository_impl.dart';
import 'package:personal_expense_tracker/data/repositories/transaction_repository_impl.dart';
import 'package:personal_expense_tracker/domain/entities/category.dart';
import 'package:personal_expense_tracker/domain/entities/payment_method.dart';
import 'package:personal_expense_tracker/domain/entities/transaction.dart';
import 'package:personal_expense_tracker/domain/repositories/period_repository.dart';
import 'package:personal_expense_tracker/features/transactions/presentation/widgets/quick_transaction_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test_helpers.dart';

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

  testWidgets(
    'dashboard shows the simplified 4-section layout and period figures',
    (WidgetTester tester) async {
      db = await pumpTestApp(tester, seed: seedPeriodWithTransactions);
      await tester.pumpAndSettle();

      // Compact header with brand, greeting, and active period chip.
      expect(find.text('تتبّع المصاريف'), findsOneWidget);
      expect(find.text(expectedGreetingAr()), findsOneWidget);
      expect(find.text('P1'), findsOneWidget);

      // 1. Hero card: Available Balance, Accumulated Savings, Total Funds, edit hint.
      expect(find.text('الرصيد المتاح'), findsOneWidget);
      expect(find.text('الادخار التراكمي'), findsWidgets);
      expect(find.text('إجمالي الأموال'), findsOneWidget);
      expect(find.text('اضغط لتعديل رصيد البداية'), findsOneWidget);
      // Opening 1,000,000 + income 1,000,000 − expense 25,000 = 1,975,000.
      expect(
        find.text(Money.format(1975000, currencyCode: 'EGP')),
        findsWidgets,
      );

      // 2. Compact summary: Income, Expenses, Savings.
      expect(
        find.text(Money.format(1000000, currencyCode: 'EGP')),
        findsWidgets,
      );
      expect(
        find.text(Money.format(25000, currencyCode: 'EGP')),
        findsWidgets,
      );

      // 3. Quick actions: Add Expense & Add Income directly on Home.
      expect(find.text('إضافة مصروف'), findsOneWidget);
      expect(find.text('إضافة دخل'), findsOneWidget);

      // 4. Short recent transactions list with View all.
      expect(find.text('Lunch'), findsOneWidget);
      expect(find.text('عرض الكل'), findsOneWidget);

      // No charts or clutter on Home.
      expect(find.byType(BarChart), findsNothing);
    },
  );

  testWidgets(
    'first launch renders the full Home dashboard directly at 0.00 without a welcome gate '
    'and auto-creates the first period when editing opening balance or adding an expense',
    (WidgetTester tester) async {
      db = await pumpTestApp(
        tester,
        seed: (AppDatabase db) async {
          await createTestCategory(
            db,
            name: 'Coffee',
            type: CategoryType.expense,
            icon: 'local_cafe',
          );
        },
      );
      await tester.pumpAndSettle();

      // Real Home dashboard is immediately visible (no welcome blocker).
      expect(find.text('تتبّع المصاريف'), findsOneWidget);
      expect(find.text(expectedGreetingAr()), findsOneWidget);
      expect(find.text('الرصيد المتاح'), findsOneWidget);
      expect(find.text('إضافة مصروف'), findsOneWidget);
      expect(find.text('إضافة دخل'), findsOneWidget);
      expect(find.text('لسه مفيش معاملات'), findsOneWidget);
      expect(find.text(Money.format(0, currencyCode: 'EGP')), findsWidgets);
      expect(find.text('ابدأ تتبّع مصروفك'), findsNothing);

      // Tapping balance hero immediately lets the user set opening balance and auto-starts Period 1.
      await tester.tap(find.text('اضغط لتعديل رصيد البداية'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), '2000');
      await tester.tap(find.text('حفظ'));
      await tester.pumpAndSettle();

      expect(find.text(Money.format(200000, currencyCode: 'EGP')), findsWidgets);
      expect(await getIt<PeriodRepository>().getAllPeriods(), hasLength(1));

      // Quick expense right from Home works immediately on the auto-created period.
      await tester.tap(find.text('إضافة مصروف'));
      await tester.pumpAndSettle();
      final fields = find.descendant(
        of: find.byType(QuickTransactionSheet),
        matching: find.byType(TextFormField),
      );
      await tester.enterText(fields.at(0), '100');
      await tester.tap(
        find.descendant(
          of: find.byType(QuickTransactionSheet),
          matching: find.text('Coffee'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('حفظ المعاملة'));
      await tester.pumpAndSettle();

      expect(find.text(Money.format(190000, currencyCode: 'EGP')), findsWidgets);
      expect(find.text('Coffee'), findsWidgets);
    },
  );

  testWidgets(
    'first-time setup defaults opening balance to 0 and ignores default monthly budget',
    (WidgetTester tester) async {
      db = await pumpTestApp(
        tester,
        localeCode: 'en',
        seed: (AppDatabase db) async {
          await getIt<SharedPreferences>().setInt(
            AppConstants.prefsDefaultMonthlyBudgetKey,
            1000000,
          );
          await PeriodRepositoryImpl(db).createFirstPeriod(
            name: 'First Period',
            startDate: DateTime(2026, 1, 1),
            endDate: DateTime(2027, 12, 31),
            budgetMinor: 1000000,
            openingBalanceMinor: 0,
          );
        },
      );
      await tester.pumpAndSettle();

      // Available balance MUST be 0 (not 10,000).
      expect(find.text(Money.format(0, currencyCode: 'EGP')), findsWidgets);
      expect(find.text(Money.format(1000000, currencyCode: 'EGP')), findsNothing);
    },
  );

  testWidgets(
    'tapping balance card edits opening balance, validates input, saves default, '
    'and leaves transactions and archived periods untouched',
    (WidgetTester tester) async {
      db = await pumpTestApp(
        tester,
        localeCode: 'en',
        seed: (AppDatabase db) async {
          final periods = PeriodRepositoryImpl(db);
          final transactions = TransactionRepositoryImpl(db);
          await periods.createFirstPeriod(
            name: 'Archived P1',
            startDate: DateTime(2026, 1, 1),
            endDate: DateTime(2026, 1, 31),
            openingBalanceMinor: 500000,
          );
          final savingsId = await createTestCategory(
            db,
            name: 'Savings',
            type: CategoryType.savings,
            icon: 'savings',
          );
          await transactions.addTransaction(
            type: TransactionType.savings,
            amountMinor: 100000,
            categoryId: savingsId,
            title: 'P1 savings',
            date: DateTime(2026, 1, 15),
          );
          await periods.resetPeriod(
            name: 'Active P2',
            closingEndDate: DateTime(2026, 1, 31),
            newStartDate: DateTime(2026, 2, 1),
            newEndDate: DateTime(2027, 12, 31),
            newOpeningBalanceMinor: 200000,
          );
          final foodId = await createTestCategory(
            db,
            name: 'Food',
            type: CategoryType.expense,
          );
          await transactions.addTransaction(
            type: TransactionType.expense,
            amountMinor: 50000,
            categoryId: foodId,
            title: 'Dinner',
            date: DateTime(2026, 2, 10),
          );
        },
      );
      await tester.pumpAndSettle();

      // Before edit: Opening 2,000 - Expense 500 = 1,500 Available; Savings 1,000; Total 2,500.
      expect(find.text(Money.format(150000, currencyCode: 'EGP')), findsOneWidget);
      expect(find.text(Money.format(250000, currencyCode: 'EGP')), findsOneWidget);

      // Tap the balance hero card.
      await tester.tap(find.text('Tap to edit opening balance'));
      await tester.pumpAndSettle();
      expect(find.text('Edit opening balance'), findsOneWidget);

      // Enter invalid amount (empty) -> validation rejects saving.
      await tester.enterText(find.byType(TextFormField), '');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Edit opening balance'), findsOneWidget);

      // Enter 5,000 and save.
      await tester.enterText(find.byType(TextFormField), '5000');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      // Immediately updated: Opening 5,000 - Expense 500 = 4,500 Available; Total 5,500.
      expect(find.text(Money.format(450000, currencyCode: 'EGP')), findsOneWidget);
      expect(find.text(Money.format(550000, currencyCode: 'EGP')), findsOneWidget);

      // Default starting balance saved for future periods.
      expect(
        getIt<SharedPreferences>().getInt(
          AppConstants.prefsDefaultOpeningBalanceKey,
        ),
        500000,
      );

      // Archived P1 opening balance and transactions remain untouched.
      final allPeriods = await getIt<PeriodRepository>().getAllPeriods();
      expect(
        allPeriods.firstWhere((p) => p.name == 'Archived P1').openingBalanceMinor,
        500000,
      );
      expect(
        await TransactionRepositoryImpl(db).getAllTransactions(),
        hasLength(2),
      );
    },
  );

  testWidgets(
    'quick Add Expense from Home saves without navigating away and refreshes immediately',
    (WidgetTester tester) async {
      db = await pumpTestApp(
        tester,
        localeCode: 'en',
        seed: (AppDatabase db) async {
          await PeriodRepositoryImpl(db).createFirstPeriod(
            name: 'Current Cycle',
            startDate: DateTime(2020, 1, 1),
            endDate: DateTime(2030, 12, 31),
            openingBalanceMinor: 100000, // EGP 1,000
          );
          await createTestCategory(
            db,
            name: 'Coffee',
            type: CategoryType.expense,
            icon: 'local_cafe',
          );
          await PaymentMethodRepositoryImpl(db).addPaymentMethod(
            name: 'Cash',
            type: PaymentMethodType.cash,
          );
        },
      );
      await tester.pumpAndSettle();

      expect(find.text(Money.format(100000, currencyCode: 'EGP')), findsWidgets);

      // Tap Add expense directly on Home.
      await tester.tap(find.text('Add expense'));
      await tester.pumpAndSettle();
      expect(find.byType(QuickTransactionSheet), findsOneWidget);

      // Enter amount (150), short description ("Morning latte"), select category & payment method.
      final fields = find.descendant(
        of: find.byType(QuickTransactionSheet),
        matching: find.byType(TextFormField),
      );
      await tester.enterText(fields.at(0), '150');
      await tester.enterText(fields.at(1), 'Morning latte');
      await tester.tap(
        find.descendant(
          of: find.byType(QuickTransactionSheet),
          matching: find.text('Coffee'),
        ),
      );
      await tester.pumpAndSettle();

      // Save expense.
      await tester.tap(find.text('Save transaction'));
      await tester.pumpAndSettle();

      // Remains on Home (sheet closed, Home balance hero visible).
      expect(find.byType(QuickTransactionSheet), findsNothing);
      expect(find.text('Available balance'), findsOneWidget);
      // Available balance immediately drops from 1,000 to 850; recent list shows Morning latte.
      expect(find.text(Money.format(85000, currencyCode: 'EGP')), findsWidgets);
      expect(find.text(Money.format(15000, currencyCode: 'EGP')), findsWidgets);
      expect(find.text('Morning latte'), findsOneWidget);
    },
  );

  testWidgets(
    'quick Add Income from Home saves without navigating away and increases available balance',
    (WidgetTester tester) async {
      db = await pumpTestApp(
        tester,
        localeCode: 'en',
        seed: (AppDatabase db) async {
          await PeriodRepositoryImpl(db).createFirstPeriod(
            name: 'Current Cycle',
            startDate: DateTime(2020, 1, 1),
            endDate: DateTime(2030, 12, 31),
            openingBalanceMinor: 100000, // EGP 1,000
          );
          await createTestCategory(
            db,
            name: 'Freelance',
            type: CategoryType.income,
            icon: 'work',
          );
        },
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add income'));
      await tester.pumpAndSettle();
      expect(find.byType(QuickTransactionSheet), findsOneWidget);

      final fields = find.descendant(
        of: find.byType(QuickTransactionSheet),
        matching: find.byType(TextFormField),
      );
      await tester.enterText(fields.at(0), '250');
      await tester.enterText(fields.at(1), 'Client payout');
      await tester.tap(
        find.descendant(
          of: find.byType(QuickTransactionSheet),
          matching: find.text('Freelance'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save transaction'));
      await tester.pumpAndSettle();

      // Still on Home; Available Balance increases from 1,000 to 1,250.
      expect(find.byType(QuickTransactionSheet), findsNothing);
      expect(find.text('Available balance'), findsOneWidget);
      expect(find.text(Money.format(125000, currencyCode: 'EGP')), findsWidgets);
      expect(find.text('Client payout'), findsOneWidget);
    },
  );

  testWidgets(
    'pull-to-refresh reloads local database data without modifying data or triggering overdue auto-close',
    (WidgetTester tester) async {
      final now = DateTime.now();
      final yesterday = DateTime(now.year, now.month, now.day - 1);
      final start = DateTime(yesterday.year, yesterday.month - 1, yesterday.day);
      late int foodId;

      db = await pumpTestApp(
        tester,
        localeCode: 'en',
        seed: (AppDatabase db) async {
          await PeriodRepositoryImpl(db).createFirstPeriod(
            name: 'Overdue Cycle',
            startDate: start,
            endDate: yesterday,
            openingBalanceMinor: 500000, // EGP 5,000
          );
          foodId = await createTestCategory(
            db,
            name: 'Food',
            type: CategoryType.expense,
          );
        },
      );
      await tester.pumpAndSettle();

      expect(find.text(Money.format(500000, currencyCode: 'EGP')), findsWidgets);
      expect(find.text('External DB entry'), findsNothing);

      // Insert a transaction directly into the local database behind the Cubits' backs.
      await TransactionRepositoryImpl(db).addTransaction(
        type: TransactionType.expense,
        amountMinor: 100000,
        categoryId: foodId,
        title: 'External DB entry',
        date: yesterday,
      );

      // Set a realistic phone viewport so RefreshIndicator's drag threshold matches mobile.
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      await tester.pumpAndSettle();

      // Pull down to refresh on the Home ListView.
      await tester.fling(find.byType(ListView).first, const Offset(0, 320), 800);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      // Read-only refresh picked up the DB change: Available = 4,000 & entry visible.
      expect(find.text('External DB entry'), findsOneWidget);
      expect(find.text(Money.format(400000, currencyCode: 'EGP')), findsWidgets);

      // Crucially, pull-to-refresh MUST NOT trigger overdue period auto-closing or duplicate rows.
      final allPeriods = await getIt<PeriodRepository>().getAllPeriods();
      expect(allPeriods, hasLength(1));
      expect(allPeriods.single.name, 'Overdue Cycle');
      expect(allPeriods.single.isActive, isTrue);
      expect(
        await TransactionRepositoryImpl(db).getAllTransactions(),
        hasLength(1),
      );
    },
  );

  testWidgets('dashboard does not overflow on 360x640 and 320x568 screens in Arabic RTL',
      (WidgetTester tester) async {
    db = await pumpTestApp(tester, seed: seedPeriodWithTransactions);
    await tester.pumpAndSettle();

    for (final size in const <Size>[Size(360, 640), Size(320, 568)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final list = find.byType(ListView).first;
      for (var i = 0; i < 4; i++) {
        await tester.drag(list, const Offset(0, -300));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('dashboard in English (LTR) renders cleanly without overflow on 360x640',
      (WidgetTester tester) async {
    db = await pumpTestApp(
      tester,
      seed: seedPeriodWithTransactions,
      localeCode: 'en',
    );
    await tester.pumpAndSettle();

    expect(find.text('Expense Tracker'), findsOneWidget);
    expect(find.text(expectedGreetingEn()), findsOneWidget);
    expect(find.text('Available balance'), findsOneWidget);
    expect(find.text('Accumulated savings'), findsWidgets);
    expect(find.text('Total funds'), findsOneWidget);
    expect(find.text('Add expense'), findsOneWidget);
    expect(find.text('Add income'), findsOneWidget);
    expect(find.text('P1'), findsOneWidget);
    expect(find.text('Lunch'), findsOneWidget);

    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final list = find.byType(ListView).first;
    for (var i = 0; i < 4; i++) {
      await tester.drag(list, const Offset(0, -300));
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

  testWidgets('wiping all data from settings returns to a clean 0.00 dashboard',
      (WidgetTester tester) async {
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
    expect(find.text('الرصيد المتاح'), findsOneWidget);
    expect(find.text(Money.format(0, currencyCode: 'EGP')), findsWidgets);
    expect(find.text('لسه مفيش معاملات'), findsOneWidget);
    expect(find.text('Lunch'), findsNothing);
  });

  testWidgets('first run shows the live dashboard directly, not a welcome gate',
      (WidgetTester tester) async {
    db = await pumpTestApp(tester);
    await tester.pumpAndSettle();

    expect(find.text('الرصيد المتاح'), findsOneWidget);
    expect(find.text('إضافة مصروف'), findsOneWidget);
    expect(find.text('إضافة دخل'), findsOneWidget);
    expect(find.text('ابدأ تتبّع مصروفك'), findsNothing);
    expect(find.byType(BarChart), findsNothing);
  });

  testWidgets('a period with no transactions shows a designed zero state and opens quick entry',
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

    expect(
      find.text(Money.format(1000000, currencyCode: 'EGP')),
      findsWidgets,
    );
    expect(find.text('لسه مفيش معاملات'), findsOneWidget);
    expect(find.text('أضف أول معاملة'), findsOneWidget);
    expect(find.byType(BarChart), findsNothing);
    expect(find.text('آخر المعاملات'), findsNothing);

    // Tapping the zero-state CTA opens the lightweight quick expense sheet.
    await tester.tap(find.text('أضف أول معاملة'));
    await tester.pumpAndSettle();
    expect(find.byType(QuickTransactionSheet), findsOneWidget);
    expect(find.text('حفظ المعاملة'), findsOneWidget);
  });

  testWidgets('dark theme renders Home, Transactions, Statistics and Budgets '
      'cleanly at 360x640', (WidgetTester tester) async {
    db = await pumpTestApp(tester, seed: seedPeriodWithTransactions);
    await tester.pumpAndSettle();

    await tester.tap(find.text('الإعدادات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('داكن'));
    await tester.pumpAndSettle();

    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    for (final tab in <String>['الرئيسية', 'المعاملات', 'الإحصائيات', 'الميزانيات']) {
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('hide/show balance toggle masks and reveals dashboard figures',
      (WidgetTester tester) async {
    db = await pumpTestApp(tester, seed: seedPeriodWithTransactions);
    await tester.pumpAndSettle();

    final balanceText = Money.format(1975000, currencyCode: 'EGP');
    expect(find.text(balanceText), findsWidgets);
    expect(find.text('••••••'), findsNothing);

    await tester.tap(find.byTooltip('إخفاء الرصيد'));
    await tester.pumpAndSettle();
    expect(find.text(balanceText), findsNothing);
    expect(find.text('••••••'), findsOneWidget);

    await tester.tap(find.byTooltip('إظهار الرصيد'));
    await tester.pumpAndSettle();
    expect(find.text(balanceText), findsWidgets);
    expect(find.text('••••••'), findsNothing);
  });

  testWidgets(
    'dashboard separates available balance, accumulated savings, total funds, '
    'and current period flows without double counting savings goals',
    (WidgetTester tester) async {
      Future<void> seedMultiPeriodWithSavingsAndGoal(AppDatabase db) async {
        final periods = PeriodRepositoryImpl(db);
        final transactions = TransactionRepositoryImpl(db);
        final savingsGoals = SavingsRepositoryImpl(db);

        await periods.createFirstPeriod(
          name: 'Period 1',
          startDate: DateTime(2026, 1, 5),
          endDate: DateTime(2026, 2, 4),
          openingBalanceMinor: 1000000,
        );
        final foodId = await createTestCategory(
          db,
          name: 'Food',
          type: CategoryType.expense,
        );
        final bonusId = await createTestCategory(
          db,
          name: 'Bonus',
          type: CategoryType.income,
        );
        final monthlySavingsId = await createTestCategory(
          db,
          name: 'Monthly savings',
          type: CategoryType.savings,
          icon: 'savings',
        );

        await transactions.addTransaction(
          type: TransactionType.expense,
          amountMinor: 800000,
          categoryId: foodId,
          title: 'Jan expenses',
          date: DateTime(2026, 1, 15),
        );
        await transactions.addTransaction(
          type: TransactionType.savings,
          amountMinor: 200000,
          categoryId: monthlySavingsId,
          title: 'Jan savings',
          date: DateTime(2026, 1, 28),
        );

        await periods.resetPeriod(
          closingEndDate: DateTime(2026, 2, 4),
          name: 'Period 2',
          newStartDate: DateTime(2026, 2, 5),
          newEndDate: DateTime(2026, 3, 4),
          newOpeningBalanceMinor: 1000000,
        );

        await transactions.addTransaction(
          type: TransactionType.income,
          amountMinor: 50000,
          categoryId: bonusId,
          title: 'Freelance bonus',
          date: DateTime(2026, 2, 6),
        );
        await transactions.addTransaction(
          type: TransactionType.expense,
          amountMinor: 300000,
          categoryId: foodId,
          title: 'Feb groceries',
          date: DateTime(2026, 2, 10),
        );
        await transactions.addTransaction(
          type: TransactionType.savings,
          amountMinor: 100000,
          categoryId: monthlySavingsId,
          title: 'Feb savings',
          date: DateTime(2026, 2, 15),
        );

        // Separate Savings Goal (must stay isolated from Accumulated Savings & Total Funds).
        final goal = await savingsGoals.createGoal(
          name: 'Laptop',
          targetMinor: 1000000,
        );
        await savingsGoals.deposit(goalId: goal.id, amountMinor: 450000);
      }

      db = await pumpTestApp(
        tester,
        seed: seedMultiPeriodWithSavingsAndGoal,
        localeCode: 'en',
      );
      await tester.pumpAndSettle();

      // Period 2: Opening 10,000 + Income 500 - Expense 3,000 - Savings 1,000 = 6,500 Available.
      // Accumulated Savings = P1 (2,000) + P2 (1,000) = 3,000.
      // Total Funds = 6,500 + 3,000 = 9,500 (goal's 4,500 is NOT mixed in).
      expect(find.text('Available balance'), findsOneWidget);
      expect(find.text(Money.format(650000, currencyCode: 'EGP')), findsWidgets);
      expect(find.text('Accumulated savings'), findsWidgets);
      expect(find.text(Money.format(300000, currencyCode: 'EGP')), findsWidgets);
      expect(find.text('Total funds'), findsOneWidget);
      expect(find.text(Money.format(950000, currencyCode: 'EGP')), findsOneWidget);
      expect(find.text(Money.format(450000, currencyCode: 'EGP')), findsNothing);

      // Compact summary shows Income (500), Expenses (3,000), Savings (1,000).
      expect(find.text(Money.format(50000, currencyCode: 'EGP')), findsWidgets);
      expect(find.text(Money.format(100000, currencyCode: 'EGP')), findsWidgets);

      // Recent transactions include Feb savings with the distinct transfer prefix.
      expect(find.text('Feb savings'), findsOneWidget);
      expect(
        find.text('↗ ${Money.format(100000, currencyCode: 'EGP')}'),
        findsOneWidget,
      );

      // Zero overflow at 360x640 phone viewport.
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'after period reset dashboard starts with configured opening balance, '
    'zero current flows, and preserved previous-period accumulated savings',
    (WidgetTester tester) async {
      Future<void> seedAfterReset(AppDatabase db) async {
        final periods = PeriodRepositoryImpl(db);
        final transactions = TransactionRepositoryImpl(db);

        await periods.createFirstPeriod(
          name: 'Period 1',
          startDate: DateTime(2026, 1, 5),
          endDate: DateTime(2026, 2, 4),
          openingBalanceMinor: 1000000,
        );
        final foodId = await createTestCategory(
          db,
          name: 'Food',
          type: CategoryType.expense,
        );
        final savingsCatId = await createTestCategory(
          db,
          name: 'Monthly savings',
          type: CategoryType.savings,
        );
        await transactions.addTransaction(
          type: TransactionType.expense,
          amountMinor: 750000,
          categoryId: foodId,
          title: 'Jan bills',
          date: DateTime(2026, 1, 12),
        );
        await transactions.addTransaction(
          type: TransactionType.savings,
          amountMinor: 200000,
          categoryId: savingsCatId,
          title: 'Jan savings',
          date: DateTime(2026, 1, 20),
        );

        // Reset to Period 2 with 10,000 opening balance (no carryover of P1's 500 unspent).
        await periods.resetPeriod(
          closingEndDate: DateTime(2026, 2, 4),
          name: 'Period 2',
          newStartDate: DateTime(2026, 2, 5),
          newEndDate: DateTime(2026, 3, 4),
          newOpeningBalanceMinor: 1000000,
        );
      }

      db = await pumpTestApp(
        tester,
        seed: seedAfterReset,
        localeCode: 'en',
      );
      await tester.pumpAndSettle();

      // Opening balance = 10,000; Accumulated savings = 2,000; Total funds = 12,000.
      expect(find.text('Period 2'), findsOneWidget);
      expect(find.text(Money.format(1000000, currencyCode: 'EGP')), findsWidgets);
      expect(find.text(Money.format(200000, currencyCode: 'EGP')), findsWidgets);
      expect(find.text(Money.format(1200000, currencyCode: 'EGP')), findsOneWidget);

      // Current period transactions are reset.
      expect(find.text('No transactions yet'), findsOneWidget);
      expect(
        find.textContaining(
          'Your opening balance is ${Money.format(1000000, currencyCode: 'EGP')}',
        ),
        findsOneWidget,
      );
      expect(find.byType(BarChart), findsNothing);
      expect(find.text('Jan bills'), findsNothing);
    },
  );
}
