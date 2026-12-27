import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'n5_word.dart';

/// The example sentence on a card's back (from the JTC list): "CONTOH",
/// the Japanese sentence (long ones wrap, ①② parts on their own lines)
/// with a small speaker that reads it, and below it, muted, the Indonesian
/// translation when the app is in Indonesian. English mode shows the
/// Japanese only (the lists have no English translations).
class N5Example extends StatelessWidget {
  const N5Example({super.key, required this.word, required this.onSpeak});

  final N5Word word;
  final VoidCallback onSpeak;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final lang = Localizations.localeOf(context).languageCode;
    final translation = lang == 'en' ? null : word.exampleId;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l.n5LabelExample.toUpperCase(),
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  word.example!,
                  key: const ValueKey('n5-example'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 17,
                    height: 1.4,
                  ),
                ),
              ),
              SizedBox.square(
                dimension: 40,
                child: IconButton(
                  key: const ValueKey('n5-example-speak'),
                  onPressed: onSpeak,
                  tooltip: l.n5SpeakExample,
                  color: colors.primary,
                  icon: const Icon(LucideIcons.volume2, size: 18),
                ),
              ),
            ],
          ),
          if (translation != null && translation.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2, right: 40),
              child: Text(
                translation,
                key: const ValueKey('n5-example-id'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 14,
                  height: 1.35,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
