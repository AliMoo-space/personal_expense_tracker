import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';
import 'package:personal_expense_tracker/l10n/app_localizations.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_dates.dart';
import '../../../../core/utils/money.dart';
import '../../../../domain/entities/financial_period.dart';
import '../../../../domain/entities/transaction.dart';
import '../../../../domain/services/period_rules.dart';
import '../../../budgets/presentation/cubit/budgets_cubit.dart';
import '../../../categories/presentation/cubit/categories_cubit.dart';
import '../../../common/widgets/ledger_section.dart';
import '../../../payment_methods/presentation/cubit/payment_methods_cubit.dart';
import '../../../periods/presentation/cubit/periods_cubit.dart';
import '../../../periods/presentation/cubit/periods_state.dart';
import '../../../periods/presentation/pages/periods_page.dart';
import '../../../periods/presentation/pages/reset_period_page.dart';
import '../../../periods/presentation/widgets/edit_opening_balance_dialog.dart';
import '../../../periods/presentation/widgets/period_error_text.dart';
import '../../../savings_goals/presentation/cubit/savings_goals_cubit.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../../../statistics/presentation/cubit/statistics_cubit.dart';
import '../../../transactions/presentation/cubit/transactions_cubit.dart';
import '../../../transactions/presentation/pages/transaction_details_page.dart';
import '../../../transactions/presentation/widgets/quick_transaction_sheet.dart';
import '../../../transactions/presentation/widgets/transaction_tile.dart';

/// Simplified Home dashboard — Soft Minimal Obsidian & Sapphire identity.
///
/// Focuses strictly on four high-signal elements:
/// 1. Prominent tappable Available Balance hero card (with edit opening
///    balance affordance, Accumulated Savings, and Total Funds).
/// 2. Compact 3-column summary of active-period Income, Expenses, and Savings.
/// 3. Quick actions for adding an Expense or Income directly on Home.
/// 4. Short Recent Transactions list with a link to view all transactions.
///
/// Supports read-only pull-to-refresh without mutating, resetting, or
/// recreating any financial data.
class HomePage extends StatefulWidget {
  const HomePage({super.key, this.onViewAllTransactions, this.onViewBudgets});

  /// Switches the shell to the Transactions tab.
  final VoidCallback? onViewAllTransactions;

  /// Switches the shell to the Budgets tab.
  final VoidCallback? onViewBudgets;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Future<void>? _refreshFuture;

  /// Strictly read-only reload of dashboard cubits from local repositories.
  /// Prevents duplicate concurrent refresh operations and never triggers
  /// overdue-period closing or recurring transaction generation.
  Future<void> _handleRefresh() {
    final inFlight = _refreshFuture;
    if (inFlight != null) return inFlight;

    final periodsCubit = context.read<PeriodsCubit>();
    final transactionsCubit = context.read<TransactionsCubit>();
    final categoriesCubit = context.read<CategoriesCubit>();
    final paymentMethodsCubit = context.read<PaymentMethodsCubit>();
    final budgetsCubit = context.read<BudgetsCubit>();
    final statisticsCubit = context.read<StatisticsCubit>();
    final savingsGoalsCubit = context.read<SavingsGoalsCubit>();
    final settingsCubit = context.read<SettingsCubit>();

    final future = Future.wait<void>(<Future<void>>[
      periodsCubit.refresh(),
      transactionsCubit.refresh(),
      categoriesCubit.refresh(),
      paymentMethodsCubit.refresh(),
      budgetsCubit.refresh(),
      statisticsCubit.refresh(),
      savingsGoalsCubit.refresh(),
      settingsCubit.refresh(),
    ]);
    _refreshFuture = future;
    future.whenComplete(() {
      if (identical(_refreshFuture, future)) {
        _refreshFuture = null;
      }
    });
    return future;
  }

  Future<void> _editOpeningBalance(
    BuildContext context, {
    required int? periodId,
    required int currentOpeningBalanceMinor,
    required String currencyCode,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final newOpening = await showEditOpeningBalanceDialog(
      context,
      currentOpeningBalanceMinor: currentOpeningBalanceMinor,
      currencyCode: currencyCode,
    );
    if (newOpening == null || !context.mounted) return;

    final periodsCubit = context.read<PeriodsCubit>();
    final settingsCubit = context.read<SettingsCubit>();
    final transactionsCubit = context.read<TransactionsCubit>();
    final budgetsCubit = context.read<BudgetsCubit>();
    final statisticsCubit = context.read<StatisticsCubit>();

    final bool ok;
    if (periodId != null) {
      ok = await periodsCubit.updateActivePeriodOpeningBalance(
        periodId: periodId,
        openingBalanceMinor: newOpening,
      );
      if (ok) {
        await settingsCubit.refresh();
        await statisticsCubit.refresh();
      }
    } else {
      final start = AppDates.startOfDay(DateTime.now());
      ok = await periodsCubit.startFirstPeriod(
        startDate: start,
        endDate: PeriodRules.defaultEndDateFor(start),
        openingBalanceMinor: newOpening,
      );
      if (ok) {
        await settingsCubit.setDefaultOpeningBalance(newOpening);
        await Future.wait<void>(<Future<void>>[
          transactionsCubit.refresh(),
          budgetsCubit.refresh(),
          statisticsCubit.refresh(),
        ]);
      }
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? l10n.periodOpeningBalanceUpdated
              : periodErrorMessage(
                  l10n,
                  periodsCubit.state.errorCode ?? 'error_generic',
                ),
        ),
      ),
    );
  }

  Future<void> _openQuickEntry(
    BuildContext context,
    TransactionType type,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final saved = await showQuickTransactionSheet(context, type: type);
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.transactionsSaved)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settingsState = context.watch<SettingsCubit>().state;
    final currencyCode = settingsState.currencyCode;
    final hideBalance = settingsState.hideBalance;

    return Scaffold(
      body: BlocBuilder<PeriodsCubit, PeriodsState>(
        builder: (BuildContext context, PeriodsState state) {
          final txCubit = context.watch<TransactionsCubit>();
          if (state.isLoading || txCubit.state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          final overview = state.overview;
          final active = overview.activePeriod;
          final summary = overview.activeSummary;

          final categories = context
              .watch<CategoriesCubit>()
              .state
              .categories;
          final paymentMethods = context
              .watch<PaymentMethodsCubit>()
              .state
              .methods;
          final recent = active == null
              ? const <Transaction>[]
              : txCubit.recentForPeriod(active.id, limit: 5);
          final locale = Localizations.localeOf(context).languageCode;
          final shortDateFormat = DateFormat.MMMd(locale);
          final periodRangeText = active == null
              ? null
              : _formatPeriodRange(active, shortDateFormat, l10n);
          final periodStatusText = active == null
              ? null
              : _formatPeriodStatus(active, shortDateFormat, l10n);

          return SafeArea(
            bottom: false,
            child: RefreshIndicator(
              onRefresh: _handleRefresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 104),
                children: <Widget>[
                  _HomeHeader(
                    l10n: l10n,
                    hasActivePeriod: active != null,
                    activePeriodName: active?.name ?? l10n.periodsTitle,
                    periodSubtitle: periodRangeText,
                    periodStatusBadge: periodStatusText,
                    onTapPeriod: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const PeriodsPage(),
                      ),
                    ),
                    onEndPeriod: active == null
                        ? null
                        : () => openResetPeriodFlow(context, active),
                  ),
                  const SizedBox(height: 18),

                  // 1. Prominent tappable Available Balance card.
                  _BalanceHeroCard(
                    label: l10n.availableBalance,
                    editHint: l10n.homeEditOpeningBalanceHint,
                    amountText: Money.format(
                      overview.availableBalanceMinor,
                      currencyCode: currencyCode,
                    ),
                    accumulatedSavingsLabel: l10n.accumulatedSavings,
                    accumulatedSavingsText: Money.format(
                      overview.accumulatedSavingsMinor,
                      currencyCode: currencyCode,
                    ),
                    totalFundsLabel: l10n.totalFunds,
                    totalFundsText: Money.format(
                      overview.totalFundsMinor,
                      currencyCode: currencyCode,
                    ),
                    hidden: hideBalance,
                    toggleTooltip: hideBalance
                        ? l10n.homeShowBalance
                        : l10n.homeHideBalance,
                    onTap: () => _editOpeningBalance(
                      context,
                      periodId: active?.id,
                      currentOpeningBalanceMinor:
                          summary?.openingBalanceMinor ??
                          settingsState.defaultOpeningBalanceMinor,
                      currencyCode: currencyCode,
                    ),
                    onToggleHidden: () =>
                        context.read<SettingsCubit>().toggleHideBalance(),
                  ),
                  const SizedBox(height: 14),

                  // 2. Compact summary of Income, Expenses, and Savings.
                  _CompactPeriodSummary(
                    incomeLabel: l10n.periodIncome,
                    incomeMinor: summary?.totalIncomeMinor ?? 0,
                    expenseLabel: l10n.periodExpense,
                    expenseMinor: summary?.totalExpenseMinor ?? 0,
                    savingsLabel: l10n.periodSavings,
                    savingsMinor: summary?.totalSavingsMinor ?? 0,
                    currencyCode: currencyCode,
                    hidden: hideBalance,
                  ),
                  const SizedBox(height: 14),

                  // 3. Quick actions for adding an Expense or Income.
                  _QuickActionsRow(
                    addExpenseLabel: l10n.homeAddExpense,
                    addIncomeLabel: l10n.homeAddIncome,
                    onAddExpense: () =>
                        _openQuickEntry(context, TransactionType.expense),
                    onAddIncome: () =>
                        _openQuickEntry(context, TransactionType.income),
                  ),
                  const SizedBox(height: 20),

                  // 4. Short Recent Transactions list (or clean zero state).
                  if (recent.isEmpty)
                    _ZeroTransactionsCard(
                      activePeriodName: active?.name,
                      periodRangeText: periodRangeText,
                      openingBalanceMinor: summary?.openingBalanceMinor ?? 0,
                      currencyCode: currencyCode,
                      hidden: hideBalance,
                      onAddExpense: () =>
                          _openQuickEntry(context, TransactionType.expense),
                      onEditOpeningBalance: () => _editOpeningBalance(
                        context,
                        periodId: active?.id,
                        currentOpeningBalanceMinor:
                            summary?.openingBalanceMinor ??
                            settingsState.defaultOpeningBalanceMinor,
                        currencyCode: currencyCode,
                      ),
                    )
                  else
                    LedgerSection(
                      title: l10n.homeRecentTransactions,
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      trailing: TextButton(
                        onPressed: widget.onViewAllTransactions,
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                        ),
                        child: Text(l10n.homeViewAll),
                      ),
                      child: Column(
                        children: <Widget>[
                          for (var i = 0; i < recent.length; i++)
                            TransactionTile(
                              transaction: recent[i],
                              category: categories
                                  .where((c) => c.id == recent[i].categoryId)
                                  .firstOrNull,
                              paymentMethod: recent[i].paymentMethodId == null
                                  ? null
                                  : paymentMethods
                                        .where(
                                          (m) =>
                                              m.id == recent[i].paymentMethodId,
                                        )
                                        .firstOrNull,
                              currencyCode: currencyCode,
                              showDivider: i < recent.length - 1,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => TransactionDetailsPage(
                                    transaction: recent[i],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
  String _formatPeriodRange(
    FinancialPeriod period,
    DateFormat dateFormat,
    AppLocalizations l10n,
  ) {
    final start = AppDates.format(dateFormat, period.startDate);
    if (period.endDate == null) {
      return '$start — ${l10n.periodOpenEnded}';
    }
    return '$start — ${AppDates.format(dateFormat, period.endDate!)}';
  }

  String? _formatPeriodStatus(
    FinancialPeriod period,
    DateFormat dateFormat,
    AppLocalizations l10n,
  ) {
    final today = AppDates.startOfDay(DateTime.now());
    final start = AppDates.startOfDay(period.startDate);
    if (today.isBefore(start)) {
      return l10n.homePeriodStartsOn(AppDates.format(dateFormat, start));
    }
    final end = period.endDate == null
        ? null
        : AppDates.startOfDay(period.endDate!);
    if (end == null) return null;
    final remaining = end.difference(today).inDays;
    if (remaining == 0) return l10n.homePeriodEndsToday;
    if (remaining > 0) return l10n.homePeriodDaysLeft(remaining);
    return null;
  }
}

/// Compact top greeting header with brand tag and optional active-period chip.
class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.l10n,
    this.hasActivePeriod = false,
    this.activePeriodName,
    this.periodSubtitle,
    this.periodStatusBadge,
    this.onTapPeriod,
    this.onEndPeriod,
  });

  final AppLocalizations l10n;
  final bool hasActivePeriod;
  final String? activePeriodName;
  final String? periodSubtitle;
  final String? periodStatusBadge;
  final VoidCallback? onTapPeriod;
  final VoidCallback? onEndPeriod;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final incomeColor = AppTheme.incomeOf(context);
    final greeting = DateTime.now().hour < 12
        ? l10n.homeGreetingMorning
        : l10n.homeGreetingEvening;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.account_balance_wallet_rounded,
                size: 15,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.appTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (activePeriodName != null && onTapPeriod != null) ...<Widget>[
              const SizedBox(width: 8),
              Material(
                color: theme.colorScheme.surfaceContainerHighest,
                shape: StadiumBorder(
                  side: BorderSide(color: theme.dividerColor, width: 1),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onTapPeriod,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      10,
                      5,
                      6,
                      5,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        if (hasActivePeriod)
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: incomeColor,
                              shape: BoxShape.circle,
                            ),
                          )
                        else
                          Icon(
                            Icons.calendar_today_rounded,
                            size: 13,
                            color: theme.colorScheme.primary,
                          ),
                        const SizedBox(width: 6),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 118),
                          child: Text(
                            activePeriodName!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 16,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        Text(
          greeting,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                periodSubtitle == null
                    ? l10n.homeSummaryTitle
                    : periodStatusBadge == null
                    ? periodSubtitle!
                    : '$periodSubtitle • $periodStatusBadge',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (onEndPeriod != null) ...<Widget>[
              const SizedBox(width: 8),
              Material(
                color: theme.colorScheme.primaryContainer.withValues(
                  alpha: 0.65,
                ),
                borderRadius: BorderRadius.circular(999),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onEndPeriod,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.restart_alt_rounded,
                          size: 14,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          l10n.periodEndAction,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// Tappable Sapphire hero card showing Available Balance (with an edit
/// opening balance affordance), Accumulated Savings, and Total Funds.
class _BalanceHeroCard extends StatelessWidget {
  const _BalanceHeroCard({
    required this.label,
    required this.editHint,
    required this.amountText,
    required this.accumulatedSavingsLabel,
    required this.accumulatedSavingsText,
    required this.totalFundsLabel,
    required this.totalFundsText,
    required this.hidden,
    required this.toggleTooltip,
    required this.onTap,
    required this.onToggleHidden,
  });

  final String label;
  final String editHint;
  final String amountText;
  final String accumulatedSavingsLabel;
  final String accumulatedSavingsText;
  final String totalFundsLabel;
  final String totalFundsText;
  final bool hidden;
  final String toggleTooltip;
  final VoidCallback onTap;
  final VoidCallback onToggleHidden;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppTheme.heroGradientOf(context),
        borderRadius: BorderRadius.circular(24),
        border: isDark
            ? Border.all(
                color: AppTheme.primaryDark.withValues(alpha: 0.28),
                width: 1,
              )
            : null,
        boxShadow: isDark
            ? null
            : <BoxShadow>[
                BoxShadow(
                  color: AppTheme.primary.withValues(alpha: 0.24),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            splashColor: Colors.white.withValues(alpha: 0.12),
            highlightColor: Colors.white.withValues(alpha: 0.06),
            child: Stack(
              children: <Widget>[
                PositionedDirectional(
                  top: -36,
                  end: -28,
                  child: Container(
                    width: 130,
                    height: 130,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(
                        alpha: isDark ? 0.05 : 0.10,
                      ),
                    ),
                  ),
                ),
                PositionedDirectional(
                  bottom: -48,
                  start: -24,
                  child: Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(
                        alpha: isDark ? 0.03 : 0.06,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(20, 18, 16, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Icon(
                            Icons.account_balance_rounded,
                            size: 16,
                            color: Colors.white.withValues(alpha: 0.84),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: Colors.white.withValues(alpha: 0.88),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Flexible(
                            flex: 0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Icon(
                                    Icons.edit_outlined,
                                    size: 14,
                                    color: Colors.white.withValues(alpha: 0.92),
                                  ),
                                  const SizedBox(width: 4),
                                  ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 110,
                                    ),
                                    child: Text(
                                      editHint,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            color: Colors.white.withValues(
                                              alpha: 0.92,
                                            ),
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Material(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                            clipBehavior: Clip.antiAlias,
                            child: IconButton(
                              onPressed: onToggleHidden,
                              tooltip: toggleTooltip,
                              style: IconButton.styleFrom(
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 36,
                                minHeight: 36,
                              ),
                              padding: const EdgeInsets.all(6),
                              icon: Icon(
                                hidden
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                size: 19,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          hidden ? '••••••' : amountText,
                          textDirection: TextDirection.ltr,
                          style: theme.textTheme.displaySmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            letterSpacing: hidden ? 3 : null,
                            fontFeatures: AppTheme.tabularFigures,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Divider(
                        height: 1,
                        color: Colors.white.withValues(alpha: 0.18),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: _HeroSubMetric(
                              label: accumulatedSavingsLabel,
                              value: hidden ? '••••' : accumulatedSavingsText,
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 30,
                            margin: const EdgeInsets.symmetric(horizontal: 12),
                            color: Colors.white.withValues(alpha: 0.18),
                          ),
                          Expanded(
                            child: _HeroSubMetric(
                              label: totalFundsLabel,
                              value: hidden ? '••••' : totalFundsText,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroSubMetric extends StatelessWidget {
  const _HeroSubMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelSmall?.copyWith(
            color: Colors.white.withValues(alpha: 0.78),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            value,
            textDirection: TextDirection.ltr,
            style: theme.textTheme.titleSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontFeatures: AppTheme.tabularFigures,
            ),
          ),
        ),
      ],
    );
  }
}

/// Single compact card summarizing active-period Income, Expenses, and Savings.
class _CompactPeriodSummary extends StatelessWidget {
  const _CompactPeriodSummary({
    required this.incomeLabel,
    required this.incomeMinor,
    required this.expenseLabel,
    required this.expenseMinor,
    required this.savingsLabel,
    required this.savingsMinor,
    required this.currencyCode,
    required this.hidden,
  });

  final String incomeLabel;
  final int incomeMinor;
  final String expenseLabel;
  final int expenseMinor;
  final String savingsLabel;
  final int savingsMinor;
  final String currencyCode;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final incomeColor = AppTheme.incomeOf(context);
    final expenseColor = theme.colorScheme.error;
    final savingsColor = theme.colorScheme.primary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: AppTheme.cardDecoration(context, radius: 20),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _SummaryMetric(
              label: incomeLabel,
              amount: hidden
                  ? '••••'
                  : Money.format(incomeMinor, currencyCode: currencyCode),
              color: incomeColor,
              softColor: AppTheme.incomeSoftOf(context),
              icon: Icons.south_west_rounded,
            ),
          ),
          Container(
            width: 1,
            height: 40,
            margin: const EdgeInsets.symmetric(horizontal: 8),
            color: theme.dividerColor,
          ),
          Expanded(
            child: _SummaryMetric(
              label: expenseLabel,
              amount: hidden
                  ? '••••'
                  : Money.format(expenseMinor, currencyCode: currencyCode),
              color: expenseColor,
              softColor: AppTheme.expenseSoftOf(context),
              icon: Icons.north_east_rounded,
            ),
          ),
          Container(
            width: 1,
            height: 40,
            margin: const EdgeInsets.symmetric(horizontal: 8),
            color: theme.dividerColor,
          ),
          Expanded(
            child: _SummaryMetric(
              label: savingsLabel,
              amount: hidden
                  ? '••••'
                  : Money.format(savingsMinor, currencyCode: currencyCode),
              color: savingsColor,
              softColor: theme.colorScheme.primaryContainer,
              icon: Icons.savings_outlined,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.amount,
    required this.color,
    required this.softColor,
    required this.icon,
  });

  final String label;
  final String amount;
  final Color color;
  final Color softColor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: softColor,
                borderRadius: BorderRadius.circular(7),
              ),
              child: Icon(icon, size: 14, color: color),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            amount,
            textDirection: TextDirection.ltr,
            style: theme.textTheme.titleSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
              fontFeatures: AppTheme.tabularFigures,
            ),
          ),
        ),
      ],
    );
  }
}

/// Compact dual quick-entry buttons directly on Home: Add Expense & Add Income.
class _QuickActionsRow extends StatelessWidget {
  const _QuickActionsRow({
    required this.addExpenseLabel,
    required this.addIncomeLabel,
    required this.onAddExpense,
    required this.onAddIncome,
  });

  final String addExpenseLabel;
  final String addIncomeLabel;
  final VoidCallback onAddExpense;
  final VoidCallback onAddIncome;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final expenseColor = theme.colorScheme.error;
    final incomeColor = AppTheme.incomeOf(context);
    return Row(
      children: <Widget>[
        Expanded(
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: expenseColor,
              foregroundColor: theme.colorScheme.onError,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 13),
            ),
            onPressed: onAddExpense,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const Icon(Icons.remove_circle_outline_rounded, size: 18),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    addExpenseLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: FilledButton.tonal(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.incomeSoftOf(context),
              foregroundColor: incomeColor,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 13),
            ),
            onPressed: onAddIncome,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const Icon(Icons.add_circle_outline_rounded, size: 18),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    addIncomeLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Compact zero-transactions state when the active period has no entries yet.
class _ZeroTransactionsCard extends StatelessWidget {
  const _ZeroTransactionsCard({
    this.activePeriodName,
    this.periodRangeText,
    required this.openingBalanceMinor,
    required this.currencyCode,
    required this.hidden,
    required this.onAddExpense,
    this.onEditOpeningBalance,
  });

  final String? activePeriodName;
  final String? periodRangeText;
  final int openingBalanceMinor;
  final String currencyCode;
  final bool hidden;
  final VoidCallback onAddExpense;
  final VoidCallback? onEditOpeningBalance;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final incomeColor = AppTheme.incomeOf(context);
    final formattedOpening = hidden
        ? '••••'
        : Money.format(openingBalanceMinor, currencyCode: currencyCode);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
      decoration: AppTheme.cardDecoration(context),
      child: Column(
        children: <Widget>[
          if (activePeriodName != null) ...<Widget>[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.incomeSoftOf(context),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.flag_outlined,
                    size: 14,
                    color: incomeColor,
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      periodRangeText == null
                          ? l10n.homeNewPeriodReadyBadge
                          : '${l10n.homeNewPeriodReadyBadge} • $periodRangeText',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: incomeColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ] else ...<Widget>[
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.receipt_long_outlined,
                size: 26,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 12),
          ],
          Text(
            l10n.homeZeroTransactionsTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            l10n.homeZeroTransactionsBody(formattedOpening),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 8,
            children: <Widget>[
              OutlinedButton.icon(
                onPressed: onAddExpense,
                icon: const Icon(Icons.add, size: 18),
                label: Text(l10n.homeAddFirstTransaction),
              ),
              if (onEditOpeningBalance != null)
                TextButton.icon(
                  onPressed: onEditOpeningBalance,
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: Text(l10n.periodEditOpeningBalanceTitle),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
