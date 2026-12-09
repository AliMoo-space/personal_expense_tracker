import 'package:equatable/equatable.dart';

import '../../../../domain/entities/backup.dart';

/// State for backup / restore / export.
///
/// [message] and [error] hold localization keys / failure codes, not
/// raw text — the page maps them to localized strings. [pendingImport]
/// holds a decoded, validated backup file waiting for the user to
/// confirm the replacement. [restoredAt] changes on every successful
/// restore so the shell can reload every other cubit; [clearedAt]
/// does the same after a successful wipe, and additionally sends the
/// user back to the home tab.
class DataManagementState extends Equatable {
  const DataManagementState({
    this.isBusy = false,
    this.message,
    this.error,
    this.pendingImport,
    this.restoredAt,
    this.clearedAt,
  });

  final bool isBusy;
  final String? message;
  final String? error;
  final BackupDocument? pendingImport;
  final DateTime? restoredAt;
  final DateTime? clearedAt;

  DataManagementState copyWith({
    bool? isBusy,
    String? message,
    String? error,
    BackupDocument? pendingImport,
    DateTime? restoredAt,
    DateTime? clearedAt,
    bool clearPendingImport = false,
    bool clearMessage = false,
    bool clearError = false,
  }) => DataManagementState(
    isBusy: isBusy ?? this.isBusy,
    message: clearMessage ? null : (message ?? this.message),
    error: clearError ? null : (error ?? this.error),
    pendingImport: clearPendingImport
        ? null
        : (pendingImport ?? this.pendingImport),
    restoredAt: restoredAt ?? this.restoredAt,
    clearedAt: clearedAt ?? this.clearedAt,
  );

  @override
  List<Object?> get props => <Object?>[
    isBusy,
    message,
    error,
    pendingImport,
    restoredAt,
    clearedAt,
  ];
}
