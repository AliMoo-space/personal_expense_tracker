/// Pure savings-goal math. No Flutter, no database, so every
/// function here is unit-tested directly.
abstract final class SavingsMath {
  /// Saved / target, clamped to 1.0. 0.0 when the target is not
  /// positive (defensive; stored targets are always positive).
  static double progressRatio({
    required int savedMinor,
    required int targetMinor,
  }) {
    if (targetMinor <= 0) return 0;
    return (savedMinor / targetMinor).clamp(0.0, 1.0);
  }

  /// Target minus saved. 0 once the goal is reached.
  static int remainingMinor({
    required int savedMinor,
    required int targetMinor,
  }) => (targetMinor - savedMinor).clamp(0, targetMinor);

  /// Whether a withdrawal of [amountMinor] is possible from the
  /// current saved balance.
  static bool canWithdraw({
    required int savedMinor,
    required int amountMinor,
  }) => amountMinor > 0 && amountMinor <= savedMinor;
}
