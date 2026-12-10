import 'package:drift/drift.dart';

import '../../core/errors/failures.dart';
import '../../core/utils/app_dates.dart';
import '../../core/utils/money.dart';
import '../../domain/entities/financial_period.dart' as period_domain;
import '../../domain/entities/transaction.dart' as domain;
import '../../domain/repositories/transaction_repository.dart';
import '../../domain/services/period_rules.dart';
import '../database/app_database.dart';
import '../database/tables.dart';

/// Drift implementation of [TransactionRepository].
///
/// The period is resolved from the transaction date at creation time
/// and stored as a snapshot ([domain.Transaction.periodId]). A later
/// reset never changes it, and the original date is never rewritten.
/// A transaction dated inside an already-closed period is still
/// stored — in its original period — and flagged so the UI can warn
/// the user; the closed period is never reopened.
class TransactionRepositoryImpl implements TransactionRepository {
  TransactionRepositoryImpl(this._db);

  final AppDatabase _db;

  @override
  Future<AddTransactionResult> addTransaction({
    required domain.TransactionType type,
    required int amountMinor,
    required int categoryId,
    required String title,
    required DateTime date,
    String? description,
    String? time,
    int? paymentMethodId,
    String? notes,
  }) async {
    if (!Money.isValidAmountMinor(amountMinor)) {
      throw const ValidationFailure('transaction_amount_invalid');
    }
    if (title.trim().isEmpty) {
      throw const ValidationFailure('transaction_title_required');
    }
    final periodRows = await _db.select(_db.financialPeriods).get();
    final periods = periodRows.map(_periodToEntity).toList();
    final period = PeriodRules.resolvePeriodForDate(date, periods);
    if (period == null) {
      throw const ValidationFailure('transaction_no_period_for_date');
    }
    final id = await _db.into(_db.transactions).insert(
      TransactionsCompanion.insert(
        type: type.name,
        amountMinor: amountMinor,
        categoryId: categoryId,
        periodId: Value<int?>(period.id),
        title: title.trim(),
        date: AppDates.startOfDay(date),
        description: description == null
            ? const Value<String?>(null)
            : Value<String?>(description),
        time: time == null ? const Value<String?>(null) : Value<String?>(time),
        paymentMethodId: paymentMethodId == null
            ? const Value<int?>(null)
            : Value<int?>(paymentMethodId),
        notes: notes == null
            ? const Value<String?>(null)
            : Value<String?>(notes),
      ),
    );
    final row = await (_db.select(_db.transactions)
          ..where((t) => t.id.equals(id)))
        .getSingle();
    return AddTransactionResult(
      transaction: _toEntity(row),
      wasClosedPeriod: !period.isActive,
    );
  }

  @override
  Future<AddTransactionResult> updateTransaction({
    required int id,
    required domain.TransactionType type,
    required int amountMinor,
    required int categoryId,
    required String title,
    required DateTime date,
    String? description,
    String? time,
    int? paymentMethodId,
    String? notes,
  }) async {
    if (!Money.isValidAmountMinor(amountMinor)) {
      throw const ValidationFailure('transaction_amount_invalid');
    }
    if (title.trim().isEmpty) {
      throw const ValidationFailure('transaction_title_required');
    }
    final existing = await (_db.select(_db.transactions)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (existing == null) {
      throw const NotFoundFailure('transaction_not_found');
    }
    final periodRows = await _db.select(_db.financialPeriods).get();
    final periods = periodRows.map(_periodToEntity).toList();
    final period = PeriodRules.resolvePeriodForDate(date, periods);
    if (period == null) {
      throw const ValidationFailure('transaction_no_period_for_date');
    }
    await (_db.update(_db.transactions)..where((t) => t.id.equals(id))).write(
      TransactionsCompanion(
        type: Value<String>(type.name),
        amountMinor: Value<int>(amountMinor),
        categoryId: Value<int>(categoryId),
        periodId: Value<int?>(period.id),
        title: Value<String>(title.trim()),
        date: Value<DateTime>(AppDates.startOfDay(date)),
        description: Value<String?>(description),
        time: Value<String?>(time),
        paymentMethodId: Value<int?>(paymentMethodId),
        notes: Value<String?>(notes),
        updatedAt: Value<DateTime>(DateTime.now()),
      ),
    );
    final row = await (_db.select(_db.transactions)
          ..where((t) => t.id.equals(id)))
        .getSingle();
    return AddTransactionResult(
      transaction: _toEntity(row),
      wasClosedPeriod: !period.isActive,
    );
  }

  @override
  Future<void> deleteTransaction(int id) async {
    final deleted = await (_db.delete(_db.transactions)
          ..where((t) => t.id.equals(id)))
        .go();
    if (deleted == 0) {
      throw const NotFoundFailure('transaction_not_found');
    }
  }

  @override
  Future<domain.Transaction?> getTransactionById(int id) async {
    final row = await (_db.select(_db.transactions)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : _toEntity(row);
  }

  @override
  Future<List<domain.Transaction>> getAllTransactions() async {
    final rows = await (_db.select(_db.transactions)
          ..orderBy([
            (Transactions t) => OrderingTerm.desc(t.date),
            (Transactions t) => OrderingTerm.desc(t.id),
          ]))
        .get();
    return rows.map(_toEntity).toList();
  }

  @override
  Future<List<domain.Transaction>> getTransactionsForPeriod(
    int periodId,
  ) async {
    final rows = await (_db.select(_db.transactions)
          ..where((t) => t.periodId.equals(periodId))
          ..orderBy([
            (Transactions t) => OrderingTerm.desc(t.date),
            (Transactions t) => OrderingTerm.desc(t.id),
          ]))
        .get();
    return rows.map(_toEntity).toList();
  }

  domain.Transaction _toEntity(Transaction row) => domain.Transaction(
    id: row.id,
    type: switch (row.type) {
      'income' => domain.TransactionType.income,
      'savings' => domain.TransactionType.savings,
      _ => domain.TransactionType.expense,
    },
    amountMinor: row.amountMinor,
    categoryId: row.categoryId,
    periodId: row.periodId ?? -1,
    title: row.title,
    description: row.description,
    date: row.date,
    time: row.time,
    paymentMethodId: row.paymentMethodId,
    notes: row.notes,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );

  // Period mapping used only to resolve the date's period.
  // Full period logic lives in PeriodRepositoryImpl.
  period_domain.FinancialPeriod _periodToEntity(FinancialPeriod row) =>
      period_domain.FinancialPeriod(
        id: row.id,
        name: row.name,
        startDate: row.startDate,
        endDate: row.endDate,
        budgetMinor: row.budgetMinor,
        openingBalanceMinor: row.openingBalance,
        closingBalanceMinor: row.closingBalance,
        status: row.status == 'active'
            ? period_domain.PeriodStatus.active
            : period_domain.PeriodStatus.closed,
        notes: row.notes,
        createdAt: row.createdAt,
        closedAt: row.closedAt,
      );
}
