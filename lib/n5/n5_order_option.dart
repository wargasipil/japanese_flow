import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'n5_order_texts.dart';
import 'n5_progress.dart';

/// One choice of the order sheet: a radio, the name (+ "Bawaan" on the
/// default) and one line on what it does. The chosen one sits on the soft
/// brand background with a brand border. Lives inside a
/// `RadioGroup<N5Order>`.
class N5OrderOption extends StatelessWidget {
  const N5OrderOption({
    super.key,
    required this.order,
    required this.selected,
    required this.isDefault,
    required this.onTap,
  });

  final N5Order order;
  final bool selected;
  final bool isDefault;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Material(
        color: selected ? colors.primaryContainer : colors.surface,
        shape: RoundedRectangleBorder(
          side: BorderSide(
            color: selected ? colors.primary : colors.outlineVariant,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey('n5-order-${order.name}'),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 12, 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Radio<N5Order>(
                  value: order,
                  activeColor: colors.primary,
                  visualDensity: VisualDensity.compact,
                ),
                const SizedBox(width: 2),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              order.label(l),
                              style: TextStyle(
                                color: colors.onSurface,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (isDefault)
                              Container(
                                key: const ValueKey('n5-order-default'),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  border: Border.all(color: colors.primary),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  l.n5OrderDefault,
                                  style: TextStyle(
                                    color: colors.primary,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          order.hint(l),
                          style: TextStyle(
                            color: colors.onSurfaceVariant,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
