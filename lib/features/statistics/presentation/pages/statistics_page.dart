import 'package:material_ui/material_ui.dart';
import 'package:personal_expense_tracker/l10n/app_localizations.dart';

import '../../../common/widgets/empty_state.dart';

/// Statistics & reports placeholder (Phase 1). Charts (fl_chart) and
/// period comparisons are built in Phase 4.
class StatisticsPage extends StatelessWidget {
  const StatisticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.statisticsTitle)),
      body: EmptyState(
        icon: Icons.bar_chart_outlined,
        title: l10n.statisticsEmptyTitle,
        body: l10n.statisticsEmptyBody,
      ),
    );
  }
}
