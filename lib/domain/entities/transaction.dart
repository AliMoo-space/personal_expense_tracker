import 'package:equatable/equatable.dart';

/// Income, expense, or explicit savings transfer linked to a period.
enum TransactionType { income, expense, savings }

/// A single income/expense transaction.
///
/// [periodId] is a snapshot of the period the transaction belonged to
/// when it was created, derived from [date]. It never changes when a
/// period is reset, and the original [date] is never rewritten.
class Transaction extends Equatable {
  const Transaction({
    required this.id,
    required this.type,
    required this.amountMinor,
    required this.categoryId,
    required this.periodId,
    required this.title,
    required this.description,
    required this.date,
    required this.time,
    required this.paymentMethodId,
    required this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final TransactionType type;

  /// Amount in minor units; always strictly positive.
  final int amountMinor;
  final int categoryId;
  final int periodId;
  final String title;
  final String? description;
  final DateTime date;

  /// Optional time of day as 'HH:mm'.
  final String? time;

  /// Payment method used, or null when none was recorded.
  final int? paymentMethodId;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  @override
  List<Object?> get props => <Object?>[
    id,
    type,
    amountMinor,
    categoryId,
    periodId,
    title,
    description,
    date,
    time,
    paymentMethodId,
    notes,
    createdAt,
    updatedAt,
  ];
}
