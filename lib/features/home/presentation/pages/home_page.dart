import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_expense_tracker/l10n/app_localizations.dart';

import '../../../../core/utils/money.dart';
import '../../../common/widgets/empty_state.dart';
import '../../../periods/presentation/cubit/periods_cubit.dart';
import '../../../periods/presentation/cubit/periods_state.dart';
import '../../../periods/presentation/pages/periods_page.dart';
import '../../../periods/presentation/pages/reset_period_page.dart';
import '../../../periods/presentation/pages/start_first_period_page.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';

/// Home dashboard (Phase 2).
///
/// Every number depends on the currently active financial period:
/// total real balance (never zeroed by a reset), the period's income,
/// expenses and net movement, plus the period's name and dates. The
/// reset and history actions live here for quick access. Charts and
/// recent transactions arrive in Phases 3-4.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final dateFormat = DateFormat.yMMMd(locale);
    final currencyCode = context
        .watch<SettingsCubit>()
        .state
        .currencyCode;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.homeTitle)),
      body: BlocBuilder<PeriodsCubit, PeriodsState>(
        builder: (BuildContext context, PeriodsState state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          final overview = state.overview;
          final active = overview.activePeriod;
          final summary = overview.activeSummary;
          if (active == null || summary == null) {
            return Column(
              children: <Widget>[
                Expanded(
                  child: EmptyState(
                    icon: Icons.account_balance_wallet_outlined,
                    title: l10n.homeEmptyTitle,
                    body: l10n.homeEmptyBody,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const StartFirstPeriodPage(),
                      ),
                    ),
                    child: Text(l10n.homeStartPeriodButton),
                  ),
                ),
              ],
            );
          }
          final range = active.endDate == null
              ? '${dateFormat.format(active.startDate)} — '
                    '${l10n.periodOpenEnded}'
              : '${dateFormat.format(active.startDate)} — '
                    '${dateFormat.format(active.endDate!)}';
          return ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.totalBalance,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        Money.format(
                          overview.totalBalanceMinor,
                          currencyCode: currencyCode,
                        ),
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        active.name,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(range),
                      const SizedBox(height: 12),
                      _AmountRow(
                        label: l10n.periodIncome,
                        minor: summary.totalIncomeMinor,
                        currencyCode: currencyCode,
                      ),
                      _AmountRow(
                        label: l10n.periodExpense,
                        minor: summary.totalExpenseMinor,
                        currencyCode: currencyCode,
                      ),
                      const Divider(),
                      _AmountRow(
                        label: l10n.periodNet,
                        minor: summary.netMinor,
                        currencyCode: currencyCode,
                        bold: true,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${l10n.periodTransactionCount}: '
                        '${summary.transactionCount}',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ResetPeriodPage(),
                  ),
                ),
                icon: const Icon(Icons.restart_alt_outlined),
                label: Text(l10n.homeResetButton),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const PeriodsPage(),
                  ),
                ),
                icon: const Icon(Icons.history_outlined),
                label: Text(l10n.homeHistoryButton),
              ),
            ],
          );
        },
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
        ? Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)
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
