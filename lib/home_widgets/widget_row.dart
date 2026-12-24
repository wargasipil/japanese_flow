import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'home_widget_kind.dart';

/// One widget in Pengaturan > Widget di beranda: a sample, the name and size, what it does,
/// how many are on the home screen, and "Tambah ke beranda".
class WidgetRow extends StatelessWidget {
  const WidgetRow({
    super.key,
    required this.kind,
    required this.installed,
    required this.onAdd,
  });

  final HomeWidgetKind kind;
  final int installed;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final muted = TextStyle(color: colors.onSurfaceVariant, fontSize: 13);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              kind.sample,
              locale: const Locale('ja'),
              maxLines: 1,
              style: TextStyle(
                color: colors.onPrimaryContainer,
                fontSize: kind.sample.length > 1 ? 18 : 26,
                height: 1,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text.rich(
                  TextSpan(
                    text: kind.title(l),
                    children: [
                      TextSpan(
                        text: '  ${kind.size(l)}',
                        style: muted.copyWith(fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                  style: TextStyle(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(kind.description(l), style: muted),
                Text(
                  l.widgetInstalled(installed),
                  key: ValueKey('widget-installed-${kind.name}'),
                  style: muted.copyWith(fontSize: 12),
                ),
                const SizedBox(height: 6),
                OutlinedButton.icon(
                  key: ValueKey('widget-add-${kind.name}'),
                  onPressed: onAdd,
                  icon: const Icon(LucideIcons.plus, size: 18),
                  label: Text(l.widgetAdd),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colors.onSurface,
                    side: BorderSide(color: colors.outlineVariant),
                    visualDensity: VisualDensity.compact,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
