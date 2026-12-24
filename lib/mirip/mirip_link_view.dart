import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'mirip_groups.dart';

/// The link between two kana of a Mirip card: an arrow (or a turn or mirror
/// icon) with its short word ("+ coret"), in the accent color, centred on
/// a drawing [height] high.
class MiripLinkView extends StatelessWidget {
  const MiripLinkView({super.key, required this.link, required this.height});

  final MiripLink link;
  final double height;

  /// The icon of [link]: mirror, turn, or an arrow towards the added part.
  static IconData iconOf(MiripLink link) => switch (link) {
    // This font draws flip-vertical-2 as the left|right mirror (the mockup's
    // flip-horizontal-2 icon).
    MiripLink(flip: true, angle: 0) => LucideIcons.flipVertical2,
    MiripLink(turns: true) => LucideIcons.rotateCw,
    MiripLink(left: true) => LucideIcons.arrowLeft,
    _ => LucideIcons.arrowRight,
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final accent = Theme.of(context).colorScheme.primary;
    final icon = iconOf(link);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: SizedBox(
        height: height,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: accent),
            Text(
              l.miripPart(link.part),
              style: TextStyle(
                color: accent,
                fontSize: 10,
                height: 1.2,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
