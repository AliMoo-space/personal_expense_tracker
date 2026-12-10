import 'package:equatable/equatable.dart';

/// Whether a financial period is still open for new transactions or
/// closed by a manual reset. Only one period may be active at a time
/// (enforced by the database partial unique index).
enum PeriodStatus { active, closed }

/// A financial period: a user-defined date range that groups
/// transactions. Periods are never tied to the calendar month: the user
/// picks any start date, and the end date is optional.
///
/// The real, accumulated balance is never stored on the period as a
/// "reset" value — [openingBalanceMinor] is the balance carried over
/// from the previous period's close, and the period's own net movement
/// is computed from its transactions (see [PeriodSummary]).
class FinancialPeriod extends Equatable {
  const FinancialPeriod({
    required this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
    this.budgetMinor = 0,
    required this.openingBalanceMinor,
    required this.closingBalanceMinor,
    required this.status,
    required this.notes,
    required this.createdAt,
    required this.closedAt,
  });

  final int id;
  final String name;

  /// Calendar start date (start of day). Inclusive.
  final DateTime startDate;

  /// Scheduled end date while active (nullable for legacy open-ended
  /// periods), or confirmed closing end date when closed. Inclusive.
  final DateTime? endDate;

  /// Optional historical/reference monthly budget stored on the period
  /// (minor units). Never automatically added to Available Balance.
  final int budgetMinor;

  /// User-defined opening balance starting this period (minor units).
  /// Defaults to 0 for first-time users, initialized from the saved default
  /// opening balance for subsequent periods, and preserved unchanged in
  /// archived history.
  final int openingBalanceMinor;

  /// Remaining available balance (minor units) when the period was closed,
  /// null while open.
  final int? closingBalanceMinor;

  final PeriodStatus status;
  final String? notes;
  final DateTime createdAt;
  final DateTime? closedAt;

  bool get isActive => status == PeriodStatus.active;

  FinancialPeriod copyWith({
    int? id,
    String? name,
    DateTime? startDate,
    DateTime? endDate,
    bool clearEndDate = false,
    int? budgetMinor,
    int? openingBalanceMinor,
    int? closingBalanceMinor,
    PeriodStatus? status,
    String? notes,
    DateTime? createdAt,
    DateTime? closedAt,
  }) => FinancialPeriod(
    id: id ?? this.id,
    name: name ?? this.name,
    startDate: startDate ?? this.startDate,
    endDate: clearEndDate ? null : (endDate ?? this.endDate),
    budgetMinor: budgetMinor ?? this.budgetMinor,
    openingBalanceMinor: openingBalanceMinor ?? this.openingBalanceMinor,
    closingBalanceMinor: closingBalanceMinor ?? this.closingBalanceMinor,
    status: status ?? this.status,
    notes: notes ?? this.notes,
    createdAt: createdAt ?? this.createdAt,
    closedAt: closedAt ?? this.closedAt,
  );

  @override
  List<Object?> get props => <Object?>[
    id,
    name,
    startDate,
    endDate,
    budgetMinor,
    openingBalanceMinor,
    closingBalanceMinor,
    status,
    notes,
    createdAt,
    closedAt,
  ];
}
