import 'package:flutter_test/flutter_test.dart';
import 'package:personal_expense_tracker/core/errors/failures.dart';
import 'package:personal_expense_tracker/domain/entities/financial_period.dart';
import 'package:personal_expense_tracker/domain/services/period_rules.dart';

FinancialPeriod period({
  int id = 1,
  DateTime? start,
  DateTime? end,
  int opening = 0,
  PeriodStatus status = PeriodStatus.active,
}) => FinancialPeriod(
  id: id,
  name: 'Period $id',
  startDate: start ?? DateTime(2026, 1, 5),
  endDate: end,
  openingBalanceMinor: opening,
  closingBalanceMinor: null,
  status: status,
  notes: null,
  createdAt: DateTime(2026, 1, 5),
  closedAt: null,
);

void main() {
  group('resolvePeriodForDate', () {
    final periods = <FinancialPeriod>[
      period(
        id: 1,
        start: DateTime(2026, 1, 5),
        end: DateTime(2026, 2, 11),
        status: PeriodStatus.closed,
      ),
      period(id: 2, start: DateTime(2026, 2, 12)),
    ];

    test('finds the period containing the date, both ends inclusive', () {
      expect(PeriodRules.resolvePeriodForDate(DateTime(2026, 1, 5), periods)?.id, 1);
      expect(PeriodRules.resolvePeriodForDate(DateTime(2026, 2, 11), periods)?.id, 1);
      expect(PeriodRules.resolvePeriodForDate(DateTime(2026, 2, 12), periods)?.id, 2);
      expect(PeriodRules.resolvePeriodForDate(DateTime(2027, 6, 1), periods)?.id, 2);
    });

    test('returns null before the first period and inside a gap', () {
      expect(PeriodRules.resolvePeriodForDate(DateTime(2026, 1, 4), periods), isNull);
      final gapped = <FinancialPeriod>[
        period(id: 1, start: DateTime(2026, 1, 5), end: DateTime(2026, 1, 31)),
        period(id: 2, start: DateTime(2026, 2, 10)),
      ];
      expect(PeriodRules.resolvePeriodForDate(DateTime(2026, 2, 5), gapped), isNull);
    });
  });

  group('rangesOverlap', () {
    test('adjacent ranges do not overlap', () {
      expect(
        PeriodRules.rangesOverlap(
          DateTime(2026, 1, 5),
          DateTime(2026, 2, 11),
          DateTime(2026, 2, 12),
          null,
        ),
        isFalse,
      );
    });

    test('sharing one day overlaps', () {
      expect(
        PeriodRules.rangesOverlap(
          DateTime(2026, 1, 5),
          DateTime(2026, 2, 11),
          DateTime(2026, 2, 11),
          null,
        ),
        isTrue,
      );
      expect(
        PeriodRules.rangesOverlap(
          DateTime(2026, 1, 5),
          null,
          DateTime(2026, 3, 1),
          DateTime(2026, 3, 31),
        ),
        isTrue,
      );
    });
  });

  group('validateNewPeriodDates', () {
    test('end before start throws', () {
      expect(
        () => PeriodRules.validateNewPeriodDates(
          startDate: DateTime(2026, 2, 12),
          endDate: DateTime(2026, 2, 11),
          existingPeriods: const <FinancialPeriod>[],
        ),
        throwsA(
          isA<ValidationFailure>().having(
            (f) => f.message,
            'message',
            'period_end_before_start',
          ),
        ),
      );
    });

    test('overlap with an existing period throws', () {
      expect(
        () => PeriodRules.validateNewPeriodDates(
          startDate: DateTime(2026, 2, 1),
          endDate: null,
          existingPeriods: <FinancialPeriod>[
            period(start: DateTime(2026, 1, 5), end: DateTime(2026, 2, 11)),
          ],
        ),
        throwsA(
          isA<ValidationFailure>().having(
            (f) => f.message,
            'message',
            'period_overlaps_existing',
          ),
        ),
      );
    });
  });

  group('validateResetStartDate', () {
    test('new start must be after the previous explicit end date', () {
      final active = period(
        start: DateTime(2026, 1, 5),
        end: DateTime(2026, 2, 11),
      );
      expect(
        () => PeriodRules.validateResetStartDate(
          newStartDate: DateTime(2026, 2, 11),
          activePeriod: active,
        ),
        throwsA(isA<ValidationFailure>()),
      );
      // The day after the end date is fine.
      PeriodRules.validateResetStartDate(
        newStartDate: DateTime(2026, 2, 12),
        activePeriod: active,
      );
    });

    test('with no end date, new start must be after the start date', () {
      final active = period(start: DateTime(2026, 1, 5));
      expect(
        () => PeriodRules.validateResetStartDate(
          newStartDate: DateTime(2026, 1, 5),
          activePeriod: active,
        ),
        throwsA(isA<ValidationFailure>()),
      );
      PeriodRules.validateResetStartDate(
        newStartDate: DateTime(2026, 1, 6),
        activePeriod: active,
      );
    });
  });

  test('closingEndDateFor keeps an explicit end, else day before new start', () {
    expect(
      PeriodRules.closingEndDateFor(
        activePeriod: period(
          start: DateTime(2026, 1, 5),
          end: DateTime(2026, 2, 11),
        ),
        newStartDate: DateTime(2026, 2, 12),
      ),
      DateTime(2026, 2, 11),
    );
    expect(
      PeriodRules.closingEndDateFor(
        activePeriod: period(start: DateTime(2026, 1, 5)),
        newStartDate: DateTime(2026, 2, 12),
      ),
      DateTime(2026, 2, 11),
    );
  });

  test('closing and opening balance math', () {
    expect(
      PeriodRules.closingBalance(
        openingBalanceMinor: 1000000,
        totalIncomeMinor: 500000,
        totalExpenseMinor: 300000,
      ),
      1200000,
    );
    expect(
      PeriodRules.openingBalanceAfterReset(
        previousClosingBalanceMinor: 600000,
        openingAdjustmentMinor: -5000,
      ),
      595000,
    );
  });

  test('defaultNameFor uses the start date', () {
    expect(
      PeriodRules.defaultNameFor(DateTime(2026, 1, 5)),
      '2026-01-05',
    );
  });
}
