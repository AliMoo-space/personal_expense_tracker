import '../../domain/repositories/savings_repository.dart';
import '../database/app_database.dart';

/// Drift implementation of [SavingsRepository].
///
/// Only the total saved amount is exposed here. Full savings-goal
/// management (create/edit/deposit/withdraw) is Phase 5.
class SavingsRepositoryImpl implements SavingsRepository {
  SavingsRepositoryImpl(this._db);

  final AppDatabase _db;

  @override
  Future<int> getTotalSavedMinor() async {
    final row = await _db
        .customSelect(
          'SELECT COALESCE(SUM(saved_minor), 0) AS total '
          'FROM savings_goals',
        )
        .getSingle();
    return row.read<int>('total');
  }
}
