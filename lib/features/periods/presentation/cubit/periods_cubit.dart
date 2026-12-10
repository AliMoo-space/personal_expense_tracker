import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/app_dates.dart';
import '../../../../domain/services/period_rules.dart';
import '../../../../domain/usecases/periods/delete_financial_period.dart';
import '../../../../domain/usecases/periods/get_periods_overview.dart';
import '../../../../domain/usecases/periods/rename_financial_period.dart';
import '../../../../domain/usecases/periods/reset_financial_period.dart';
import '../../../../domain/usecases/periods/start_first_period.dart';
import 'periods_state.dart';

/// What a reset will do, shown on the confirmation screen before the
/// user commits: the period being closed and its closing balance, the
/// new period's opening balance, and the fact that the real balance
/// does not change. Pure computation from the loaded state.
class ResetPreview extends Equatable {
  const ResetPreview({
    required this.previousClosingBalanceMinor,
    required this.newOpeningBalanceMinor,
    required this.newPeriodNetMinor,
    required this.totalBalanceMinor,
    required this.previousEndDate,
  });

  /// Closing balance of the period being closed.
  final int previousClosingBalanceMinor;

  /// Opening balance of the new period (closing + adjustment).
  final int newOpeningBalanceMinor;

  /// Always 0: a new period starts with no movement yet.
  final int newPeriodNetMinor;

  /// The real, accumulated balance — unchanged by the reset.
  final int totalBalanceMinor;

  /// The end date the old period will get.
  final DateTime previousEndDate;

  @override
  List<Object?> get props => <Object?>[
    previousClosingBalanceMinor,
    newOpeningBalanceMinor,
    newPeriodNetMinor,
    totalBalanceMinor,
    previousEndDate,
  ];
}

/// Owns financial-period state. All rules live in the domain layer;
/// this cubit only orchestrates loading, creating and resetting, and
/// turns failures into error codes for the UI.
class PeriodsCubit extends Cubit<PeriodsState> {
  PeriodsCubit(
    this._getPeriodsOverview,
    this._startFirstPeriod,
    this._resetFinancialPeriod,
    this._deleteFinancialPeriod,
    this._renameFinancialPeriod,
  ) : super(PeriodsState.initial());

  final GetPeriodsOverview _getPeriodsOverview;
  final StartFirstPeriod _startFirstPeriod;
  final ResetFinancialPeriod _resetFinancialPeriod;
  final DeleteFinancialPeriod _deleteFinancialPeriod;
  final RenameFinancialPeriod _renameFinancialPeriod;

  Future<void> load() async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final overview = await _getPeriodsOverview();
      emit(state.copyWith(overview: overview, isLoading: false));
    } on Failure catch (failure) {
      emit(
        state.copyWith(
          isLoading: false,
          errorCode: failure.message,
        ),
      );
    }
  }

  /// Creates the very first period, then reloads.
  Future<bool> startFirstPeriod({
    String? name,
    required DateTime startDate,
    required int openingBalanceMinor,
    String? notes,
  }) async {
    emit(state.copyWith(isSaving: true, clearError: true));
    try {
      await _startFirstPeriod(
        name: name,
        startDate: startDate,
        openingBalanceMinor: openingBalanceMinor,
        notes: notes,
      );
      final overview = await _getPeriodsOverview();
      emit(state.copyWith(overview: overview, isSaving: false));
      return true;
    } on Failure catch (failure) {
      emit(state.copyWith(isSaving: false, errorCode: failure.message));
      return false;
    }
  }

  /// The manual reset: closes the active period and opens the new one.
  Future<bool> resetPeriod({
    String? name,
    required DateTime newStartDate,
    DateTime? newEndDate,
    int openingAdjustmentMinor = 0,
    String? notes,
  }) async {
    emit(state.copyWith(isSaving: true, clearError: true));
    try {
      await _resetFinancialPeriod(
        name: name,
        newStartDate: newStartDate,
        newEndDate: newEndDate,
        openingAdjustmentMinor: openingAdjustmentMinor,
        notes: notes,
      );
      final overview = await _getPeriodsOverview();
      emit(
        state.copyWith(overview: overview, isSaving: false, justReset: true),
      );
      return true;
    } on Failure catch (failure) {
      emit(state.copyWith(isSaving: false, errorCode: failure.message));
      return false;
    }
  }

  /// Preview of what a reset with these inputs would do, or null when
  /// there is no active period to reset. Throws [ValidationFailure]
  /// when the dates violate the period rules.
  ResetPreview? buildResetPreview({
    required DateTime newStartDate,
    int openingAdjustmentMinor = 0,
  }) {
    final active = state.overview.activePeriod;
    final summary = state.overview.activeSummary;
    if (active == null || summary == null) return null;
    PeriodRules.validateResetStartDate(
      newStartDate: newStartDate,
      activePeriod: active,
    );
    final closing = summary.closingBalanceMinor;
    return ResetPreview(
      previousClosingBalanceMinor: closing,
      newOpeningBalanceMinor: PeriodRules.openingBalanceAfterReset(
        previousClosingBalanceMinor: closing,
        openingAdjustmentMinor: openingAdjustmentMinor,
      ),
      newPeriodNetMinor: 0,
      totalBalanceMinor: state.overview.totalBalanceMinor,
      previousEndDate: PeriodRules.closingEndDateFor(
        activePeriod: active,
        newStartDate: newStartDate,
      ),
    );
  }

  /// Deletes a period and reloads the overview. Only an empty period
  /// can be deleted: the repository refuses when the period has any
  /// transaction. Deleting the active period leaves the app with no
  /// active period, so the home screen returns to its first-run
  /// welcome. Returns false with [PeriodsState.errorCode] set when
  /// the delete is refused.
  Future<bool> deletePeriod(int periodId) async {
    emit(state.copyWith(isSaving: true, clearError: true));
    try {
      await _deleteFinancialPeriod(periodId);
      final overview = await _getPeriodsOverview();
      emit(state.copyWith(overview: overview, isSaving: false));
      return true;
    } on Failure catch (failure) {
      emit(state.copyWith(isSaving: false, errorCode: failure.message));
      return false;
    }
  }

  /// Renames a period (name only — dates are never edited) and
  /// reloads the overview. Returns false with
  /// [PeriodsState.errorCode] set when the name is invalid.
  Future<bool> renamePeriod({
    required int periodId,
    required String name,
  }) async {
    emit(state.copyWith(isSaving: true, clearError: true));
    try {
      await _renameFinancialPeriod(periodId: periodId, name: name);
      final overview = await _getPeriodsOverview();
      emit(state.copyWith(overview: overview, isSaving: false));
      return true;
    } on Failure catch (failure) {
      emit(state.copyWith(isSaving: false, errorCode: failure.message));
      return false;
    }
  }

  /// Reloads the overview without showing the loading spinner, for
  /// use after a transaction changed (totals move but the screen
  /// should not flash).
  Future<void> refresh() async {
    try {
      final overview = await _getPeriodsOverview();
      emit(state.copyWith(overview: overview));
    } on Failure catch (failure) {
      emit(state.copyWith(errorCode: failure.message));
    }
  }

  void clearError() => emit(state.copyWith(clearError: true));

  void clearJustReset() => emit(state.copyWith(justReset: false));

  /// The earliest date a new period may start: the day after the
  /// active period's end (or after its start when it has no end date).
  /// Null when there is no active period.
  DateTime? get earliestNewStartDate {
    final active = state.overview.activePeriod;
    if (active == null) return null;
    final base = active.endDate ?? active.startDate;
    return AppDates.startOfDay(base).add(const Duration(days: 1));
  }
}
