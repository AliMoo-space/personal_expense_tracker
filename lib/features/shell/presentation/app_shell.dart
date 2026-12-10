import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_expense_tracker/l10n/app_localizations.dart';

import '../../budgets/presentation/cubit/budgets_cubit.dart';
import '../../budgets/presentation/pages/budgets_page.dart';
import '../../categories/presentation/cubit/categories_cubit.dart';
import '../../data_management/presentation/cubit/data_management_cubit.dart';
import '../../data_management/presentation/cubit/data_management_state.dart';
import '../../home/presentation/pages/home_page.dart';
import '../../payment_methods/presentation/cubit/payment_methods_cubit.dart';
import '../../periods/presentation/cubit/periods_cubit.dart';
import '../../recurring/presentation/cubit/recurring_cubit.dart';
import '../../savings_goals/presentation/cubit/savings_goals_cubit.dart';
import '../../settings/presentation/cubit/settings_cubit.dart';
import '../../settings/presentation/pages/settings_page.dart';
import '../../statistics/presentation/cubit/statistics_cubit.dart';
import '../../statistics/presentation/pages/statistics_page.dart';
import '../../transactions/presentation/cubit/transactions_cubit.dart';
import '../../transactions/presentation/cubit/transactions_state.dart';
import '../../transactions/presentation/pages/add_edit_transaction_page.dart';
import '../../transactions/presentation/pages/transactions_page.dart';

/// Bottom-navigation shell: Home / Transactions / Statistics / Budgets /
/// Settings, with a central quick-add button for a new transaction.
/// The selected tab index is local UI state only (not feature state),
/// so a plain [StatefulWidget] is used here; all feature state lives
/// in Cubits.
///
/// Period totals refresh silently whenever the transaction list
/// changes, so the dashboard never shows stale numbers after an
/// add/edit/delete made from any screen. Budget progress and
/// statistics refresh the same way.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  /// The last wipe the shell already reacted to, so a later restore
  /// (which also reloads the cubits) does not send the user home
  /// again.
  DateTime? _lastClearedAt;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Adding a transaction needs a financial period to belong to, so
    // the quick-add button is hidden until the first period exists.
    // It also used to float over the empty state's primary button.
    final hasActivePeriod =
        context
            .watch<PeriodsCubit>()
            .state
            .overview
            .activePeriod !=
        null;
    return BlocListener<DataManagementCubit, DataManagementState>(
      listenWhen:
          (DataManagementState previous, DataManagementState current) =>
              (previous.restoredAt != current.restoredAt &&
                  current.restoredAt != null) ||
              (previous.clearedAt != current.clearedAt &&
                  current.clearedAt != null),
      listener: (BuildContext context, DataManagementState state) {
        // A restore or a wipe replaces the whole database, so every
        // cubit reloads from scratch; otherwise the screens would
        // keep showing the pre-restore data. A wipe additionally
        // returns to the home tab, which now shows the first-run
        // welcome.
        context.read<SettingsCubit>().load();
        context.read<PeriodsCubit>().load();
        context.read<TransactionsCubit>().load();
        context.read<CategoriesCubit>().load();
        context.read<PaymentMethodsCubit>().load();
        context.read<BudgetsCubit>().load();
        context.read<StatisticsCubit>().load();
        context.read<SavingsGoalsCubit>().load();
        context.read<RecurringCubit>().load();
        if (state.clearedAt != null && state.clearedAt != _lastClearedAt) {
          _lastClearedAt = state.clearedAt;
          setState(() => _currentIndex = 0);
        }
      },
      child: BlocListener<TransactionsCubit, TransactionsState>(
      listenWhen:
          (TransactionsState previous, TransactionsState current) =>
              previous.transactions != current.transactions,
      listener: (BuildContext context, TransactionsState state) {
        context.read<PeriodsCubit>().refresh();
        context.read<BudgetsCubit>().refresh();
        context.read<StatisticsCubit>().refresh();
      },
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: <Widget>[
            HomePage(
              onViewAllTransactions: () =>
                  setState(() => _currentIndex = 1),
              onViewBudgets: () => setState(() => _currentIndex = 3),
            ),
            const TransactionsPage(),
            const StatisticsPage(),
            const BudgetsPage(),
            const SettingsPage(),
          ],
        ),
        floatingActionButton: hasActivePeriod
            ? FloatingActionButton.extended(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Theme.of(context).colorScheme.onPrimary,
                onPressed: () async {
                  final saved = await Navigator.of(context).push<bool>(
                    MaterialPageRoute<bool>(
                      builder: (_) => const AddEditTransactionPage(),
                    ),
                  );
                  if (saved == true && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.transactionsSaved)),
                    );
                  }
                },
                icon: const Icon(Icons.add),
                label: Text(l10n.transactionAddTitle),
              )
            : null,
        floatingActionButtonLocation:
            FloatingActionButtonLocation.centerFloat,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (int index) {
            setState(() => _currentIndex = index);
          },
          destinations: <NavigationDestination>[
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home),
              label: l10n.navHome,
            ),
            NavigationDestination(
              icon: const Icon(Icons.receipt_long_outlined),
              selectedIcon: const Icon(Icons.receipt_long),
              label: l10n.navTransactions,
            ),
            NavigationDestination(
              icon: const Icon(Icons.bar_chart_outlined),
              selectedIcon: const Icon(Icons.bar_chart),
              label: l10n.navStatistics,
            ),
            NavigationDestination(
              icon: const Icon(Icons.account_balance_wallet_outlined),
              selectedIcon: const Icon(Icons.account_balance_wallet),
              label: l10n.navBudgets,
            ),
            NavigationDestination(
              icon: const Icon(Icons.settings_outlined),
              selectedIcon: const Icon(Icons.settings),
              label: l10n.navSettings,
            ),
          ],
        ),
      ),
    ),
    );
  }
}
