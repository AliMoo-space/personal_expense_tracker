import 'package:equatable/equatable.dart';

import 'transaction.dart';

/// How often a recurring transaction repeats.
enum RecurrenceFrequency { daily, weekly, monthly, yearly }

/// A recurring transaction (rent, subscription, salary, ...).
///
/// [lastGeneratedDate] is the due date of the last occurrence that
/// was processed (created or skipped because no period covered it).
/// Together with the unique (recurring_id, due_date) index on the
/// occurrences table it guarantees that the same due date is never
/// generated twice — not even when the app restarts.
///
/// Generated transactions are ordinary [Transaction]s: their period
/// is resolved from the due date with the same rules as a manual
/// transaction, and creating a new financial period never
/// regenerates old occurrences.
class RecurringTransaction extends Equatable {
  const RecurringTransaction({
    required this.id,
    required this.type,
    required this.title,
    required this.amountMinor,
    required this.categoryId,
    required this.paymentMethodId,
    required this.frequency,
    required this.startDate,
    required this.endDate,
    required this.isActive,
    required this.lastGeneratedDate,
    required this.createdAt,
  });

  final int id;
  final TransactionType type;
  final String title;

  /// Amount in minor units; always strictly positive.
  final int amountMinor;
  final int categoryId;

  /// Payment method used for generated transactions, or null.
  final int? paymentMethodId;
  final RecurrenceFrequency frequency;
  final DateTime startDate;

  /// Optional end date (inclusive): no occurrence is due after it.
  final DateTime? endDate;
  final bool isActive;
  final DateTime? lastGeneratedDate;
  final DateTime createdAt;

  RecurringTransaction copyWith({
    int? id,
    TransactionType? type,
    String? title,
    int? amountMinor,
    int? categoryId,
    int? paymentMethodId,
    bool clearPaymentMethod = false,
    RecurrenceFrequency? frequency,
    DateTime? startDate,
    DateTime? endDate,
    bool clearEndDate = false,
    bool? isActive,
    DateTime? lastGeneratedDate,
    bool clearLastGeneratedDate = false,
    DateTime? createdAt,
  }) => RecurringTransaction(
    id: id ?? this.id,
    type: type ?? this.type,
    title: title ?? this.title,
    amountMinor: amountMinor ?? this.amountMinor,
    categoryId: categoryId ?? this.categoryId,
    paymentMethodId: clearPaymentMethod
        ? null
        : (paymentMethodId ?? this.paymentMethodId),
    frequency: frequency ?? this.frequency,
    startDate: startDate ?? this.startDate,
    endDate: clearEndDate ? null : (endDate ?? this.endDate),
    isActive: isActive ?? this.isActive,
    lastGeneratedDate: clearLastGeneratedDate
        ? null
        : (lastGeneratedDate ?? this.lastGeneratedDate),
    createdAt: createdAt ?? this.createdAt,
  );

  @override
  List<Object?> get props => <Object?>[
    id,
    type,
    title,
    amountMinor,
    categoryId,
    paymentMethodId,
    frequency,
    startDate,
    endDate,
    isActive,
    lastGeneratedDate,
    createdAt,
  ];
}
