import 'package:equatable/equatable.dart';

import '../../../../domain/entities/transaction.dart';
import '../../../../domain/entities/transaction_filter.dart';
import '../../../../domain/services/transaction_stats.dart';

/// State of the transactions feature: every transaction (all periods)
/// and the current list filter.
///
/// [transactions] holds all transactions so the dashboard and the
/// list share one source of truth; filtering is pure and runs in
/// memory ([TransactionStats.applyFilter]). Categories, payment
/// methods and periods are owned by their own cubits and read by the
/// pages that need them. [errorCode] is a failure code; the UI maps
/// it to a localized message.
class TransactionsState extends Equatable {
  const TransactionsState({
    required this.transactions,
    required this.filter,
    this.isLoading = false,
    this.isSaving = false,
    this.errorCode,
  });

  factory TransactionsState.initial() => const TransactionsState(
    transactions: <Transaction>[],
    filter: TransactionFilter(),
    isLoading: true,
  );

  final List<Transaction> transactions;
  final TransactionFilter filter;
  final bool isLoading;
  final bool isSaving;
  final String? errorCode;

  /// The list after the current filter, newest first by default.
  List<Transaction> get filteredTransactions =>
      TransactionStats.applyFilter(transactions, filter);

  TransactionsState copyWith({
    List<Transaction>? transactions,
    TransactionFilter? filter,
    bool? isLoading,
    bool? isSaving,
    String? errorCode,
    bool clearError = false,
  }) => TransactionsState(
    transactions: transactions ?? this.transactions,
    filter: filter ?? this.filter,
    isLoading: isLoading ?? this.isLoading,
    isSaving: isSaving ?? this.isSaving,
    errorCode: clearError ? null : (errorCode ?? this.errorCode),
  );

  @override
  List<Object?> get props => <Object?>[
    transactions,
    filter,
    isLoading,
    isSaving,
    errorCode,
  ];
}
