import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_expense_tracker/l10n/app_localizations.dart';

import '../../../../core/utils/app_dates.dart';
import '../../../common/widgets/app_snack_bar.dart';
import '../../../periods/presentation/widgets/period_error_text.dart';
import '../cubit/data_management_cubit.dart';
import '../cubit/data_management_state.dart';

/// Data management: backup & restore, CSV export, About, Privacy.
///
/// Backup files are plain JSON with a schema version. Import is
/// two-step: the file is picked and validated first, and only after
/// the user confirms the warning dialog does anything get replaced.
/// A failed restore leaves the current data untouched.
class DataManagementPage extends StatelessWidget {
  const DataManagementPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<DataManagementCubit>();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.dataManagementTitle)),
      body: BlocConsumer<DataManagementCubit, DataManagementState>(
        listenWhen: (DataManagementState previous,
                DataManagementState current) =>
            previous.message != current.message ||
            previous.error != current.error ||
            (previous.pendingImport == null && current.pendingImport != null),
        listener: (BuildContext context, DataManagementState state) {
          if (state.message != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(_messageText(l10n, state.message!))),
            );
            cubit.clearMessage();
          } else if (state.error != null) {
            showErrorSnackBar(
              context,
              periodErrorMessage(l10n, state.error!),
            );
            cubit.clearMessage();
          } else if (state.pendingImport != null) {
            _showImportDialog(context, l10n);
          }
        },
        builder: (BuildContext context, DataManagementState state) {
          return ListView(
            padding: const EdgeInsets.only(bottom: 96),
            children: <Widget>[
              if (state.isBusy) const LinearProgressIndicator(),
              _SectionHeader(l10n.dataManagementBackupTitle),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(l10n.dataManagementBackupBody),
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.backup_outlined),
                title: Text(l10n.dataManagementExportBackup),
                trailing: const Icon(Icons.chevron_right),
                onTap: state.isBusy ? null : cubit.exportBackup,
              ),
              ListTile(
                leading: const Icon(Icons.share_outlined),
                title: Text(l10n.dataManagementShareBackup),
                trailing: const Icon(Icons.chevron_right),
                onTap: state.isBusy ? null : cubit.shareBackup,
              ),
              ListTile(
                leading: const Icon(Icons.restore_outlined),
                title: Text(l10n.dataManagementImportBackup),
                trailing: const Icon(Icons.chevron_right),
                onTap: state.isBusy ? null : cubit.pickImportFile,
              ),
              _SectionHeader(l10n.dataManagementExportCsvTitle),
              ListTile(
                leading: const Icon(Icons.table_chart_outlined),
                title: Text(l10n.dataManagementExportTransactions),
                trailing: const Icon(Icons.chevron_right),
                onTap: state.isBusy ? null : cubit.exportTransactionsCsv,
              ),
              ListTile(
                leading: const Icon(Icons.summarize_outlined),
                title: Text(l10n.dataManagementExportPeriods),
                trailing: const Icon(Icons.chevron_right),
                onTap: state.isBusy ? null : cubit.exportPeriodsCsv,
              ),
              _SectionHeader(l10n.dataManagementAboutTitle),
              ListTile(
                leading: const Icon(Icons.info_outlined),
                title: Text(l10n.appTitle),
                subtitle: Text(
                  l10n.dataManagementVersion('1.0.0+1'),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(l10n.dataManagementAboutBody),
              ),
              _SectionHeader(l10n.dataManagementPrivacyTitle),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                child: Text(l10n.dataManagementPrivacyBody),
              ),
              _SectionHeader(l10n.dataManagementDangerTitle),
              ListTile(
                leading: Icon(
                  Icons.delete_forever_outlined,
                  color: Theme.of(context).colorScheme.error,
                ),
                title: Text(
                  l10n.dataManagementClearAllTitle,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: state.isBusy
                    ? null
                    : () => _showClearAllDialog(context, l10n),
              ),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }

  String _messageText(AppLocalizations l10n, String key) => switch (key) {
        'dataManagementBackupSaved' => l10n.dataManagementBackupSaved,
        'dataManagementBackupShared' => l10n.dataManagementBackupShared,
        'dataManagementExported' => l10n.dataManagementExported,
        'dataManagementImportDone' => l10n.dataManagementImportDone,
        'dataManagementCleared' => l10n.dataManagementCleared,
        _ => l10n.commonDone,
      };

  /// Two-step wipe confirmation: the tile tap opens this dialog,
  /// which spells out exactly what is deleted and what survives;
  /// only the danger button inside it wipes anything. After a
  /// successful wipe the page pops back to the shell, whose listener
  /// has already reloaded every cubit and switched to the home tab —
  /// so the app lands on the designed first-run welcome.
  Future<void> _showClearAllDialog(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    final cubit = context.read<DataManagementCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(l10n.dataManagementClearAllTitle),
        content: Text(l10n.dataManagementClearAllBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.dataManagementClearAllConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await cubit.clearAllData();
    if (context.mounted && cubit.state.error == null) {
      Navigator.of(context).popUntil((Route<dynamic> route) => route.isFirst);
    }
  }

  Future<void> _showImportDialog(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    final cubit = context.read<DataManagementCubit>();
    final document = cubit.state.pendingImport;
    if (document == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        final exportedAt = AppDates.format(
          DateFormat('yyyy-MM-dd HH:mm'),
          document.exportedAt,
        );
        return AlertDialog(
          title: Text(l10n.dataManagementImportTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(l10n.dataManagementImportBody),
              const SizedBox(height: 12),
              Text(
                l10n.dataManagementImportSummary(
                  exportedAt,
                  document.periods.length,
                  document.transactions.length,
                ),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.commonConfirm),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      await cubit.confirmImport();
    } else {
      cubit.cancelImport();
    }
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title,
        style: theme.textTheme.titleMedium?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
