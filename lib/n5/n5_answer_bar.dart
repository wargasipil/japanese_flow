import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// Under the back of a card: Belum (outline, red x) and Hafal (the solid
/// button), and when each brings the card back.
class N5AnswerBar extends StatelessWidget {
  const N5AnswerBar({super.key, required this.days, required this.onAnswer});

  /// Days until the card comes back after Hafal.
  final int days;
  final void Function({required bool known}) onAnswer;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          spacing: 10,
          children: [
            Expanded(
              child: OutlinedButton.icon(
                key: const ValueKey('n5-not-yet'),
                onPressed: () => onAnswer(known: false),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  foregroundColor: colors.error,
                  side: BorderSide(color: colors.outlineVariant),
                  shape: shape,
                ),
                icon: const Icon(LucideIcons.x, size: 18),
                label: Text(
                  l.n5NotYet,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
            Expanded(
              child: FilledButton.icon(
                key: const ValueKey('n5-known'),
                onPressed: () => onAnswer(known: true),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  shape: shape,
                ),
                icon: const Icon(LucideIcons.check, size: 18),
                label: Text(
                  l.n5Known,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          l.n5AnswerHint(days),
          textAlign: TextAlign.center,
          style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12),
        ),
      ],
    );
  }
}
