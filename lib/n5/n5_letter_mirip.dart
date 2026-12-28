import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../kana.dart';
import '../l10n/app_localizations.dart';
import '../mirip/mirip_card.dart';
import '../mirip/mirip_kanji_info.dart';
import '../mirip/mirip_sheet.dart';
import '../strokes/kana_strokes.dart';
import 'n5_letters.dart';
import 'n5_word.dart';

const _ja = Locale('ja');

/// The writing sheet's 3rd tab, Mirip (mockup jf_write_mirip_1): one card
/// per look-alike group of [letter] ([miripSheetEntries]), drawn with the
/// differing strokes in the accent and [letter] marked "ini". A tap on a
/// card plays it; a tap on another letter opens that letter's sheet
/// ([onLetter]). No look-alike: a short empty state.
class N5LetterMirip extends StatelessWidget {
  const N5LetterMirip({
    super.key,
    required this.letter,
    required this.strokes,
    required this.onLetter,
    this.ticking = true,
  });

  final String letter;
  final KanaStrokes strokes;
  final ValueChanged<String> onLetter;

  /// False holds the cards still (previews).
  final bool ticking;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final entries = miripSheetEntries(letter);
    if (entries.isEmpty) {
      return Padding(
        key: const ValueKey('letter-mirip-none'),
        padding: const EdgeInsets.fromLTRB(16, 40, 16, 40),
        child: Column(
          children: [
            Icon(LucideIcons.check, size: 32, color: colors.onSurfaceVariant),
            const SizedBox(height: 16),
            Text.rich(
              TextSpan(
                children: [
                  for (final (i, part)
                      in l
                          .miripSheetNone('\u0000')
                          .split('\u0000')
                          .indexed) ...[
                    if (i > 0) TextSpan(text: letter, locale: _ja),
                    TextSpan(text: part),
                  ],
                ],
              ),
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant, fontSize: 15),
            ),
            const SizedBox(height: 8),
            Text(
              l.miripSheetNoneHint,
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12.5),
            ),
          ],
        ),
      );
    }
    final lang = Localizations.localeOf(context).languageCode;
    String caption(String kana) =>
        miripKanjiInfo[kana]?.caption(lang) ??
        romajiOf(kana) ??
        (isSmallKana(kana) ? l.miripSmall : '');
    final kanji = isKanjiChar(letter);
    return Column(
      key: const ValueKey('letter-mirip'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, entry) in entries.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: MiripCard(
              key: ValueKey('letter-mirip-$letter-$i'),
              group: entry.group,
              strokes: strokes,
              katakana: isKatakanaChar(letter),
              size: kanji ? 64 : 56,
              ticking: ticking,
              label: entry.label?.call(l),
              current: letter,
              caption: caption,
              onKana: onLetter,
            ),
          ),
      ],
    );
  }
}
