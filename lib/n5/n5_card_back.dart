import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'n5_card_frame.dart';
import 'n5_example.dart';
import 'n5_letters.dart';
import 'n5_tap_line.dart';
import 'n5_word.dart';

/// The back of a card: the kanji (tappable kanji), the kana line (every
/// letter tappable, big enough for a finger) with romaji and other readings
/// ("juga: し"), the hint "Ketuk huruf untuk cara menulis", the meaning in
/// the app's language, and the example sentence ([N5Example]). A word
/// normally written in kana says "Biasa ditulis kana" instead of the kanji.
class N5CardBack extends StatelessWidget {
  const N5CardBack({
    super.key,
    required this.word,
    required this.onLetter,
    required this.onSpeak,
    required this.onSpeakExample,
  });

  final N5Word word;
  final ValueChanged<String> onLetter;
  final VoidCallback onSpeak;

  /// Reads the example sentence aloud.
  final VoidCallback onSpeakExample;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final lang = Localizations.localeOf(context).languageCode;
    final divider = Divider(
      height: 1,
      indent: 48,
      endIndent: 48,
      color: colors.outlineVariant,
    );
    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          color: colors.onSurfaceVariant,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.4,
        ),
      ),
    );
    final romaji = Text(
      word.romaji,
      key: const ValueKey('n5-romaji'),
      style: TextStyle(color: colors.onSurfaceVariant, fontSize: 17),
    );
    return N5CardFrame(
      key: const ValueKey('n5-back'),
      topic: word.topic.label(l),
      onSpeak: onSpeak,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (word.kanaOnly) ...[
              label(l.n5LabelKanaUsual),
              N5TapLine(
                key: const ValueKey('n5-kana-line'),
                text: word.kana,
                fontSize: 44,
                canTap: isWritable,
                onTap: onLetter,
              ),
              label(l.n5LabelRomaji),
              romaji,
            ] else ...[
              label(l.n5LabelKanji),
              N5TapLine(
                key: const ValueKey('n5-kanji-line'),
                text: word.word,
                fontSize: 48,
                canTap: isKanjiChar,
                onTap: onLetter,
                idPrefix: 'n5-kanji',
              ),
              const SizedBox(height: 6),
              label(l.n5LabelKanaRomaji),
              N5TapLine(
                key: const ValueKey('n5-kana-line'),
                text: word.kana,
                fontSize: 32,
                canTap: isWritable,
                onTap: onLetter,
                fontWeight: FontWeight.w500,
              ),
              romaji,
            ],
            if (word.also case final also?)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  l.n5AlsoRead(also),
                  key: const ValueKey('n5-also'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 14,
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 6,
              children: [
                Icon(LucideIcons.pencil, size: 14, color: colors.primary),
                Flexible(
                  child: Text(
                    l.n5TapLetters,
                    style: TextStyle(
                      color: colors.primary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: divider,
            ),
            label(l.n5LabelMeaning),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                word.meaning(lang),
                key: const ValueKey('n5-meaning'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colors.primary,
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (word.example != null) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: divider,
              ),
              N5Example(word: word, onSpeak: onSpeakExample),
            ],
          ],
        ),
      ),
    );
  }
}
