import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_expense_tracker/l10n/app_localizations.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/app_dates.dart';
import '../../../../core/utils/money.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../../presentation/cubit/periods_cubit.dart';
import '../cubit/periods_state.dart';
import '../widgets/period_error_text.dart';

/// The manual reset confirmation screen.
///
/// Shows the current period's summary (income, expenses, net), the
/// impact of the reset before confirmation (closing balance of the old
/// period, opening balance of the new one, new net starting at 0, total
/// balance unchanged), and asks for the new period's start date. The
/// reset itself runs in one database transaction in the repository.
class ResetPeriodPage extends StatefulWidget {
  const ResetPeriodPage({super.key});

  @override
  State<ResetPeriodPage> createState() => _ResetPeriodPageState();
}

class _ResetPeriodPageState extends State<ResetPeriodPage> {
  final _nameController = TextEditingController();
  final _adjustmentController = TextEditingController(text: '0');
  final _notesController = TextEditingController();
  DateTime? _newStartDate;
  DateTime? _newEndDate;

  @override
  void dispose() {
    _nameController.dispose();
    _adjustmentController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final dateFormat = DateFormat.yMMMd(locale);
    final currencyCode = context
        .watch<SettingsCubit>()
        .state
        .currencyCode;
    final cubit = context.read<PeriodsCubit>();
    final earliest = cubit.earliestNewStartDate;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.resetPeriodTitle)),
      body: BlocListener<PeriodsCubit, PeriodsState>(
        listener: (BuildContext context, PeriodsState state) {
          if (state.errorCode != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(periodErrorMessage(l10n, state.errorCode!)),
              ),
            );
            context.read<PeriodsCubit>().clearError();
          }
          if (state.justReset) {
            context.read<PeriodsCubit>().clearJustReset();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.resetDone)),
            );
            Navigator.of(context).pop();
          }
        },
        child: BlocBuilder<PeriodsCubit, PeriodsState>(
          builder: (BuildContext context, PeriodsState state) {
            final overview = state.overview;
            final active = overview.activePeriod;
            final summary = overview.activeSummary;
            if (active == null || summary == null || earliest == null) {
              return Center(child: Text(l10n.errorPeriodNoActive));
            }
            // Default new start: the day after the active period ends.
            final effectiveStart = _newStartDate ?? earliest;
            final adjustmentMinor =
                Money.tryParseMajorToMinor(_adjustmentController.text) ??
                0;
            ResetPreview? preview;
            String? previewError;
            try {
              preview = cubit.buildResetPreview(
                newStartDate: effectiveStart,
                openingAdjustmentMinor: adjustmentMinor,
              );
            } on Failure catch (failure) {
              previewError = failure.message;
            }
            return ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                Text(l10n.resetPeriodBody),
                const SizedBox(height: 16),
                _SummaryCard(
                  title: active.name,
                  incomeMinor: summary.totalIncomeMinor,
                  expenseMinor: summary.totalExpenseMinor,
                  netMinor: summary.netMinor,
                  currencyCode: currencyCode,
                  l10n: l10n,
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: l10n.periodName,
                    border: const OutlineInputBorder(),
                  ),
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),
                ListTile(
                  title: Text(l10n.resetNewStartDate),
                  subtitle: Text(dateFormat.format(effectiveStart)),
                  trailing: const Icon(Icons.calendar_today_outlined),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: effectiveStart,
                      firstDate: earliest,
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      setState(
                        () => _newStartDate = AppDates.startOfDay(picked),
                      );
                    }
                  },
                ),
                ListTile(
                  title: Text(l10n.resetNewEndDate),
                  subtitle: Text(
                    _newEndDate == null
                        ? l10n.periodOpenEnded
                        : dateFormat.format(_newEndDate!),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      if (_newEndDate != null)
                        IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () =>
                              setState(() => _newEndDate = null),
                        ),
                      const Icon(Icons.calendar_today_outlined),
                    ],
                  ),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _newEndDate ?? effectiveStart,
                      firstDate: effectiveStart,
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      setState(
                        () => _newEndDate = AppDates.startOfDay(picked),
                      );
                    }
                  },
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _adjustmentController,
                  decoration: InputDecoration(
                    labelText: l10n.resetOpeningAdjustment,
                    border: const OutlineInputBorder(),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                    signed: true,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _notesController,
                  decoration: InputDecoration(
                    labelText: l10n.periodNotes,
                    border: const OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 24),
                if (previewError != null)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        periodErrorMessage(l10n, previewError),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  )
                else if (preview != null)
                  _ImpactCard(
                    preview: preview,
                    activeName: active.name,
                    currencyCode: currencyCode,
                    l10n: l10n,
                    dateFormat: dateFormat,
                  ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: state.isSaving || preview == null
                      ? null
                      : () async {
                          await cubit.resetPeriod(
                            name: _nameController.text,
                            newStartDate: effectiveStart,
                            newEndDate: _newEndDate,
                            openingAdjustmentMinor: adjustmentMinor,
                            notes: _notesController.text,
                          );
                        },
                  child: state.isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.resetConfirm),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.incomeMinor,
    required this.expenseMinor,
    required this.netMinor,
    required this.currencyCode,
    required this.l10n,
  });

  final String title;
  final int incomeMinor;
  final int expenseMinor;
  final int netMinor;
  final String currencyCode;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            _AmountRow(
              label: l10n.periodIncome,
              minor: incomeMinor,
              currencyCode: currencyCode,
            ),
            _AmountRow(
              label: l10n.periodExpense,
              minor: expenseMinor,
              currencyCode: currencyCode,
            ),
            const Divider(),
            _AmountRow(
              label: l10n.periodNet,
              minor: netMinor,
              currencyCode: currencyCode,
              bold: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _ImpactCard extends StatelessWidget {
  const _ImpactCard({
    required this.preview,
    required this.activeName,
    required this.currencyCode,
    required this.l10n,
    required this.dateFormat,
  });

  final ResetPreview preview;
  final String activeName;
  final String currencyCode;
  final AppLocalizations l10n;
  final DateFormat dateFormat;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              l10n.resetImpactTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            _AmountRow(
              label: l10n.resetImpactPreviousClosing,
              minor: preview.previousClosingBalanceMinor,
              currencyCode: currencyCode,
            ),
            _AmountRow(
              label: l10n.resetImpactNewOpening,
              minor: preview.newOpeningBalanceMinor,
              currencyCode: currencyCode,
            ),
            _AmountRow(
              label: l10n.resetImpactNewNet,
              minor: preview.newPeriodNetMinor,
              currencyCode: currencyCode,
            ),
            const Divider(),
            _AmountRow(
              label: l10n.resetImpactTotalUnchanged,
              minor: preview.totalBalanceMinor,
              currencyCode: currencyCode,
              bold: true,
            ),
            const SizedBox(height: 8),
            Text(
              '${l10n.resetImpactPreviousEnd}: '
              '${dateFormat.format(preview.previousEndDate)}',
            ),
          ],
        ),
      ),
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({
    required this.label,
    required this.minor,
    required this.currencyCode,
    this.bold = false,
  });

  final String label;
  final int minor;
  final String currencyCode;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = bold
        ? Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.bold,
          )
        : Theme.of(context).textTheme.bodyLarge;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(label, style: style),
          Text(
            Money.format(minor, currencyCode: currencyCode),
            style: style,
          ),
        ],
      ),
    );
  }
}
