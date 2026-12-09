import 'package:equatable/equatable.dart';

import '../../../../domain/entities/recurring_transaction.dart';

/// State of the recurring-transactions feature: all rules.
/// [errorCode] is a failure code; the UI maps it to a localized
/// message.
class RecurringState extends Equatable {
  const RecurringState({
    required this.rules,
    this.isLoading = false,
    this.isSaving = false,
    this.errorCode,
  });

  factory RecurringState.initial() => const RecurringState(
    rules: <RecurringTransaction>[],
    isLoading: true,
  );

  final List<RecurringTransaction> rules;
  final bool isLoading;
  final bool isSaving;
  final String? errorCode;

  RecurringState copyWith({
    List<RecurringTransaction>? rules,
    bool? isLoading,
    bool? isSaving,
    String? errorCode,
    bool clearError = false,
  }) => RecurringState(
    rules: rules ?? this.rules,
    isLoading: isLoading ?? this.isLoading,
    isSaving: isSaving ?? this.isSaving,
    errorCode: clearError ? null : (errorCode ?? this.errorCode),
  );

  @override
  List<Object?> get props => <Object?>[rules, isLoading, isSaving, errorCode];
}
