import '../entities/transaction.dart';

/// Result of adding a transaction: the stored transaction and whether
/// its date fell inside a period that is already closed. A closed
/// period is never reopened; the transaction is kept in its original
/// period with its original date, and the UI shows the warning.
class AddTransactionResult {
  const AddTransactionResult({
    required this.transaction,
    required this.wasClosedPeriod,
  });

  final Transaction transaction;
  final bool wasClosedPeriod;
}

/// Abstract store for transactions. Period assignment is derived from
/// the transaction date and snapshotted as [Transaction.periodId] at
/// creation time; a later reset never changes it.
abstract class TransactionRepository {
  /// Adds a transaction. The period is resolved from [date]; fails with
  /// [ValidationFailure] when no period covers the date, or when the
  /// amount is not positive.
  Future<AddTransactionResult> addTransaction({
    required TransactionType type,
    required int amountMinor,
    required int categoryId,
    required String title,
    required DateTime date,
    String? description,
    String? time,
    String? notes,
  });

  /// All transactions of one period, newest first.
  Future<List<Transaction>> getTransactionsForPeriod(int periodId);
}
