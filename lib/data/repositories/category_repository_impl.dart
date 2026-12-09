import 'package:drift/drift.dart';

import '../../core/errors/failures.dart';
import '../../domain/entities/category.dart' as domain;
import '../../domain/repositories/category_repository.dart';
import '../database/app_database.dart';
import '../database/tables.dart';

/// Drift implementation of [CategoryRepository].
///
/// Default categories are seeded on first use (10 expense + 6 income,
/// as specified). A category is never deleted while transactions use
/// it: the caller must move those transactions to a replacement
/// category of the same type first, and the move and the delete run in
/// one database transaction.
class CategoryRepositoryImpl implements CategoryRepository {
  CategoryRepositoryImpl(this._db);

  final AppDatabase _db;

  /// The seeded defaults: (name, type, icon name, ARGB color).
  static const List<(String, domain.CategoryType, String, int)> defaultCategories =
      <(String, domain.CategoryType, String, int)>[
        ('Food', domain.CategoryType.expense, 'restaurant', 0xFFEF6C00),
        ('Transportation', domain.CategoryType.expense, 'directions_car', 0xFF1976D2),
        ('Shopping', domain.CategoryType.expense, 'shopping_bag', 0xFF7B1FA2),
        ('Bills', domain.CategoryType.expense, 'receipt_long', 0xFF455A64),
        ('Health', domain.CategoryType.expense, 'health_and_safety', 0xFFC62828),
        ('Entertainment', domain.CategoryType.expense, 'movie', 0xFFAD1457),
        ('Education', domain.CategoryType.expense, 'school', 0xFF2E7D32),
        ('Housing', domain.CategoryType.expense, 'home', 0xFF6D4C41),
        ('Subscriptions', domain.CategoryType.expense, 'subscriptions', 0xFF00838F),
        ('Other', domain.CategoryType.expense, 'more_horiz', 0xFF757575),
        ('Salary', domain.CategoryType.income, 'work', 0xFF1B5E20),
        ('Freelance', domain.CategoryType.income, 'laptop', 0xFF1565C0),
        ('Business', domain.CategoryType.income, 'business', 0xFF4E342E),
        ('Investment', domain.CategoryType.income, 'trending_up', 0xFF00695C),
        ('Gifts', domain.CategoryType.income, 'card_giftcard', 0xFF6A1B9A),
        ('Other', domain.CategoryType.income, 'more_horiz', 0xFF757575),
      ];

  @override
  Future<void> ensureDefaults() async {
    final existing = await _db.select(_db.categories).get();
    if (existing.isNotEmpty) return;
    await _db.batch((Batch batch) {
      for (final def in defaultCategories) {
        batch.insert(
          _db.categories,
          CategoriesCompanion.insert(
            name: def.$1,
            type: def.$2.name,
            icon: def.$3,
            color: def.$4,
            isDefault: const Value<bool>(true),
          ),
        );
      }
    });
  }

  @override
  Future<List<domain.Category>> getAllCategories() async {
    final rows = await (_db.select(_db.categories)
          ..orderBy([
            (Categories c) => OrderingTerm.desc(c.type),
            (Categories c) => OrderingTerm.asc(c.name),
          ]))
        .get();
    return rows.map(_toEntity).toList();
  }

  @override
  Future<List<domain.Category>> getCategoriesByType(domain.CategoryType type) async {
    final rows = await (_db.select(_db.categories)
          ..where((c) => c.type.equals(type.name))
          ..orderBy([(Categories c) => OrderingTerm.asc(c.name)]))
        .get();
    return rows.map(_toEntity).toList();
  }

  @override
  Future<domain.Category?> getCategoryById(int id) async {
    final row = await (_db.select(_db.categories)
          ..where((c) => c.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : _toEntity(row);
  }

  @override
  Future<domain.Category> addCategory({
    required String name,
    required domain.CategoryType type,
    required String icon,
    required int color,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw const ValidationFailure('category_name_required');
    }
    if (await _existsWithName(trimmed, type)) {
      throw const ValidationFailure('category_already_exists');
    }
    final id = await _db.into(_db.categories).insert(
      CategoriesCompanion.insert(
        name: trimmed,
        type: type.name,
        icon: icon,
        color: color,
      ),
    );
    final created = await getCategoryById(id);
    return created!;
  }

  @override
  Future<domain.Category> updateCategory({
    required int id,
    required String name,
    required String icon,
    required int color,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw const ValidationFailure('category_name_required');
    }
    final existing = await getCategoryById(id);
    if (existing == null) {
      throw const NotFoundFailure('category_not_found');
    }
    if (await _existsWithName(trimmed, existing.type, excludeId: id)) {
      throw const ValidationFailure('category_already_exists');
    }
    await (_db.update(_db.categories)..where((c) => c.id.equals(id))).write(
      CategoriesCompanion(
        name: Value<String>(trimmed),
        icon: Value<String>(icon),
        color: Value<int>(color),
      ),
    );
    final updated = await getCategoryById(id);
    return updated!;
  }

  @override
  Future<void> deleteCategory(int id, {int? moveTransactionsToId}) async {
    final existing = await getCategoryById(id);
    if (existing == null) {
      throw const NotFoundFailure('category_not_found');
    }
    final usedBy = await countTransactionsForCategory(id);
    if (usedBy > 0) {
      if (moveTransactionsToId == null || moveTransactionsToId == id) {
        throw const ValidationFailure('category_has_transactions');
      }
      final target = await getCategoryById(moveTransactionsToId);
      if (target == null || target.type != existing.type) {
        throw const ValidationFailure('category_move_target_invalid');
      }
    }
    await _db.transaction(() async {
      if (usedBy > 0) {
        await (_db.update(_db.transactions)
              ..where((t) => t.categoryId.equals(id)))
            .write(
              TransactionsCompanion(
                categoryId: Value<int>(moveTransactionsToId!),
              ),
            );
      }
      await (_db.delete(_db.categories)..where((c) => c.id.equals(id))).go();
    });
  }

  @override
  Future<int> countTransactionsForCategory(int categoryId) async {
    final rows = await (_db.select(_db.transactions)
          ..where((t) => t.categoryId.equals(categoryId)))
        .get();
    return rows.length;
  }

  /// Case-insensitive duplicate check within one type.
  Future<bool> _existsWithName(
    String name,
    domain.CategoryType type, {
    int? excludeId,
  }) async {
    final rows = await (_db.select(_db.categories)
          ..where((c) => c.type.equals(type.name)))
        .get();
    final wanted = name.toLowerCase();
    return rows.any(
      (row) =>
          row.name.toLowerCase() == wanted &&
          (excludeId == null || row.id != excludeId),
    );
  }

  domain.Category _toEntity(Category row) => domain.Category(
    id: row.id,
    name: row.name,
    type: row.type == 'income' ? domain.CategoryType.income : domain.CategoryType.expense,
    icon: row.icon,
    color: row.color,
    isDefault: row.isDefault,
    createdAt: row.createdAt,
  );
}
