/// Pure budget math. No Flutter, no database, so every function
/// here is unit-tested directly.
abstract final class BudgetMath {
  /// Usage at or above this ratio counts as "near the limit".
  static const double nearLimitThreshold = 0.8;

  /// Spent / limit. 0.0 when the limit is not positive (defensive;
  /// stored limits are always positive).
  static double usageRatio({
    required int spentMinor,
    required int limitMinor,
  }) {
    if (limitMinor <= 0) return 0;
    return spentMinor / limitMinor;
  }

  /// Limit minus spent. Negative when the budget is exceeded.
  static int remainingMinor({
    required int spentMinor,
    required int limitMinor,
  }) => limitMinor - spentMinor;

  /// The status for a usage ratio: on track below 80%, near the
  /// limit from 80% up to (but excluding) 100%, over at 100% or more.
  static BudgetStatus statusFor(double usageRatio) {
    if (usageRatio >= 1) return BudgetStatus.overLimit;
    if (usageRatio >= nearLimitThreshold) return BudgetStatus.nearLimit;
    return BudgetStatus.onTrack;
  }
}

/// How much of a budget has been used.
enum BudgetStatus { onTrack, nearLimit, overLimit }
