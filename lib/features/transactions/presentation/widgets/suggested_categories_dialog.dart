import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_expense_tracker/l10n/app_localizations.dart';

import '../../../../core/utils/category_icons.dart';
import '../../../../domain/entities/category.dart';
import '../../../categories/presentation/cubit/categories_cubit.dart';
import '../../../common/widgets/app_snack_bar.dart';
import '../../../periods/presentation/widgets/period_error_text.dart';

/// A single curated category suggestion. Suggestions are never inserted
/// automatically; the user must explicitly select and confirm them.
class CategorySuggestion {
  const CategorySuggestion({
    required this.name,
    required this.icon,
    required this.color,
  });

  final String name;
  final String icon;
  final int color;
}

/// Returns the localized suggested categories for [type].
List<CategorySuggestion> suggestedCategoriesFor(
  AppLocalizations l10n,
  CategoryType type,
) {
  if (type == CategoryType.expense) {
    return <CategorySuggestion>[
      CategorySuggestion(
        name: l10n.suggestedCatFood,
        icon: 'restaurant',
        color: CategoryIcons.pickerColors[0],
      ),
      CategorySuggestion(
        name: l10n.suggestedCatTransport,
        icon: 'directions_car',
        color: CategoryIcons.pickerColors[1],
      ),
      CategorySuggestion(
        name: l10n.suggestedCatShopping,
        icon: 'shopping_bag',
        color: CategoryIcons.pickerColors[4],
      ),
      CategorySuggestion(
        name: l10n.suggestedCatGroceries,
        icon: 'local_grocery_store',
        color: CategoryIcons.pickerColors[2],
      ),
      CategorySuggestion(
        name: l10n.suggestedCatBills,
        icon: 'receipt_long',
        color: CategoryIcons.pickerColors[6],
      ),
      CategorySuggestion(
        name: l10n.suggestedCatCoffee,
        icon: 'local_cafe',
        color: CategoryIcons.pickerColors[11],
      ),
      CategorySuggestion(
        name: l10n.suggestedCatEntertainment,
        icon: 'movie',
        color: CategoryIcons.pickerColors[8],
      ),
      CategorySuggestion(
        name: l10n.suggestedCatHealth,
        icon: 'health_and_safety',
        color: CategoryIcons.pickerColors[5],
      ),
      CategorySuggestion(
        name: l10n.suggestedCatEducation,
        icon: 'school',
        color: CategoryIcons.pickerColors[7],
      ),
      CategorySuggestion(
        name: l10n.suggestedCatHousing,
        icon: 'home',
        color: CategoryIcons.pickerColors[9],
      ),
      CategorySuggestion(
        name: l10n.suggestedCatSubscriptions,
        icon: 'subscriptions',
        color: CategoryIcons.pickerColors[3],
      ),
      CategorySuggestion(
        name: l10n.suggestedCatOther,
        icon: 'more_horiz',
        color: CategoryIcons.pickerColors[10],
      ),
    ];
  }
  if (type == CategoryType.savings) {
    return <CategorySuggestion>[
      CategorySuggestion(
        name: l10n.suggestedCatMonthlySavings,
        icon: 'savings',
        color: CategoryIcons.pickerColors[0],
      ),
      CategorySuggestion(
        name: l10n.suggestedCatEmergencyFund,
        icon: 'health_and_safety',
        color: CategoryIcons.pickerColors[2],
      ),
      CategorySuggestion(
        name: l10n.suggestedCatInvestments,
        icon: 'trending_up',
        color: CategoryIcons.pickerColors[1],
      ),
      CategorySuggestion(
        name: l10n.suggestedCatTravelSavings,
        icon: 'flight',
        color: CategoryIcons.pickerColors[8],
      ),
      CategorySuggestion(
        name: l10n.suggestedCatOther,
        icon: 'more_horiz',
        color: CategoryIcons.pickerColors[9],
      ),
    ];
  }
  return <CategorySuggestion>[
    CategorySuggestion(
      name: l10n.suggestedCatSalary,
      icon: 'work',
      color: CategoryIcons.pickerColors[2],
    ),
    CategorySuggestion(
      name: l10n.suggestedCatFreelance,
      icon: 'laptop',
      color: CategoryIcons.pickerColors[0],
    ),
    CategorySuggestion(
      name: l10n.suggestedCatBonuses,
      icon: 'emoji_events',
      color: CategoryIcons.pickerColors[6],
    ),
    CategorySuggestion(
      name: l10n.suggestedCatGifts,
      icon: 'card_giftcard',
      color: CategoryIcons.pickerColors[8],
    ),
    CategorySuggestion(
      name: l10n.suggestedCatInvestment,
      icon: 'trending_up',
      color: CategoryIcons.pickerColors[3],
    ),
    CategorySuggestion(
      name: l10n.suggestedCatExtraIncome,
      icon: 'payments',
      color: CategoryIcons.pickerColors[1],
    ),
    CategorySuggestion(
      name: l10n.suggestedCatOther,
      icon: 'more_horiz',
      color: CategoryIcons.pickerColors[9],
    ),
  ];
}

/// Opens a confirmation dialog allowing the user to explicitly pick
/// suggested categories to add to the database. Existing categories are
/// marked and disabled so duplicates cannot be created.
///
/// Returns the list of newly created category IDs, or null if cancelled.
Future<List<int>?> showSuggestedCategoriesDialog(
  BuildContext context, {
  required CategoryType type,
}) => showDialog<List<int>>(
  context: context,
  builder: (BuildContext dialogContext) =>
      _SuggestedCategoriesDialog(type: type),
);

class _SuggestedCategoriesDialog extends StatefulWidget {
  const _SuggestedCategoriesDialog({required this.type});

  final CategoryType type;

  @override
  State<_SuggestedCategoriesDialog> createState() =>
      _SuggestedCategoriesDialogState();
}

class _SuggestedCategoriesDialogState
    extends State<_SuggestedCategoriesDialog> {
  final Set<String> _selectedNames = <String>{};
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final existingNames = context
        .watch<CategoriesCubit>()
        .state
        .categories
        .where((Category c) => c.type == widget.type)
        .map((Category c) => c.name.trim().toLowerCase())
        .toSet();
    final suggestions = suggestedCategoriesFor(l10n, widget.type);

    return AlertDialog(
      title: Text(l10n.transactionSuggestedTitle),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                l10n.transactionSuggestedBody,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              for (final suggestion in suggestions)
                _SuggestionTile(
                  suggestion: suggestion,
                  alreadyExists: existingNames.contains(
                    suggestion.name.trim().toLowerCase(),
                  ),
                  selected: _selectedNames.contains(suggestion.name),
                  alreadyExistsLabel: l10n.transactionSuggestedAlreadyExists,
                  onToggle: () {
                    setState(() {
                      if (_selectedNames.contains(suggestion.name)) {
                        _selectedNames.remove(suggestion.name);
                      } else {
                        _selectedNames.add(suggestion.name);
                      }
                    });
                  },
                ),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: _saving || _selectedNames.isEmpty
              ? null
              : () => _addSelected(context, suggestions, existingNames),
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.transactionSuggestedAddCount(_selectedNames.length)),
        ),
      ],
    );
  }

  Future<void> _addSelected(
    BuildContext context,
    List<CategorySuggestion> suggestions,
    Set<String> existingNames,
  ) async {
    setState(() => _saving = true);
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<CategoriesCubit>();
    final beforeIds = cubit.state.categories.map((Category c) => c.id).toSet();
    final toCreate = suggestions
        .where(
          (CategorySuggestion s) =>
              _selectedNames.contains(s.name) &&
              !existingNames.contains(s.name.trim().toLowerCase()),
        )
        .toList();

    for (final item in toCreate) {
      final ok = await cubit.addCategory(
        name: item.name,
        type: widget.type,
        icon: item.icon,
        color: item.color,
      );
      if (!ok && context.mounted) {
        final code = cubit.state.errorCode ?? 'error_generic';
        showErrorSnackBar(context, periodErrorMessage(l10n, code));
        cubit.clearError();
      }
    }

    if (!context.mounted) return;
    final createdIds = cubit.state.categories
        .where((Category c) => c.type == widget.type && !beforeIds.contains(c.id))
        .map((Category c) => c.id)
        .toList();
    Navigator.of(context).pop(createdIds);
  }
}

class _SuggestionTile extends StatelessWidget {
  const _SuggestionTile({
    required this.suggestion,
    required this.alreadyExists,
    required this.selected,
    required this.alreadyExistsLabel,
    required this.onToggle,
  });

  final CategorySuggestion suggestion;
  final bool alreadyExists;
  final bool selected;
  final String alreadyExistsLabel;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return CheckboxListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.trailing,
      secondary: CircleAvatar(
        radius: 18,
        backgroundColor: Color(suggestion.color).withValues(alpha: 0.14),
        child: Icon(
          CategoryIcons.fromName(suggestion.icon),
          size: 18,
          color: Color(suggestion.color),
        ),
      ),
      title: Text(suggestion.name),
      subtitle: alreadyExists
          ? Text(
              alreadyExistsLabel,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            )
          : null,
      value: alreadyExists || selected,
      onChanged: alreadyExists ? null : (_) => onToggle(),
    );
  }
}
