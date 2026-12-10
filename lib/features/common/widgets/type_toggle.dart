import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../domain/entities/transaction.dart';

/// Two-option expense/income toggle (Phase 4 restyle).
///
/// A [SegmentedButton] cannot tint its two sides differently — its
/// one style applies to whichever segment is selected — so the
/// expense/income switch is a pair of tinted options instead: the
/// selected side uses its own semantic color (Expense tint for
/// expense, Income tint for income), never blue for both. The
/// unselected side stays quiet on the secondary surface.
class TypeToggle extends StatelessWidget {
  const TypeToggle({
    super.key,
    required this.selected,
    required this.onChanged,
    required this.expenseLabel,
    required this.incomeLabel,
  });

  final TransactionType selected;
  final ValueChanged<TransactionType> onChanged;
  final String expenseLabel;
  final String incomeLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: _TypeOption(
            label: expenseLabel,
            icon: Icons.remove_circle_outline,
            selected: selected == TransactionType.expense,
            activeColor: Theme.of(context).colorScheme.error,
            onTap: () => onChanged(TransactionType.expense),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _TypeOption(
            label: incomeLabel,
            icon: Icons.add_circle_outline,
            selected: selected == TransactionType.income,
            activeColor: AppTheme.incomeOf(context),
            onTap: () => onChanged(TransactionType.income),
          ),
        ),
      ],
    );
  }
}

class _TypeOption extends StatelessWidget {
  const _TypeOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground =
        selected ? activeColor : theme.colorScheme.onSurfaceVariant;
    return Material(
      color: selected
          ? activeColor.withValues(alpha: 0.12)
          : theme.colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 48,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(icon, color: foreground),
              const SizedBox(width: 8),
              Text(
                label,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: foreground,
                  fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
