import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// The "⋯" button at the top right of the progress card: a menu with one
/// item, "Atur ulang progres…" in the danger color (mockup jf_n5_reset_1).
class N5ProgressMenu extends StatelessWidget {
  const N5ProgressMenu({super.key, required this.onReset});

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return PopupMenuButton<int>(
      key: const ValueKey('n5-progress-menu'),
      tooltip: l.n5MoreActions,
      position: PopupMenuPosition.under,
      color: colors.surface,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      style: IconButton.styleFrom(
        fixedSize: const Size(40, 40),
        minimumSize: const Size(40, 40),
        padding: EdgeInsets.zero,
      ),
      icon: Icon(
        LucideIcons.ellipsis,
        size: 20,
        color: colors.onSurfaceVariant,
      ),
      onSelected: (_) => onReset(),
      itemBuilder: (context) => [
        PopupMenuItem<int>(
          key: const ValueKey('n5-reset-item'),
          value: 0,
          child: Row(
            children: [
              Icon(LucideIcons.rotateCcw, size: 18, color: colors.error),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  l.n5ResetMenu,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: colors.error, fontSize: 14),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
