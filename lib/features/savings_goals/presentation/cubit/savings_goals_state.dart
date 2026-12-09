import 'package:equatable/equatable.dart';

import '../../../../domain/entities/savings_goal.dart';

/// State of the savings-goals feature: all goals, plus the goal
/// currently open in the details page with its movements.
/// [errorCode] is a failure code; the UI maps it to a localized
/// message.
class SavingsGoalsState extends Equatable {
  const SavingsGoalsState({
    required this.goals,
    required this.movements,
    this.selectedGoal,
    this.isLoading = false,
    this.isSaving = false,
    this.errorCode,
  });

  factory SavingsGoalsState.initial() => const SavingsGoalsState(
    goals: <SavingsGoal>[],
    movements: <GoalMovement>[],
    isLoading: true,
  );

  final List<SavingsGoal> goals;

  /// Movements of the selected goal, newest first.
  final List<GoalMovement> movements;

  /// The goal open in the details page, if any.
  final SavingsGoal? selectedGoal;

  final bool isLoading;
  final bool isSaving;
  final String? errorCode;

  /// Sum of the saved amount of all goals.
  int get totalSavedMinor =>
      goals.fold(0, (sum, goal) => sum + goal.savedMinor);

  SavingsGoalsState copyWith({
    List<SavingsGoal>? goals,
    List<GoalMovement>? movements,
    SavingsGoal? selectedGoal,
    bool clearSelectedGoal = false,
    bool? isLoading,
    bool? isSaving,
    String? errorCode,
    bool clearError = false,
  }) => SavingsGoalsState(
    goals: goals ?? this.goals,
    movements: movements ?? this.movements,
    selectedGoal: clearSelectedGoal
        ? null
        : (selectedGoal ?? this.selectedGoal),
    isLoading: isLoading ?? this.isLoading,
    isSaving: isSaving ?? this.isSaving,
    errorCode: clearError ? null : (errorCode ?? this.errorCode),
  );

  @override
  List<Object?> get props => <Object?>[
    goals,
    movements,
    selectedGoal,
    isLoading,
    isSaving,
    errorCode,
  ];
}
