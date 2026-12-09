import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_expense_tracker/l10n/app_localizations.dart';

import '../../../../core/utils/category_icons.dart';
import '../../../../domain/entities/category.dart';
import '../../../periods/presentation/widgets/period_error_text.dart';
import '../cubit/categories_cubit.dart';

/// Dialog to add or edit a category: name, icon and color. The type
/// is fixed by the caller (income or expense) and never changes for an
/// existing category. Returns true when the category was saved.
Future<bool?> showCategoryFormDialog(
  BuildContext context, {
  required CategoryType type,
  Category? existing,
}) => showDialog<bool>(
  context: context,
  builder: (BuildContext dialogContext) => _CategoryFormDialog(
    type: type,
    existing: existing,
  ),
);

class _CategoryFormDialog extends StatefulWidget {
  const _CategoryFormDialog({required this.type, this.existing});

  final CategoryType type;
  final Category? existing;

  @override
  State<_CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _CategoryFormDialogState extends State<_CategoryFormDialog> {
  final _nameController = TextEditingController();
  late String _icon;
  late int _color;

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.existing?.name ?? '';
    _icon = widget.existing?.icon ?? 'more_horiz';
    _color = widget.existing?.color ?? CategoryIcons.pickerColors.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<CategoriesCubit>();
    final isEdit = widget.existing != null;
    return AlertDialog(
      title: Text(isEdit ? l10n.categoriesEditTitle : l10n.categoriesAddTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: l10n.categoriesName,
                border: const OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.done,
              autofocus: true,
            ),
            const SizedBox(height: 16),
            Text(l10n.categoriesIcon),
            const SizedBox(height: 8),
            SizedBox(
              width: double.maxFinite,
              child: Wrap(
                spacing: 4,
                runSpacing: 4,
                children: <Widget>[
                  for (final iconName in CategoryIcons.pickerIcons)
                    IconButton(
                      onPressed: () => setState(() => _icon = iconName),
                      icon: Icon(CategoryIcons.fromName(iconName)),
                      color: _icon == iconName
                          ? Theme.of(context).colorScheme.primary
                          : null,
                      style: IconButton.styleFrom(
                        backgroundColor: _icon == iconName
                            ? Theme.of(
                                context,
                              ).colorScheme.primaryContainer
                            : null,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(l10n.categoriesColor),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final colorValue in CategoryIcons.pickerColors)
                  GestureDetector(
                    onTap: () => setState(() => _color = colorValue),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Color(colorValue),
                        shape: BoxShape.circle,
                        border: _color == colorValue
                            ? Border.all(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurface,
                                width: 2,
                              )
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () async {
            final name = _nameController.text.trim();
            if (name.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    periodErrorMessage(l10n, 'category_name_required'),
                  ),
                ),
              );
              return;
            }
            final ok = isEdit
                ? await cubit.updateCategory(
                    id: widget.existing!.id,
                    name: name,
                    icon: _icon,
                    color: _color,
                  )
                : await cubit.addCategory(
                    name: name,
                    type: widget.type,
                    icon: _icon,
                    color: _color,
                  );
            if (!context.mounted) return;
            if (ok) {
              Navigator.of(context).pop(true);
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    periodErrorMessage(
                      l10n,
                      context.read<CategoriesCubit>().state.errorCode ??
                          'error_generic',
                    ),
                  ),
                ),
              );
            }
          },
          child: Text(l10n.commonSave),
        ),
      ],
    );
  }
}
