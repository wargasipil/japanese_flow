import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// A line under a Mirip card's drawing; [first] puts a light bulb before it
/// (the lines after it line up with the first's text).
class MiripTip extends StatelessWidget {
  const MiripTip(this.text, {super.key, this.first = true});

  final String text;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: first
              ? Icon(LucideIcons.lightbulb, size: 14, color: muted)
              : const SizedBox(width: 14),
        ),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: muted, fontSize: 13, height: 18 / 13),
          ),
        ),
      ],
    );
  }
}
