import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../../../domain/entities/transaction.dart';
import '../../../../domain/repositories/category_repository.dart';
import '../../../../domain/repositories/period_repository.dart';
import '../../../../domain/repositories/savings_repository.dart';
import '../../../../domain/repositories/transaction_repository.dart';
import '../../../../domain/services/finance_statistics.dart';
import 'statistics_state.dart';

/// Owns statistics state: the selected period, its transactions and
/// summary, the summaries of all periods for the comparison, and the
/// total saved amount. All computations live in the domain layer
/// ([FinanceStatistics]); this cubit only loads data and turns
/// failures into error codes for the UI.
class StatisticsCubit extends Cubit<StatisticsState> {
  StatisticsCubit(
    this._periods,
    this._transactions,
    this._categories,
    this._savings,
  ) : super(StatisticsState.initial());

  final PeriodRepository _periods;
  final TransactionRepository _transactions;
  final CategoryRepository _categories;
  final SavingsRepository _savings;

  Future<void> load() async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final periods = await _periods.getAllPeriods();
      final active = await _periods.getActivePeriod();
      // A kept selection may point at a period deleted from the
      // history screen; fall back to the active (or newest) period
      // instead of showing a ghost period.
      final keptId = state.selectedPeriodId;
      final selectedId =
          keptId != null && periods.any((p) => p.id == keptId)
          ? keptId
          : active?.id ?? periods.firstOrNull?.id;
      final allSummaries = await _periods.getAllSummaries();
      final categories = await _categories.getAllCategories();
      final totalSaved = await _savings.getTotalSavedMinor();
      final summary = selectedId == null
          ? null
          : allSummaries
                .where((s) => s.period.id == selectedId)
                .firstOrNull;
      final List<Transaction> transactions = selectedId == null
          ? <Transaction>[]
          : await _transactions.getTransactionsForPeriod(selectedId);
      emit(
        state.copyWith(
          periods: periods,
          selectedPeriodId: selectedId,
          clearSelectedPeriod: selectedId == null,
          summary: summary,
          allSummaries: allSummaries,
          transactions: transactions,
          categories: categories,
          totalSavedMinor: totalSaved,
          isLoading: false,
        ),
      );
    } on Failure catch (failure) {
      emit(state.copyWith(isLoading: false, errorCode: failure.message));
    } catch (_) {
      emit(state.copyWith(isLoading: false, errorCode: 'error_generic'));
    }
  }

  Future<void> selectPeriod(int periodId) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final summary = await _periods.getSummary(periodId);
      final transactions = await _transactions.getTransactionsForPeriod(
        periodId,
      );
      emit(
        state.copyWith(
          selectedPeriodId: periodId,
          summary: summary,
          transactions: transactions,
          isLoading: false,
        ),
      );
    } on Failure catch (failure) {
      emit(state.copyWith(isLoading: false, errorCode: failure.message));
    } catch (_) {
      emit(state.copyWith(isLoading: false, errorCode: 'error_generic'));
    }
  }

  void setGranularity(TimeGranularity granularity) =>
      emit(state.copyWith(granularity: granularity));

  /// Reloads the data without showing the loading spinner, for use
  /// after a transaction/period/category change or pull-to-refresh.
  Future<void> refresh() async {
    try {
      final periods = await _periods.getAllPeriods();
      final active = await _periods.getActivePeriod();
      final keptId = state.selectedPeriodId;
      final selectedId =
          keptId != null && periods.any((p) => p.id == keptId)
          ? keptId
          : active?.id ?? periods.firstOrNull?.id;
      final allSummaries = await _periods.getAllSummaries();
      final categories = await _categories.getAllCategories();
      final totalSaved = await _savings.getTotalSavedMinor();
      final summary = selectedId == null
          ? null
          : allSummaries
                .where((s) => s.period.id == selectedId)
                .firstOrNull;
      final List<Transaction> transactions = selectedId == null
          ? <Transaction>[]
          : await _transactions.getTransactionsForPeriod(selectedId);
      emit(
        state.copyWith(
          periods: periods,
          selectedPeriodId: selectedId,
          clearSelectedPeriod: selectedId == null,
          summary: summary,
          allSummaries: allSummaries,
          transactions: transactions,
          categories: categories,
          totalSavedMinor: totalSaved,
        ),
      );
    } on Failure catch (failure) {
      emit(state.copyWith(errorCode: failure.message));
    } catch (_) {
      emit(state.copyWith(errorCode: 'error_generic'));
    }
  }

  void clearError() => emit(state.copyWith(clearError: true));
}
