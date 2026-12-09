import '../entities/transaction.dart';

/// Result of adding or updating a transaction: the stored transaction
/// and whether its date fell inside a period that is already closed.
/// A closed period is never reopened; the transaction is kept in its
/// original period with its original date, and the UI shows the
/// warning.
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
/// creation time; a later reset never changes it. Editing a
/// transaction's date re-resolves its period the same way.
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
    int? paymentMethodId,
    String? notes,
  });

  /// Updates a transaction. The period is re-resolved from the new
  /// [date]; the transaction moves to the new period's snapshot when
  /// the date leaves the old one. Fails with [NotFoundFailure] when
  /// the transaction does not exist.
  Future<AddTransactionResult> updateTransaction({
    required int id,
    required TransactionType type,
    required int amountMinor,
    required int categoryId,
    required String title,
    required DateTime date,
    String? description,
    String? time,
    int? paymentMethodId,
    String? notes,
  });

  /// Deletes a transaction. Fails with [NotFoundFailure] when it does
  /// not exist.
  Future<void> deleteTransaction(int id);

  Future<Transaction?> getTransactionById(int id);

  /// All transactions, newest first.
  Future<List<Transaction>> getAllTransactions();

  /// All transactions of one period, newest first.
  Future<List<Transaction>> getTransactionsForPeriod(int periodId);
}
