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

  /// Calendar end date (start of day), null while the period is open.
  /// Inclusive when set.
  final DateTime? endDate;

  /// Balance (minor units) carried into this period. For the first
  /// period it is entered by the user (0 by default); for later periods
  /// it equals the previous period's closing balance plus any
  /// documented opening adjustment.
  final int openingBalanceMinor;

  /// Balance (minor units) when the period was closed, null while open.
  /// Equals opening balance + period net movement.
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
    endDate: endDate ?? this.endDate,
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
    openingBalanceMinor,
    closingBalanceMinor,
    status,
    notes,
    createdAt,
    closedAt,
  ];
}
