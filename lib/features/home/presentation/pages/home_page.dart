import 'package:material_ui/material_ui.dart';
import 'package:personal_expense_tracker/l10n/app_localizations.dart';

import '../../../common/widgets/empty_state.dart';

/// Home dashboard placeholder (Phase 1).
///
/// The real dashboard (balance, period income/expenses, charts, recent
/// transactions) is built in Phases 2-4 on top of the financial-period core.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.homeTitle)),
      body: EmptyState(
        icon: Icons.account_balance_wallet_outlined,
        title: l10n.homeEmptyTitle,
        body: l10n.homeEmptyBody,
      ),
    );
  }
}
