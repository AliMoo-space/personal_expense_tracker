import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_expense_tracker/core/errors/failures.dart';
import 'package:personal_expense_tracker/data/database/app_database.dart';
import 'package:personal_expense_tracker/data/repositories/category_repository_impl.dart';
import 'package:personal_expense_tracker/data/repositories/period_repository_impl.dart';
import 'package:personal_expense_tracker/data/repositories/transaction_repository_impl.dart';
import 'package:personal_expense_tracker/domain/entities/category.dart';
import 'package:personal_expense_tracker/domain/entities/transaction.dart';

void main() {
  late AppDatabase db;
  late CategoryRepositoryImpl categories;
  late PeriodRepositoryImpl periods;
  late TransactionRepositoryImpl transactions;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    categories = CategoryRepositoryImpl(db);
    periods = PeriodRepositoryImpl(db);
    transactions = TransactionRepositoryImpl(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('ensureDefaults seeds 10 expense and 6 income categories', () async {
    await categories.ensureDefaults();
    final all = await categories.getAllCategories();
    expect(all, hasLength(16));
    expect(
      all.where((c) => c.type == CategoryType.expense),
      hasLength(10),
    );
    expect(
      all.where((c) => c.type == CategoryType.income),
      hasLength(6),
    );
    expect(all.every((c) => c.isDefault), isTrue);
    expect(
      all.map((c) => c.name),
      containsAll(<String>['Food', 'Salary', 'Other']),
    );
    // Second call is a no-op.
    await categories.ensureDefaults();
    expect(await categories.getAllCategories(), hasLength(16));
  });

  test('duplicate names are rejected per type, case-insensitive', () async {
    await categories.ensureDefaults();
    await expectLater(
      () => categories.addCategory(
        name: 'food',
        type: CategoryType.expense,
        icon: 'circle',
        color: 0xFF000000,
      ),
      throwsA(
        isA<ValidationFailure>().having(
          (f) => f.message,
          'message',
          'category_already_exists',
        ),
      ),
    );
    // Same name for the other type is fine.
    final other = await categories.addCategory(
      name: 'Food',
      type: CategoryType.income,
      icon: 'circle',
      color: 0xFF000000,
    );
    expect(other.name, 'Food');
  });

  test('empty names are rejected', () async {
    await expectLater(
      () => categories.addCategory(
        name: '   ',
        type: CategoryType.expense,
        icon: 'circle',
        color: 0xFF000000,
      ),
      throwsA(isA<ValidationFailure>()),
    );
  });

  test('update renames a category', () async {
    await categories.ensureDefaults();
    final food = (await categories.getCategoriesByType(CategoryType.expense))
        .firstWhere((c) => c.name == 'Food');
    final updated = await categories.updateCategory(
      id: food.id,
      name: 'Groceries',
      icon: 'shopping_bag',
      color: 0xFF0000FF,
    );
    expect(updated.name, 'Groceries');
    expect(updated.icon, 'shopping_bag');
    expect(updated.type, CategoryType.expense);
  });

  test('deleting an unused category just deletes it', () async {
    await categories.ensureDefaults();
    final food = (await categories.getCategoriesByType(CategoryType.expense))
        .firstWhere((c) => c.name == 'Food');
    await categories.deleteCategory(food.id);
    expect(await categories.getCategoryById(food.id), isNull);
    expect(
      await categories.countTransactionsForCategory(food.id),
      0,
    );
  });

  test('deleting a used category without a move target fails', () async {
    await categories.ensureDefaults();
    await periods.createFirstPeriod(
      name: 'P1',
      startDate: DateTime(2026, 1, 5),
      openingBalanceMinor: 0,
    );
    final food = (await categories.getCategoriesByType(CategoryType.expense))
        .firstWhere((c) => c.name == 'Food');
    await transactions.addTransaction(
      type: TransactionType.expense,
      amountMinor: 10000,
      categoryId: food.id,
      title: 'Lunch',
      date: DateTime(2026, 1, 10),
    );
    await expectLater(
      () => categories.deleteCategory(food.id),
      throwsA(
        isA<ValidationFailure>().having(
          (f) => f.message,
          'message',
          'category_has_transactions',
        ),
      ),
    );
    expect(await categories.getCategoryById(food.id), isNotNull);
  });

  test('deleting a used category moves its transactions first', () async {
    await categories.ensureDefaults();
    await periods.createFirstPeriod(
      name: 'P1',
      startDate: DateTime(2026, 1, 5),
      openingBalanceMinor: 0,
    );
    final food = (await categories.getCategoriesByType(CategoryType.expense))
        .firstWhere((c) => c.name == 'Food');
    final other = (await categories.getCategoriesByType(CategoryType.expense))
        .firstWhere((c) => c.name == 'Other');
    await transactions.addTransaction(
      type: TransactionType.expense,
      amountMinor: 10000,
      categoryId: food.id,
      title: 'Lunch',
      date: DateTime(2026, 1, 10),
    );
    await categories.deleteCategory(food.id, moveTransactionsToId: other.id);
    expect(await categories.getCategoryById(food.id), isNull);
    final remaining = await transactions.getAllTransactions();
    expect(remaining, hasLength(1));
    expect(remaining.first.categoryId, other.id);
  });

  test('moving to a category of the other type fails', () async {
    await categories.ensureDefaults();
    await periods.createFirstPeriod(
      name: 'P1',
      startDate: DateTime(2026, 1, 5),
      openingBalanceMinor: 0,
    );
    final food = (await categories.getCategoriesByType(CategoryType.expense))
        .firstWhere((c) => c.name == 'Food');
    final salary = (await categories.getCategoriesByType(CategoryType.income))
        .firstWhere((c) => c.name == 'Salary');
    await transactions.addTransaction(
      type: TransactionType.expense,
      amountMinor: 10000,
      categoryId: food.id,
      title: 'Lunch',
      date: DateTime(2026, 1, 10),
    );
    await expectLater(
      () => categories.deleteCategory(
        food.id,
        moveTransactionsToId: salary.id,
      ),
      throwsA(isA<ValidationFailure>()),
    );
  });
}
