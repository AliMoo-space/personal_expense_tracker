import '../entities/recurring_transaction.dart';

/// Result of a generation run: how many due occurrences were turned
/// into real transactions, and how many were skipped because no
/// financial period covered their due date (recorded as occurrences
/// with no transaction, so they are never retried).
class GenerationResult {
  const GenerationResult({required this.generated, required this.skipped});

  final int generated;
  final int skipped;
}

/// Abstract store for recurring transactions.
///
/// Generation is idempotent: an occurrence is recorded in the
/// occurrences table (unique on recurring_id + due_date) the first
/// time its due date is processed, so running generation again —
/// on app restart, on opening the page, or after a reset — never
/// creates a duplicate transaction. A new financial period never
/// regenerates old occurrences: generation only walks due dates
/// after [RecurringTransaction.lastGeneratedDate].
abstract class RecurringRepository {
  /// All recurring rules, newest first.
  Future<List<RecurringTransaction>> getAllRecurring();

  Future<RecurringTransaction?> getRecurringById(int id);

  /// Creates a rule. Fails with [ValidationFailure] when the title
  /// is empty, the amount is not positive, or the end date is
  /// before the start date.
  Future<RecurringTransaction> createRecurring({
    required String title,
    required String type,
    required int amountMinor,
    required int categoryId,
    int? paymentMethodId,
    required RecurrenceFrequency frequency,
    required DateTime startDate,
    DateTime? endDate,
  });

  /// Updates a rule. Editing a rule never resets its generation
  /// cursor: occurrences already processed stay processed, and
  /// future dues continue from the last processed due date with
  /// the new settings, so an edit can never re-create an old
  /// occurrence.
  Future<RecurringTransaction> updateRecurring({
    required int id,
    required String title,
    required String type,
    required int amountMinor,
    required int categoryId,
    int? paymentMethodId,
    required RecurrenceFrequency frequency,
    required DateTime startDate,
    DateTime? endDate,
  });

  /// Deletes a rule together with its occurrences. Transactions
  /// already generated stay untouched. Fails with
  /// [NotFoundFailure] when it does not exist.
  Future<void> deleteRecurring(int id);

  /// Activates or pauses a rule. A paused rule generates nothing
  /// while inactive; resuming continues from where it stopped.
  Future<RecurringTransaction> setActive(int id, bool isActive);

  /// Generates the real transactions for every due occurrence of
  /// every active rule up to [upTo] (today by default). Never
  /// creates a transaction before its due date, and never creates
  /// the same occurrence twice.
  Future<GenerationResult> generateDueOccurrences({DateTime? upTo});
}
