/// Minimal read access to savings goals.
///
/// Savings goals themselves (create/edit/deposit/withdraw) are
/// Phase 5. Statistics (Phase 4) only needs the total amount saved
/// so far, which this exposes without building the goals feature.
abstract class SavingsRepository {
  /// Sum of the saved amount of all goals, in minor units. 0 when
  /// there are no goals yet.
  Future<int> getTotalSavedMinor();
}
