import 'package:equatable/equatable.dart';

/// A budget for one financial period.
///
/// [categoryId] is null for an overall budget covering the whole
/// period, and set for a budget of a single (expense) category.
/// Budgets are tied to a [FinancialPeriod], never to the calendar
/// month: a new period starts with no budgets of its own, and
/// budgets of closed periods are never changed by a later reset.
class Budget extends Equatable {
  const Budget({
    required this.id,
    required this.periodId,
    required this.categoryId,
    required this.limitMinor,
    required this.createdAt,
  });

  final int id;
  final int periodId;

  /// Null means an overall budget for the whole period.
  final int? categoryId;

  /// Spending limit in minor units; always strictly positive.
  final int limitMinor;
  final DateTime createdAt;

  bool get isOverall => categoryId == null;

  Budget copyWith({
    int? id,
    int? periodId,
    int? categoryId,
    bool clearCategory = false,
    int? limitMinor,
    DateTime? createdAt,
  }) => Budget(
    id: id ?? this.id,
    periodId: periodId ?? this.periodId,
    categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
    limitMinor: limitMinor ?? this.limitMinor,
    createdAt: createdAt ?? this.createdAt,
  );

  @override
  List<Object?> get props => <Object?>[
    id,
    periodId,
    categoryId,
    limitMinor,
    createdAt,
  ];
}
