import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';

/// One step of the home page's learning path. A step without [onTap] is not
/// built yet: it is dimmed and says "Coming soon".
class HomePathStep extends StatelessWidget {
  const HomePathStep({
    super.key,
    required this.step,
    required this.icon,
    required this.title,
    required this.text,
    this.onTap,
  });

  final int step;

  /// Takes its size and color from the [IconTheme], like [Icon] does.
  final Widget icon;
  final String title;
  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final ready = onTap != null;
    final accent = ready ? colors.primary : colors.onSurfaceVariant;
    return Opacity(
      opacity: ready ? 1 : 0.6,
      child: ListTile(
        onTap: onTap,
        enabled: ready,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: ready ? colors.primaryContainer : colors.outlineVariant,
            borderRadius: BorderRadius.circular(8),
          ),
          child: IconTheme.merge(
            data: IconThemeData(size: 20, color: accent),
            child: icon,
          ),
        ),
        title: Text(
          '$step. $title',
          style: TextStyle(
            color: colors.onSurface,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          ready ? text : '$text\n${l.comingSoon}',
          style: TextStyle(color: colors.onSurfaceVariant, height: 1.4),
        ),
        trailing: ready
            ? Icon(
                LucideIcons.chevronRight,
                size: 18,
                color: colors.onSurfaceVariant,
              )
            : null,
      ),
    );
  }
}
