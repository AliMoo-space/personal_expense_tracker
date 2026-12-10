import 'package:material_ui/material_ui.dart';

/// Shows an error [SnackBar] in the Expense token: error background
/// with on-error text. Success and info snackbars keep the default
/// themed SnackBar; only error paths use this helper.
void showErrorSnackBar(BuildContext context, String message) {
  final scheme = Theme.of(context).colorScheme;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      backgroundColor: scheme.error,
      content: Text(message, style: TextStyle(color: scheme.onError)),
    ),
  );
}
