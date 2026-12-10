import 'package:drift/drift.dart';

import '../../core/errors/failures.dart';
import '../../core/utils/app_dates.dart';
import '../../core/utils/money.dart';
import '../../domain/entities/financial_period.dart' as period_domain;
import '../../domain/entities/recurring_transaction.dart' as domain;
import '../../domain/entities/transaction.dart' as tx_domain;
import '../../domain/repositories/recurring_repository.dart';
import '../../domain/services/period_rules.dart';
import '../../domain/services/recurrence_rules.dart';
import '../database/app_database.dart';
import '../database/tables.dart';

/// Drift implementation of [RecurringRepository].
///
/// Generation is idempotent by construction: every due date that
/// is processed gets an occurrence row (unique on recurring_id +
/// due_date), and [RecurringTransaction.lastGeneratedDate] is the
/// cursor generation resumes from. Running generation again — on
/// app restart, after a reset, or after opening the page — can
/// therefore never create the same transaction twice. A new
/// financial period never regenerates old occurrences: generation
/// only walks due dates after the cursor.
///
/// A due date no financial period covers is recorded as an
/// occurrence with no transaction (skipped, not retried): a
/// transaction cannot exist without a period (Phase 2 rule), and
/// retrying it forever would be noise. The skipped count is
/// reported so the UI can say so.
class RecurringRepositoryImpl implements RecurringRepository {
  RecurringRepositoryImpl(this._db);

  final AppDatabase _db;

  @override
  Future<List<domain.RecurringTransaction>> getAllRecurring() async {
    final rows = await (_db.select(_db.recurringTransactions)
          ..orderBy([
            (RecurringTransactions r) => OrderingTerm.desc(r.createdAt),
            (RecurringTransactions r) => OrderingTerm.desc(r.id),
          ]))
        .get();
    return rows.map(_toEntity).toList();
  }

  @override
  Future<domain.RecurringTransaction?> getRecurringById(int id) async {
    final row = await (_db.select(_db.recurringTransactions)
          ..where((r) => r.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : _toEntity(row);
  }

  @override
  Future<domain.RecurringTransaction> createRecurring({
    required String title,
    required String type,
    required int amountMinor,
    required int categoryId,
    int? paymentMethodId,
    required domain.RecurrenceFrequency frequency,
    required DateTime startDate,
    DateTime? endDate,
  }) async {
    _validateInput(
      title: title,
      amountMinor: amountMinor,
      startDate: startDate,
      endDate: endDate,
    );
    await _requireCategory(categoryId);
    final id = await _db.into(_db.recurringTransactions).insert(
      RecurringTransactionsCompanion.insert(
        type: type,
        title: title.trim(),
        amountMinor: amountMinor,
        categoryId: categoryId,
        paymentMethodId: paymentMethodId == null
            ? const Value<int?>(null)
            : Value<int>(paymentMethodId),
        frequency: frequency.name,
        startDate: AppDates.startOfDay(startDate),
        endDate: endDate == null
            ? const Value<DateTime?>(null)
            : Value<DateTime?>(AppDates.startOfDay(endDate)),
      ),
    );
    final row = await (_db.select(_db.recurringTransactions)
          ..where((r) => r.id.equals(id)))
        .getSingle();
    return _toEntity(row);
  }

  @override
  Future<domain.RecurringTransaction> updateRecurring({
    required int id,
    required String title,
    required String type,
    required int amountMinor,
    required int categoryId,
    int? paymentMethodId,
    required domain.RecurrenceFrequency frequency,
    required DateTime startDate,
    DateTime? endDate,
  }) async {
    _validateInput(
      title: title,
      amountMinor: amountMinor,
      startDate: startDate,
      endDate: endDate,
    );
    await _requireCategory(categoryId);
    final existing = await (_db.select(_db.recurringTransactions)
          ..where((r) => r.id.equals(id)))
        .getSingleOrNull();
    if (existing == null) {
      throw const NotFoundFailure('recurring_not_found');
    }
    // The generation cursor is kept: occurrences already
    // processed stay processed, and future dues continue from the
    // last processed due date with the new settings.
    await (_db.update(_db.recurringTransactions)
          ..where((r) => r.id.equals(id)))
        .write(
          RecurringTransactionsCompanion(
            type: Value<String>(type),
            title: Value<String>(title.trim()),
            amountMinor: Value<int>(amountMinor),
            categoryId: Value<int>(categoryId),
            paymentMethodId: Value<int?>(paymentMethodId),
            frequency: Value<String>(frequency.name),
            startDate: Value<DateTime>(AppDates.startOfDay(startDate)),
            endDate: endDate == null
                ? const Value<DateTime?>(null)
                : Value<DateTime?>(AppDates.startOfDay(endDate)),
          ),
        );
    final row = await (_db.select(_db.recurringTransactions)
          ..where((r) => r.id.equals(id)))
        .getSingle();
    return _toEntity(row);
  }

  @override
  Future<void> deleteRecurring(int id) async {
    final deleted = await (_db.delete(_db.recurringTransactions)
          ..where((r) => r.id.equals(id)))
        .go();
    if (deleted == 0) {
      throw const NotFoundFailure('recurring_not_found');
    }
  }

  @override
  Future<domain.RecurringTransaction> setActive(
    int id,
    bool isActive,
  ) async {
    final existing = await (_db.select(_db.recurringTransactions)
          ..where((r) => r.id.equals(id)))
        .getSingleOrNull();
    if (existing == null) {
      throw const NotFoundFailure('recurring_not_found');
    }
    await (_db.update(_db.recurringTransactions)
          ..where((r) => r.id.equals(id)))
        .write(
          RecurringTransactionsCompanion(isActive: Value<bool>(isActive)),
        );
    final row = await (_db.select(_db.recurringTransactions)
          ..where((r) => r.id.equals(id)))
        .getSingle();
    return _toEntity(row);
  }

  @override
  Future<GenerationResult> generateDueOccurrences({
    DateTime? upTo,
  }) async {
    final upToDay = AppDates.startOfDay(upTo ?? DateTime.now());
    return _db.transaction(() async {
      final periodRows = await _db.select(_db.financialPeriods).get();
      final periods = periodRows.map(_periodToEntity).toList();
      final rules = await (_db.select(_db.recurringTransactions)
            ..where((r) => r.isActive.equals(true)))
          .get();
      var generated = 0;
      var skipped = 0;
      for (final rule in rules) {
        final start = AppDates.startOfDay(rule.startDate);
        var due = rule.lastGeneratedDate == null
            ? start
            : RecurrenceRules.nextDueDate(
                rule.lastGeneratedDate!,
                _frequencyFromName(rule.frequency),
                start,
              );
        DateTime? lastProcessed;
        while (!due.isAfter(upToDay) &&
            (rule.endDate == null ||
                !due.isAfter(AppDates.startOfDay(rule.endDate!)))) {
          final already = await (_db.select(_db.recurringOccurrences)
                ..where((o) => o.recurringId.equals(rule.id))
                ..where((o) => o.dueDate.equals(due)))
              .getSingleOrNull();
          if (already == null) {
            final period = PeriodRules.resolvePeriodForDate(due, periods);
            if (period != null) {
              final transactionId = await _db
                  .into(_db.transactions)
                  .insert(
                    TransactionsCompanion.insert(
                      type: rule.type,
                      amountMinor: rule.amountMinor,
                      categoryId: rule.categoryId,
                      periodId: Value<int?>(period.id),
                      title: rule.title,
                      date: due,
                      paymentMethodId: rule.paymentMethodId == null
                          ? const Value<int?>(null)
                          : Value<int>(rule.paymentMethodId!),
                    ),
                  );
              await _db.into(_db.recurringOccurrences).insert(
                RecurringOccurrencesCompanion.insert(
                  recurringId: rule.id,
                  dueDate: due,
                  transactionId: Value<int?>(transactionId),
                ),
              );
              generated++;
            } else {
              // No period covers this due date: record the
              // occurrence without a transaction so it is never
              // retried, and report it as skipped.
              await _db.into(_db.recurringOccurrences).insert(
                RecurringOccurrencesCompanion.insert(
                  recurringId: rule.id,
                  dueDate: due,
                ),
              );
              skipped++;
            }
          }
          lastProcessed = due;
          due = RecurrenceRules.nextDueDate(
            due,
            _frequencyFromName(rule.frequency),
            start,
          );
        }
        if (lastProcessed != null) {
          await (_db.update(_db.recurringTransactions)
                ..where((r) => r.id.equals(rule.id)))
              .write(
                RecurringTransactionsCompanion(
                  lastGeneratedDate: Value<DateTime?>(lastProcessed),
                ),
              );
        }
      }
      return GenerationResult(generated: generated, skipped: skipped);
    });
  }

  void _validateInput({
    required String title,
    required int amountMinor,
    required DateTime startDate,
    required DateTime? endDate,
  }) {
    if (title.trim().isEmpty) {
      throw const ValidationFailure('recurring_title_required');
    }
    if (!Money.isValidAmountMinor(amountMinor)) {
      throw const ValidationFailure('recurring_amount_invalid');
    }
    if (endDate != null &&
        AppDates.startOfDay(endDate).isBefore(AppDates.startOfDay(startDate))) {
      throw const ValidationFailure('recurring_end_before_start');
    }
  }

  Future<void> _requireCategory(int categoryId) async {
    final category = await (_db.select(_db.categories)
          ..where((c) => c.id.equals(categoryId)))
        .getSingleOrNull();
    if (category == null) {
      throw const NotFoundFailure('category_not_found');
    }
  }

  domain.RecurringTransaction _toEntity(RecurringTransaction row) =>
      domain.RecurringTransaction(
        id: row.id,
        type: switch (row.type) {
          'income' => tx_domain.TransactionType.income,
          'savings' => tx_domain.TransactionType.savings,
          _ => tx_domain.TransactionType.expense,
        },
        title: row.title,
        amountMinor: row.amountMinor,
        categoryId: row.categoryId,
        paymentMethodId: row.paymentMethodId,
        frequency: _frequencyFromName(row.frequency),
        startDate: row.startDate,
        endDate: row.endDate,
        isActive: row.isActive,
        lastGeneratedDate: row.lastGeneratedDate,
        createdAt: row.createdAt,
      );

  domain.RecurrenceFrequency _frequencyFromName(String name) =>
      switch (name) {
        'daily' => domain.RecurrenceFrequency.daily,
        'weekly' => domain.RecurrenceFrequency.weekly,
        'monthly' => domain.RecurrenceFrequency.monthly,
        'yearly' => domain.RecurrenceFrequency.yearly,
        _ => domain.RecurrenceFrequency.monthly,
      };

  // Period mapping used only to resolve a due date's period.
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
