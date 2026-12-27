import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'n5_card_frame.dart';
import 'n5_settings.dart';
import 'n5_word.dart';

const _ja = Locale('ja');

/// The front of a card. "Jepang -> Arti": the word in the chosen Tulisan
/// (kana by default; a kana-only word is kana either way). "Arti -> Jepang":
/// the meaning. A tap anywhere flips (San's pick A).
class N5CardFront extends StatelessWidget {
  const N5CardFront({
    super.key,
    required this.word,
    required this.front,
    required this.direction,
    required this.onFlip,
    required this.onSpeak,
  });

  final N5Word word;
  final N5Front front;
  final N5Direction direction;
  final VoidCallback onFlip;
  final VoidCallback onSpeak;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final lang = Localizations.localeOf(context).languageCode;
    final japanese = direction == N5Direction.toMeaning;
    return GestureDetector(
      key: const ValueKey('n5-front'),
      behavior: HitTestBehavior.opaque,
      onTap: onFlip,
      child: N5CardFrame(
        topic: word.topic.label(l),
        onSpeak: japanese ? onSpeak : null,
        hint: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 6,
          children: [
            Icon(
              LucideIcons.rotateCcw,
              size: 14,
              color: colors.onSurfaceVariant,
            ),
            Flexible(
              child: Text(
                l.n5TapToFlip,
                style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
              ),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: japanese
              ? FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    front == N5Front.kanji ? word.word : word.kana,
                    key: const ValueKey('n5-front-text'),
                    locale: _ja,
                    style: TextStyle(
                      color: colors.onSurface,
                      fontSize: 60,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l.n5LabelMeaning.toUpperCase(),
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      word.meaning(lang),
                      key: const ValueKey('n5-front-text'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: colors.primary,
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
