import 'package:material_ui/material_ui.dart';

/// A small all-caps heading above a group: the menu's groups and the
/// sections of Pengaturan.
class SectionHeading extends StatelessWidget {
  const SectionHeading(
    this.label, {
    super.key,
    this.padding = const EdgeInsets.fromLTRB(16, 12, 16, 4),
  });

  final String label;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Padding(
        padding: padding,
        child: Text(
          label.toUpperCase(),
          semanticsLabel: label,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }
}
