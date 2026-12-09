import 'package:equatable/equatable.dart';

import 'transaction.dart';

/// How a transaction list is sorted.
enum TransactionSort {
  dateDesc,
  dateAsc,
  amountDesc,
  amountAsc,
}

/// The filters a transaction list can apply. Every field is optional;
/// null means "no filter on this field". Pure value object — the
/// filtering itself lives in [TransactionStats].
class TransactionFilter extends Equatable {
  const TransactionFilter({
    this.periodId,
    this.type,
    this.categoryId,
    this.paymentMethodId,
    this.from,
    this.to,
    this.query = '',
    this.sort = TransactionSort.dateDesc,
  });

  /// Null means all periods.
  final int? periodId;
  final TransactionType? type;
  final int? categoryId;
  final int? paymentMethodId;

  /// Inclusive calendar-day bounds, or null for open-ended.
  final DateTime? from;
  final DateTime? to;

  /// Free text matched against title and description.
  final String query;
  final TransactionSort sort;

  bool get isEmpty =>
      type == null &&
      categoryId == null &&
      paymentMethodId == null &&
      from == null &&
      to == null &&
      query.trim().isEmpty;

  TransactionFilter copyWith({
    int? periodId,
    bool clearPeriod = false,
    TransactionType? type,
    bool clearType = false,
    int? categoryId,
    bool clearCategory = false,
    int? paymentMethodId,
    bool clearPaymentMethod = false,
    DateTime? from,
    bool clearFrom = false,
    DateTime? to,
    bool clearTo = false,
    String? query,
    TransactionSort? sort,
  }) => TransactionFilter(
    periodId: clearPeriod ? null : (periodId ?? this.periodId),
    type: clearType ? null : (type ?? this.type),
    categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
    paymentMethodId: clearPaymentMethod
        ? null
        : (paymentMethodId ?? this.paymentMethodId),
    from: clearFrom ? null : (from ?? this.from),
    to: clearTo ? null : (to ?? this.to),
    query: query ?? this.query,
    sort: sort ?? this.sort,
  );

  @override
  List<Object?> get props => <Object?>[
    periodId,
    type,
    categoryId,
    paymentMethodId,
    from,
    to,
    query,
    sort,
  ];
}
