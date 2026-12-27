import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// The card of a study session: the topic tag top left, the speaker top
/// right (when given), the side's content in the middle, an optional hint
/// at the bottom.
class N5CardFrame extends StatelessWidget {
  const N5CardFrame({
    super.key,
    required this.topic,
    required this.child,
    this.onSpeak,
    this.hint,
  });

  final String topic;
  final Widget child;

  /// Reads the word aloud; null hides the speaker (it would tell the
  /// answer on the front of "Arti -> Jepang").
  final VoidCallback? onSpeak;
  final Widget? hint;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
        child: Column(
          children: [
            Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.outlineVariant,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    child: Text(
                      topic,
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                SizedBox.square(
                  dimension: 44,
                  child: onSpeak == null
                      ? null
                      : IconButton(
                          key: const ValueKey('n5-speak'),
                          onPressed: onSpeak,
                          tooltip: l.n5Speak,
                          style: IconButton.styleFrom(
                            backgroundColor: colors.primaryContainer,
                            foregroundColor: colors.primary,
                          ),
                          icon: const Icon(LucideIcons.volume2, size: 20),
                        ),
                ),
              ],
            ),
            Expanded(child: Center(child: child)),
            ?hint,
          ],
        ),
      ),
    );
  }
}
