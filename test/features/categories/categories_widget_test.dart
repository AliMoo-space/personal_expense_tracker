import 'package:flutter_test/flutter_test.dart';
import 'package:personal_expense_tracker/data/database/app_database.dart';
import 'package:personal_expense_tracker/data/repositories/period_repository_impl.dart';
import 'package:personal_expense_tracker/data/repositories/transaction_repository_impl.dart';
import 'package:personal_expense_tracker/domain/entities/category.dart';
import 'package:personal_expense_tracker/domain/entities/transaction.dart';

import '../../test_helpers.dart';

/// Empty states and the delete flow after seeding was removed: the
/// app starts with no categories, so the screens must invite
/// creation, and deleting a category whose transactions have nowhere
/// to go must guide the user to create a replacement first instead
/// of silently falling back to a seeded "Other".
void main() {
  late AppDatabase db;

  Future<void> openCategoriesPage(WidgetTester tester) async {
    await tester.tap(find.text('الإعدادات'));
    await tester.pumpAndSettle();
    // 'التصنيفات' is both the section header and the navigation tile;
    // the tile is the last match.
    await tester.tap(find.text('التصنيفات').last);
    await tester.pumpAndSettle();
  }

  Future<void> openPaymentMethodsPage(WidgetTester tester) async {
    await tester.tap(find.text('الإعدادات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('طرق الدفع').last);
    await tester.pumpAndSettle();
  }

  tearDown(() async {
    try {
      await tearDownTestApp(db);
    } catch (_) {
      // The app may not have pumped; nothing to tear down.
    }
  });

  testWidgets('categories empty state invites creating the first one',
      (WidgetTester tester) async {
    db = await pumpTestApp(tester);
    await tester.pumpAndSettle();

    await openCategoriesPage(tester);
    expect(find.text('لا توجد تصنيفات بعد'), findsOneWidget);
    expect(find.textContaining('أنشئ أول تصنيف'), findsOneWidget);
    expect(find.text('تصنيف مصروف جديد'), findsOneWidget);
    expect(find.text('تصنيف دخل جديد'), findsOneWidget);

    await tester.tap(find.text('تصنيف مصروف جديد'));
    await tester.pumpAndSettle();
    expect(find.text('تصنيف جديد'), findsWidgets);
    expect(find.text('الاسم'), findsOneWidget);
  });

  testWidgets('payment methods empty state invites creating the first one',
      (WidgetTester tester) async {
    db = await pumpTestApp(tester);
    await tester.pumpAndSettle();

    await openPaymentMethodsPage(tester);
    expect(find.text('لا توجد طرق دفع بعد'), findsOneWidget);
    expect(find.textContaining('أضف أول طريقة دفع'), findsOneWidget);
    expect(find.text('طريقة دفع جديدة'), findsOneWidget);

    await tester.tap(find.text('طريقة دفع جديدة'));
    await tester.pumpAndSettle();
    expect(find.text('طريقة دفع جديدة'), findsWidgets);
    expect(find.text('الاسم'), findsOneWidget);
  });

  testWidgets(
      'deleting a used category with no replacement offers to create one',
      (WidgetTester tester) async {
    Future<void> seedUsedCategory(AppDatabase db) async {
      await PeriodRepositoryImpl(db).createFirstPeriod(
        name: 'P1',
        startDate: DateTime(2026, 1, 5),
        openingBalanceMinor: 0,
      );
      final foodId = await createTestCategory(
        db,
        name: 'Food',
        type: CategoryType.expense,
      );
      await TransactionRepositoryImpl(db).addTransaction(
        type: TransactionType.expense,
        amountMinor: 10000,
        categoryId: foodId,
        title: 'Lunch',
        date: DateTime(2026, 1, 10),
      );
    }

    db = await pumpTestApp(tester, seed: seedUsedCategory);
    await tester.pumpAndSettle();

    await openCategoriesPage(tester);
    expect(find.text('Food'), findsOneWidget);

    await tester.tap(find.byTooltip('حذف'));
    await tester.pumpAndSettle();
    // Blocked with guidance, not a silent failure: the dialog says
    // to create a replacement first and offers to do it.
    expect(find.textContaining('مفيش تصنيف تاني'), findsOneWidget);
    expect(find.text('تصنيف جديد'), findsOneWidget);

    await tester.tap(find.text('تصنيف جديد'));
    await tester.pumpAndSettle();
    // The category form opens for the same (expense) type.
    expect(find.text('الاسم'), findsOneWidget);

    // Nothing was deleted: the category and its transaction survive.
    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();
    expect(find.text('Food'), findsOneWidget);
    final categories = await db.select(db.categories).get();
    expect(categories, hasLength(1));
    expect((await db.select(db.transactions).get()), hasLength(1));
  });
}
