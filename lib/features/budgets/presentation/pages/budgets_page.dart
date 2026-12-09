import 'package:material_ui/material_ui.dart';
import 'package:personal_expense_tracker/l10n/app_localizations.dart';

import '../../../common/widgets/empty_state.dart';

/// Budgets placeholder (Phase 1). Period-based budgets are built in
/// Phase 4.
class BudgetsPage extends StatelessWidget {
  const BudgetsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.budgetsTitle)),
      body: EmptyState(
        icon: Icons.account_balance_wallet_outlined,
        title: l10n.budgetsEmptyTitle,
        body: l10n.budgetsEmptyBody,
      ),
    );
  }
}
