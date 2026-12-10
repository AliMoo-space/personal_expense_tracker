import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/app_dates.dart';
import '../../../../data/services/backup_file_service.dart';
import '../../../../domain/repositories/backup_repository.dart';
import '../../../../domain/services/backup_codec.dart';
import 'data_management_state.dart';

/// Owns backup / restore / CSV export. File access goes through
/// [BackupFileService] and data access through [BackupRepository];
/// this cubit only sequences them and reports progress.
///
/// Import is two steps on purpose: [pickImportFile] decodes and
/// validates the file first and stores it as [pendingImport]; only
/// [confirmImport] — after the user sees the warning and the file
/// summary — replaces the data. Nothing is deleted before that
/// confirmation, and the repository writes the restore inside one
/// database transaction, so a failure leaves the old data untouched.
class DataManagementCubit extends Cubit<DataManagementState> {
  DataManagementCubit(this._repository, this._fileService)
    : super(const DataManagementState());

  final BackupRepository _repository;
  final BackupFileService _fileService;

  String get backupFileName =>
      'expense-tracker-backup-${AppDates.format(DateFormat('yyyyMMdd-HHmmss'), DateTime.now())}.json';

  Future<void> exportBackup() async {
    emit(state.copyWith(isBusy: true, clearMessage: true, clearError: true));
    try {
      final document = await _repository.exportBackup();
      final saved = await _fileService.saveTextFile(
        fileName: backupFileName,
        content: BackupCodec.encode(document),
        mimeType: 'application/json',
      );
      emit(
        state.copyWith(
          isBusy: false,
          message: saved ? 'dataManagementBackupSaved' : null,
        ),
      );
    } on Failure catch (e) {
      emit(state.copyWith(isBusy: false, error: e.message));
    }
  }

  Future<void> shareBackup() async {
    emit(state.copyWith(isBusy: true, clearMessage: true, clearError: true));
    try {
      final document = await _repository.exportBackup();
      await _fileService.shareTextFile(
        fileName: backupFileName,
        content: BackupCodec.encode(document),
      );
      emit(
        state.copyWith(isBusy: false, message: 'dataManagementBackupShared'),
      );
    } on Failure catch (e) {
      emit(state.copyWith(isBusy: false, error: e.message));
    }
  }

  Future<void> exportTransactionsCsv() async {
    await _exportCsv(
      fileName:
          'expense-tracker-transactions-${AppDates.format(DateFormat('yyyyMMdd-HHmmss'), DateTime.now())}.csv',
      content: () => _repository.exportTransactionsCsv(),
    );
  }

  Future<void> exportPeriodsCsv() async {
    await _exportCsv(
      fileName:
          'expense-tracker-periods-${AppDates.format(DateFormat('yyyyMMdd-HHmmss'), DateTime.now())}.csv',
      content: () => _repository.exportPeriodsCsv(),
    );
  }

  Future<void> _exportCsv({
    required String fileName,
    required Future<String> Function() content,
  }) async {
    emit(state.copyWith(isBusy: true, clearMessage: true, clearError: true));
    try {
      final csv = await content();
      final saved = await _fileService.saveTextFile(
        fileName: fileName,
        content: csv,
        mimeType: 'text/csv',
      );
      emit(
        state.copyWith(
          isBusy: false,
          message: saved ? 'dataManagementExported' : null,
        ),
      );
    } on Failure catch (e) {
      emit(state.copyWith(isBusy: false, error: e.message));
    }
  }

  /// Picks a backup file and validates it. On success the decoded
  /// document waits in [DataManagementState.pendingImport] for the
  /// user's confirmation; nothing is changed yet.
  Future<void> pickImportFile() async {
    emit(state.copyWith(isBusy: true, clearMessage: true, clearError: true));
    try {
      final content = await _fileService.pickBackupFile();
      if (content == null) {
        emit(state.copyWith(isBusy: false));
        return;
      }
      final document = BackupCodec.decode(content);
      emit(state.copyWith(isBusy: false, pendingImport: document));
    } on Failure catch (e) {
      emit(state.copyWith(isBusy: false, error: e.message));
    }
  }

  /// Replaces all local data with the pending backup. Called only
  /// after the user confirmed the warning dialog.
  Future<void> confirmImport() async {
    final document = state.pendingImport;
    if (document == null) return;
    emit(state.copyWith(isBusy: true, clearMessage: true, clearError: true));
    try {
      await _repository.importBackup(document);
      emit(
        state.copyWith(
          isBusy: false,
          message: 'dataManagementImportDone',
          restoredAt: DateTime.now(),
          clearPendingImport: true,
        ),
      );
    } on Failure catch (e) {
      emit(state.copyWith(isBusy: false, error: e.message));
    }
  }

  void cancelImport() {
    emit(state.copyWith(clearPendingImport: true));
  }

  /// Deletes all user data after the user confirmed the warning
  /// dialog. Settings are untouched (they live outside the wiped
  /// tables); [DataManagementState.clearedAt] tells the shell to
  /// reload every cubit and return to the home tab.
  Future<void> clearAllData() async {
    emit(state.copyWith(isBusy: true, clearMessage: true, clearError: true));
    try {
      await _repository.clearAllData();
      emit(
        state.copyWith(
          isBusy: false,
          message: 'dataManagementCleared',
          clearedAt: DateTime.now(),
        ),
      );
    } on Failure catch (e) {
      emit(state.copyWith(isBusy: false, error: e.message));
    }
  }

  void clearMessage() {
    emit(state.copyWith(clearMessage: true, clearError: true));
  }
}
