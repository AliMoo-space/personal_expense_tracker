import 'package:flutter_test/flutter_test.dart';
import 'package:personal_expense_tracker/domain/services/budget_math.dart';

void main() {
  group('usageRatio', () {
    test('spent over limit', () {
      expect(
        BudgetMath.usageRatio(spentMinor: 5000, limitMinor: 10000),
        0.5,
      );
      expect(
        BudgetMath.usageRatio(spentMinor: 10000, limitMinor: 10000),
        1.0,
      );
      expect(
        BudgetMath.usageRatio(spentMinor: 15000, limitMinor: 10000),
        1.5,
      );
    });

    test('zero spent and zero limit are safe', () {
      expect(BudgetMath.usageRatio(spentMinor: 0, limitMinor: 10000), 0);
      expect(BudgetMath.usageRatio(spentMinor: 5000, limitMinor: 0), 0);
    });
  });

  group('remainingMinor', () {
    test('limit minus spent, negative when exceeded', () {
      expect(
        BudgetMath.remainingMinor(spentMinor: 4000, limitMinor: 10000),
        6000,
      );
      expect(
        BudgetMath.remainingMinor(spentMinor: 10000, limitMinor: 10000),
        0,
      );
      expect(
        BudgetMath.remainingMinor(spentMinor: 12000, limitMinor: 10000),
        -2000,
      );
    });
  });

  group('statusFor', () {
    test('on track below 80%', () {
      expect(BudgetMath.statusFor(0), BudgetStatus.onTrack);
      expect(BudgetMath.statusFor(0.79), BudgetStatus.onTrack);
    });

    test('near the limit from 80% up to 100%', () {
      expect(BudgetMath.statusFor(0.8), BudgetStatus.nearLimit);
      expect(BudgetMath.statusFor(0.99), BudgetStatus.nearLimit);
    });

    test('over at 100% and beyond', () {
      expect(BudgetMath.statusFor(1.0), BudgetStatus.overLimit);
      expect(BudgetMath.statusFor(1.5), BudgetStatus.overLimit);
    });
  });
}
