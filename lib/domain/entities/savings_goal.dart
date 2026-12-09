import 'package:equatable/equatable.dart';

/// Deposit into a goal or withdrawal from it.
enum GoalMovementType { deposit, withdraw }

/// A savings goal.
///
/// Money moved into a goal is **set aside** from the real balance:
/// it is never counted as an expense, and deposits/withdrawals never
/// change the total balance or any period's totals. Every movement
/// is recorded in [GoalMovement] so the saved amount is always the
/// sum of its documented movements.
class SavingsGoal extends Equatable {
  const SavingsGoal({
    required this.id,
    required this.name,
    required this.targetMinor,
    required this.savedMinor,
    required this.targetDate,
    required this.icon,
    required this.createdAt,
  });

  final int id;
  final String name;

  /// Target amount in minor units; always strictly positive.
  final int targetMinor;

  /// Amount saved so far in minor units; never negative.
  final int savedMinor;

  /// Optional target date.
  final DateTime? targetDate;

  /// Optional icon name (see [CategoryIcons]).
  final String? icon;
  final DateTime createdAt;

  /// Saved / target, clamped to 1.0. 0.0 when the target is not
  /// positive (defensive; stored targets are always positive).
  double get progressRatio {
    if (targetMinor <= 0) return 0;
    return (savedMinor / targetMinor).clamp(0.0, 1.0);
  }

  /// Target minus saved. 0 once the goal is reached.
  int get remainingMinor =>
      (targetMinor - savedMinor).clamp(0, targetMinor);

  bool get isCompleted => savedMinor >= targetMinor;

  SavingsGoal copyWith({
    int? id,
    String? name,
    int? targetMinor,
    int? savedMinor,
    DateTime? targetDate,
    bool clearTargetDate = false,
    String? icon,
    bool clearIcon = false,
    DateTime? createdAt,
  }) => SavingsGoal(
    id: id ?? this.id,
    name: name ?? this.name,
    targetMinor: targetMinor ?? this.targetMinor,
    savedMinor: savedMinor ?? this.savedMinor,
    targetDate: clearTargetDate ? null : (targetDate ?? this.targetDate),
    icon: clearIcon ? null : (icon ?? this.icon),
    createdAt: createdAt ?? this.createdAt,
  );

  @override
  List<Object?> get props => <Object?>[
    id,
    name,
    targetMinor,
    savedMinor,
    targetDate,
    icon,
    createdAt,
  ];
}

/// One documented movement of money into or out of a savings goal.
class GoalMovement extends Equatable {
  const GoalMovement({
    required this.id,
    required this.goalId,
    required this.type,
    required this.amountMinor,
    required this.note,
    required this.createdAt,
  });

  final int id;
  final int goalId;
  final GoalMovementType type;

  /// Amount in minor units; always strictly positive.
  final int amountMinor;
  final String? note;
  final DateTime createdAt;

  @override
  List<Object?> get props => <Object?>[
    id,
    goalId,
    type,
    amountMinor,
    note,
    createdAt,
  ];
}
