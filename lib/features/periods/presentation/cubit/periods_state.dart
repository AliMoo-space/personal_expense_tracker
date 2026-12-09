import 'package:equatable/equatable.dart';

import '../../../../domain/entities/period_summary.dart';
import '../../../../domain/entities/periods_overview.dart';

/// State of the financial-period feature: the active period, its
/// summary, the real accumulated balance and every period's summary.
/// [errorCode] is a failure code (e.g. `period_overlaps_existing`);
/// the UI maps it to a localized message.
class PeriodsState extends Equatable {
  const PeriodsState({
    required this.overview,
    this.isLoading = false,
    this.isSaving = false,
    this.errorCode,
    this.justReset = false,
  });

  factory PeriodsState.initial() => PeriodsState(
    overview: const PeriodsOverview(
      activePeriod: null,
      activeSummary: null,
      totalBalanceMinor: 0,
      allSummaries: <PeriodSummary>[],
    ),
    isLoading: true,
  );

  final PeriodsOverview overview;
  final bool isLoading;
  final bool isSaving;
  final String? errorCode;

  /// True right after a successful reset, so the UI can confirm it
  /// once and then clear the flag.
  final bool justReset;

  PeriodsState copyWith({
    PeriodsOverview? overview,
    bool? isLoading,
    bool? isSaving,
    String? errorCode,
    bool clearError = false,
    bool? justReset,
  }) => PeriodsState(
    overview: overview ?? this.overview,
    isLoading: isLoading ?? this.isLoading,
    isSaving: isSaving ?? this.isSaving,
    errorCode: clearError ? null : (errorCode ?? this.errorCode),
    justReset: justReset ?? this.justReset,
  );

  @override
  List<Object?> get props => <Object?>[
    overview,
    isLoading,
    isSaving,
    errorCode,
    justReset,
  ];
}
