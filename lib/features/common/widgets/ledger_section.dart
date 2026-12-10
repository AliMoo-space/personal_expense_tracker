import 'package:material_ui/material_ui.dart';

/// A ledger section: sentence-case title in Primary, content,
/// hairline below.
///
/// The shared building block of the frontend-design direction:
/// sections are separated by hairlines and spacing, not by identical
/// rounded cards. Titles are sentence case, never all-caps; the
/// optional [trailing] is for one action (e.g. "view all").
class LedgerSection extends StatelessWidget {
  const LedgerSection({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
  });

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
        const SizedBox(height: 12),
        child,
        const SizedBox(height: 16),
        const Divider(height: 1),
      ],
    );
  }
}
