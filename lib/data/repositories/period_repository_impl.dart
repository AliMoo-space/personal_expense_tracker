import 'package:drift/drift.dart';

import '../../core/errors/failures.dart';
import '../../core/utils/app_dates.dart';
import '../../domain/entities/financial_period.dart' as domain;
import '../../domain/entities/period_summary.dart';
import '../../domain/repositories/period_repository.dart';
import '../../domain/services/period_rules.dart';
import '../database/app_database.dart';
import '../database/tables.dart';

/// Drift implementation of [PeriodRepository].
///
/// The manual reset runs inside a single database transaction: either
/// the old period is closed AND the new one is opened, or nothing
/// changes at all. A second active period is also blocked at the
/// database level by the partial unique index.
class PeriodRepositoryImpl implements PeriodRepository {
  PeriodRepositoryImpl(this._db);

  final AppDatabase _db;

  @override
  Future<domain.FinancialPeriod?> getActivePeriod() async {
    final row = await (_db.select(_db.financialPeriods)
          ..where((p) => p.status.equals('active')))
        .getSingleOrNull();
    return row == null ? null : _toEntity(row);
  }

  @override
  Future<List<domain.FinancialPeriod>> getAllPeriods() async {
    final rows = await (_db.select(_db.financialPeriods)
          ..orderBy([
            (FinancialPeriods p) => OrderingTerm.desc(p.startDate),
          ]))
        .get();
    return rows.map(_toEntity).toList();
  }

  @override
  Future<domain.FinancialPeriod?> getPeriodById(int id) async {
    final row = await (_db.select(_db.financialPeriods)
          ..where((p) => p.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : _toEntity(row);
  }

  @override
  Future<domain.FinancialPeriod?> findPeriodForDate(DateTime date) async {
    final periods = await getAllPeriods();
    return PeriodRules.resolvePeriodForDate(date, periods);
  }

  @override
  Future<PeriodSummary> getSummary(int periodId) async {
    final period = await getPeriodById(periodId);
    if (period == null) {
      throw const NotFoundFailure('period_not_found');
    }
    return _summaryFor(period);
  }

  @override
  Future<List<PeriodSummary>> getAllSummaries() async {
    final periods = await getAllPeriods();
    final summaries = <PeriodSummary>[];
    for (final period in periods) {
      summaries.add(await _summaryFor(period));
    }
    return summaries;
  }

  @override
  Future<int> getTotalBalanceMinor() async {
    // The real, accumulated balance. It is NOT the active period's
    // closing balance alone: a late transaction dated inside a closed
    // period changes that period's net after the reset, and a reset
    // may carry a documented opening adjustment. So the total is:
    //   first period's opening
    //   + net movement of every period (current values)
    //   + every reset's opening adjustment, recovered as
    //     opening(next) - stored closing(previous).
    final periods = await getAllPeriods();
    if (periods.isEmpty) return 0;
    final ascending = periods.reversed.toList();
    var total = ascending.first.openingBalanceMinor;
    domain.FinancialPeriod? previous;
    for (final period in ascending) {
      final summary = await _summaryFor(period);
      if (previous != null) {
        final previousClosing =
            previous.closingBalanceMinor ??
            previous.openingBalanceMinor +
                (await _summaryFor(previous)).netMinor;
        total += period.openingBalanceMinor - previousClosing;
      }
      total += summary.netMinor;
      previous = period;
    }
    return total;
  }

  @override
  Future<domain.FinancialPeriod> createFirstPeriod({
    required String name,
    required DateTime startDate,
    required int openingBalanceMinor,
    String? notes,
  }) async {
    if (openingBalanceMinor < 0) {
      throw const ValidationFailure('period_opening_balance_negative');
    }
    final existing = await _db.select(_db.financialPeriods).get();
    if (existing.isNotEmpty) {
      throw const ValidationFailure('period_already_exists');
    }
    final day = AppDates.startOfDay(startDate);
    final id = await _db.into(_db.financialPeriods).insert(
      FinancialPeriodsCompanion.insert(
        name: name,
        startDate: day,
        openingBalance: Value<int>(openingBalanceMinor),
        notes: notes == null
            ? const Value<String?>(null)
            : Value<String?>(notes),
      ),
    );
    final created = await getPeriodById(id);
    return created!;
  }

  @override
  Future<domain.FinancialPeriod> resetPeriod({
    required String name,
    required DateTime newStartDate,
    DateTime? newEndDate,
    int openingAdjustmentMinor = 0,
    String? notes,
  }) async {
    final newStart = AppDates.startOfDay(newStartDate);
    final newEnd = newEndDate == null
        ? null
        : AppDates.startOfDay(newEndDate);
    return _db.transaction(() async {
      final activeRow = await (_db.select(_db.financialPeriods)
            ..where((p) => p.status.equals('active')))
          .getSingleOrNull();
      if (activeRow == null) {
        throw const NotFoundFailure('period_no_active');
      }
      final active = _toEntity(activeRow);
      final allRows = await _db.select(_db.financialPeriods).get();
      final allPeriods = allRows.map(_toEntity).toList();
      PeriodRules.validateResetStartDate(
        newStartDate: newStart,
        activePeriod: active,
      );
      // The active period is being closed as part of this reset, so
      // validate the new range against the periods as they will look
      // after the close (active period ending the day before the new
      // start), not against its current open-ended range.
      final closingEnd = PeriodRules.closingEndDateFor(
        activePeriod: active,
        newStartDate: newStart,
      );
      final periodsAfterClose = allPeriods
          .map(
            (p) => p.id == active.id ? p.copyWith(endDate: closingEnd) : p,
          )
          .toList();
      PeriodRules.validateNewPeriodDates(
        startDate: newStart,
        endDate: newEnd,
        existingPeriods: periodsAfterClose,
      );

      final summary = await _summaryFor(active);
      final closingBalance = PeriodRules.closingBalance(
        openingBalanceMinor: active.openingBalanceMinor,
        totalIncomeMinor: summary.totalIncomeMinor,
        totalExpenseMinor: summary.totalExpenseMinor,
      );

      await (_db.update(_db.financialPeriods)
            ..where((p) => p.id.equals(active.id)))
          .write(
            FinancialPeriodsCompanion(
              status: const Value<String>('closed'),
              endDate: Value<DateTime>(closingEnd),
              closingBalance: Value<int?>(closingBalance),
              closedAt: Value<DateTime?>(DateTime.now()),
            ),
          );

      final newOpening = PeriodRules.openingBalanceAfterReset(
        previousClosingBalanceMinor: closingBalance,
        openingAdjustmentMinor: openingAdjustmentMinor,
      );
      // The adjustment is part of the stored opening balance; record
      // it in the notes so the new period documents why its opening
      // balance differs from the previous closing balance.
      final trimmedNotes = (notes ?? '').trim();
      final storedNotes = openingAdjustmentMinor == 0
          ? (trimmedNotes.isEmpty ? null : trimmedNotes)
          : 'opening_adjustment_minor=$openingAdjustmentMinor'
                '${trimmedNotes.isEmpty ? '' : '\n$trimmedNotes'}';
      final newId = await _db.into(_db.financialPeriods).insert(
        FinancialPeriodsCompanion.insert(
          name: name,
          startDate: newStart,
          endDate: newEnd == null
              ? const Value<DateTime?>(null)
              : Value<DateTime>(newEnd),
          openingBalance: Value<int>(newOpening),
          notes: storedNotes == null
              ? const Value<String?>(null)
              : Value<String?>(storedNotes),
        ),
      );
      final created = await (_db.select(_db.financialPeriods)
            ..where((p) => p.id.equals(newId)))
          .getSingle();
      return _toEntity(created);
    });
  }

  @override
  Future<void> deletePeriod(int id) async {
    await _db.transaction(() async {
      final row = await (_db.select(_db.financialPeriods)
            ..where((p) => p.id.equals(id)))
          .getSingleOrNull();
      if (row == null) {
        throw const NotFoundFailure('period_not_found');
      }
      // Transactions are never deleted with a period: refuse while
      // any transaction still belongs to it, so nothing is orphaned
      // (the FK would otherwise null their period link).
      final transactionCount = await (_db.selectOnly(_db.transactions)
            ..addColumns([_db.transactions.id.count()])
            ..where(_db.transactions.periodId.equals(id)))
          .map((row) => row.read(_db.transactions.id.count()) ?? 0)
          .getSingle();
      if (transactionCount > 0) {
        throw const ValidationFailure('period_has_transactions');
      }
      // Budgets cascade at the database level (FK onDelete cascade),
      // so deleting the row removes the period and its budgets in
      // the same transaction.
      await (_db.delete(_db.financialPeriods)
            ..where((p) => p.id.equals(id)))
          .go();
    });
  }

  @override
  Future<domain.FinancialPeriod> renamePeriod({
    required int id,
    required String name,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw const ValidationFailure('period_name_required');
    }
    if (trimmed.length > 120) {
      throw const ValidationFailure('period_name_too_long');
    }
    final updated = await _db.transaction(() async {
      final row = await (_db.select(_db.financialPeriods)
            ..where((p) => p.id.equals(id)))
          .getSingleOrNull();
      if (row == null) {
        throw const NotFoundFailure('period_not_found');
      }
      await (_db.update(_db.financialPeriods)
            ..where((p) => p.id.equals(id)))
          .write(FinancialPeriodsCompanion(name: Value<String>(trimmed)));
      final fresh = await (_db.select(_db.financialPeriods)
            ..where((p) => p.id.equals(id)))
          .getSingle();
      return _toEntity(fresh);
    });
    return updated;
  }

  Future<PeriodSummary> _summaryFor(domain.FinancialPeriod period) async {
    final rows = await (_db.select(_db.transactions)
          ..where((t) => t.periodId.equals(period.id)))
        .get();
    var income = 0;
    var expense = 0;
    for (final row in rows) {
      if (row.type == 'income') {
        income += row.amountMinor;
      } else {
        expense += row.amountMinor;
      }
    }
    return PeriodSummary(
      period: period,
      totalIncomeMinor: income,
      totalExpenseMinor: expense,
      transactionCount: rows.length,
    );
  }

  domain.FinancialPeriod _toEntity(FinancialPeriod row) =>
      domain.FinancialPeriod(
        id: row.id,
        name: row.name,
        startDate: row.startDate,
        endDate: row.endDate,
        openingBalanceMinor: row.openingBalance,
        closingBalanceMinor: row.closingBalance,
        status: row.status == 'active'
            ? domain.PeriodStatus.active
            : domain.PeriodStatus.closed,
        notes: row.notes,
        createdAt: row.createdAt,
        closedAt: row.closedAt,
      );
}
