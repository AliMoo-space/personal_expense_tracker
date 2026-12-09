import 'package:equatable/equatable.dart';

import '../services/budget_math.dart';
import 'budget.dart';

/// A budget together with what was actually spent against it in its
/// period. All amounts are minor units.
class BudgetProgress extends Equatable {
  const BudgetProgress({required this.budget, required this.spentMinor});

  final Budget budget;

  /// Expenses of the budget's category (or all expenses for an
  /// overall budget) inside the budget's period.
  final int spentMinor;

  /// Spent / limit, 0.0 when the limit is 0. May exceed 1.0.
  double get usageRatio => BudgetMath.usageRatio(
    spentMinor: spentMinor,
    limitMinor: budget.limitMinor,
  );

  /// Limit minus spent. Negative when the budget is exceeded.
  int get remainingMinor => BudgetMath.remainingMinor(
    spentMinor: spentMinor,
    limitMinor: budget.limitMinor,
  );

  BudgetStatus get status => BudgetMath.statusFor(usageRatio);

  bool get isOverLimit => status == BudgetStatus.overLimit;
  bool get isNearLimit => status == BudgetStatus.nearLimit;

  @override
  List<Object?> get props => <Object?>[budget, spentMinor];
}
