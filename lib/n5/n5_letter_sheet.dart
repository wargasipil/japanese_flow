import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../kana_sheet/stroke_player.dart';
import '../kana_sheet/trace_pad.dart';
import '../l10n/app_localizations.dart';
import '../strokes/kana_strokes.dart';
import 'char_strokes.dart';
import 'n5_letter_mirip.dart';
import 'n5_letter_mirip_label.dart';
import 'n5_letter_row.dart';
import 'n5_letters.dart';
import 'n5_word.dart';

const _ja = Locale('ja');

/// Opens the writing sheet for one letter of [word] (San's pick A + b): the
/// kana sheet's Cara menulis / Coba tulis, with the word's letters on top to
/// jump between them, and Mirip (1.4.1): the letters that look like it.
/// Kanji show their stroke count and the word. Without a [word] (a letter
/// tapped in the Mirip tab) the sheet is that letter alone.
Future<void> showLetterSheet(
  BuildContext context, {
  required N5Word? word,
  required String letter,
  N5LetterTab tab = N5LetterTab.write,
  bool ticking = true,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (context) =>
      N5LetterSheet(word: word, letter: letter, tab: tab, ticking: ticking),
);

/// The writing sheet's tabs: the kana sheet's two, then Mirip.
enum N5LetterTab { write, trace, mirip }

class N5LetterSheet extends StatefulWidget {
  const N5LetterSheet({
    super.key,
    required this.word,
    required this.letter,
    this.tab = N5LetterTab.write,
    this.ticking = true,
  });

  /// The card's word; null for a letter opened from the Mirip tab.
  final N5Word? word;
  final String letter;
  final N5LetterTab tab;

  /// False holds the animation still (previews).
  final bool ticking;

  @override
  State<N5LetterSheet> createState() => _N5LetterSheetState();
}

class _N5LetterSheetState extends State<N5LetterSheet> {
  late final List<String> _letters = switch (widget.word) {
    final word? => lettersOf(word),
    null => [widget.letter],
  };
  late String _letter = widget.letter;
  late N5LetterTab _tab = widget.tab;

  /// Another letter's own sheet, on top of this one (Mirip tab).
  void _openOther(String letter) => showLetterSheet(
    context,
    word: null,
    letter: letter,
    ticking: widget.ticking,
  );
  late final Future<KanaStrokes> _strokes = CharStrokes.load(
    DefaultAssetBundle.of(context),
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final kanji = isKanjiChar(_letter);
    final sound = kanaSound(_letter) ?? '';
    final title = kanji
        ? l.n5KanjiTitle
        : isSmallKana(_letter)
        ? l.n5SmallKana(sound)
        : sound;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: FutureBuilder(
          future: _strokes,
          builder: (context, snapshot) {
            final strokes = snapshot.data;
            final drawing = strokes != null && strokes.has(_letter)
                ? strokes.drawing(_letter)
                : null;
            final count = drawing?.length ?? 0;
            final script = isKatakanaChar(_letter)
                ? l.navKatakana
                : l.navHiragana;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  spacing: 12,
                  children: [
                    Text(
                      _letter,
                      key: const ValueKey('letter-sheet-char'),
                      locale: _ja,
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 34,
                        height: 1.1,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              color: colors.onSurface,
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (drawing != null)
                            Text(
                              !kanji
                                  ? l.kanaStrokeInfo(script, count)
                                  : widget.word == null
                                  ? l.n5LetterStrokes(count)
                                  : l.n5KanjiInfo(count, widget.word!.word),
                              locale: kanji ? _ja : null,
                              style: TextStyle(
                                color: colors.onSurfaceVariant,
                                fontSize: 13,
                              ),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      tooltip: l.closeTooltip,
                      icon: const Icon(LucideIcons.x, size: 20),
                      color: colors.onSurfaceVariant,
                    ),
                  ],
                ),
                if (widget.word != null) ...[
                  const SizedBox(height: 12),
                  N5LetterRow(
                    letters: _letters,
                    selected: _letter,
                    onSelected: (c) => setState(() => _letter = c),
                  ),
                ],
                const SizedBox(height: 12),
                SegmentedButton<N5LetterTab>(
                  expandedInsets: EdgeInsets.zero,
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: N5LetterTab.write,
                      label: Text(l.kanaTabWrite),
                    ),
                    ButtonSegment(
                      value: N5LetterTab.trace,
                      label: Text(l.kanaTabTrace),
                    ),
                    ButtonSegment(
                      value: N5LetterTab.mirip,
                      label: N5LetterMiripLabel(letter: _letter),
                    ),
                  ],
                  selected: {_tab},
                  onSelectionChanged: (tabs) =>
                      setState(() => _tab = tabs.single),
                ),
                const SizedBox(height: 12),
                if (strokes == null)
                  const AspectRatio(
                    aspectRatio: 1,
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_tab == N5LetterTab.mirip)
                  N5LetterMirip(
                    key: ValueKey('letter-mirip-tab-$_letter'),
                    letter: _letter,
                    strokes: strokes,
                    onLetter: _openOther,
                    ticking: widget.ticking,
                  )
                else if (drawing == null)
                  const AspectRatio(
                    aspectRatio: 1,
                    child: Center(child: CircularProgressIndicator()),
                  )
                else
                  switch (_tab) {
                    // Keyed by the letter: a new letter starts afresh.
                    N5LetterTab.trace => TracePad(
                      key: ValueKey('trace-$_letter'),
                      drawing: drawing,
                    ),
                    _ => StrokePlayer(
                      key: ValueKey('write-$_letter'),
                      drawing: drawing,
                      ticking: widget.ticking,
                    ),
                  },
              ],
            );
          },
        ),
      ),
    );
  }
}
