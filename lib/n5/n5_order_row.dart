import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'n5_order_sheet.dart';
import 'n5_order_texts.dart';
import 'n5_settings.dart';

/// The Urutan row of the Kartu card (mockup jf_n5_order_1): a line above,
/// "Urutan" on the left, the current order on the right in brand color
/// with its icon and a chevron. A tap opens the order sheet.
class N5OrderRow extends StatelessWidget {
  const N5OrderRow({super.key, required this.settings});

  final N5Settings settings;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final order = settings.order;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Divider(height: 1, thickness: 1, color: colors.outlineVariant),
        InkWell(
          key: const ValueKey('n5-order'),
          onTap: () => showN5OrderSheet(context, settings: settings),
          borderRadius: BorderRadius.circular(8),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(
              spacing: 12,
              children: [
                Text(
                  l.n5Order,
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    spacing: 6,
                    children: [
                      Icon(order.icon, size: 16, color: colors.primary),
                      Flexible(
                        child: Text(
                          order.label(l),
                          key: const ValueKey('n5-order-value'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colors.primary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Icon(
                        LucideIcons.chevronRight,
                        size: 16,
                        color: colors.primary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
