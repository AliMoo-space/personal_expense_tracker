import '../entities/backup.dart';

/// Reads and writes the whole database as backup documents and CSV
/// reports. Export reads; import replaces all data atomically — the
/// implementation must never delete current data before the new data
/// is fully written, so a failed import leaves the old data untouched.
abstract class BackupRepository {
  /// A complete snapshot of every table plus the user settings.
  Future<BackupDocument> exportBackup();

  /// Replaces all local data with [document]. The document must
  /// already have passed [BackupCodec] validation; the implementation
  /// writes it inside a single database transaction.
  Future<void> importBackup(BackupDocument document);

  /// All transactions as CSV (newest first), with resolved category,
  /// payment method and period names.
  Future<String> exportTransactionsCsv();

  /// One row per financial period: income, expenses, net and
  /// transaction count.
  Future<String> exportPeriodsCsv();
}
