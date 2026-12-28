import '../app_shell.dart';
import '../kana.dart';
import '../n5/n5_letters.dart';
import '../n5/n5_word.dart';
import 'mirip_groups.dart';

/// One card of the writing sheet's Mirip tab: a group that holds the
/// letter, and its label when it is not the group's kinds.
typedef MiripSheetEntry = ({MiripGroup group, AppText? label});

final _cache = <String, List<MiripSheetEntry>>{};

/// The look-alike cards for [letter] in the writing sheet (1.4.1): a kanji's
/// groups from `miripKanji`; a kana's groups from its script's Mirip tab,
/// plus its dakuten-vs-handakuten pair, its big/small pair and its
/// look-alike in the other script. Built once per letter (the cards keep
/// their animation state by group identity).
List<MiripSheetEntry> miripSheetEntries(String letter) =>
    _cache[letter] ??= isKanjiChar(letter)
    ? [
        for (final group in miripKanji)
          if (group.kana.any((k) => k.kana == letter))
            (group: group, label: null),
      ]
    : _kana(letter);

/// The other letters [entries] show (the number on the Mirip tab).
Set<String> miripSheetOthers(String letter, List<MiripSheetEntry> entries) => {
  for (final e in entries)
    for (final k in e.group.kana)
      if (k.kana != letter) k.kana,
};

List<MiripSheetEntry> _kana(String letter) {
  if (letter.length != 1 || romajiOf(letter) == null && !isSmallKana(letter)) {
    return const [];
  }
  final katakana = isKatakanaChar(letter);
  final script = miripOf(katakana: katakana);
  final entries = <MiripSheetEntry>[
    for (final group in script.groups)
      if (group.kana.any((k) => k.kana == letter)) (group: group, label: null),
  ];

  // Dakuten vs handakuten: the column of the letter (ば over ぱ).
  final rows = [
    for (final row in script.marks.rows) row.whereType<MiripKana>().toList(),
  ];
  for (var i = 0; i < rows.first.length; i++) {
    final column = [
      for (final row in rows)
        if (i < row.length) row[i],
    ];
    if (column.any((k) => k.kana == letter)) {
      entries.add((
        group: MiripGroup(
          kinds: const [MiripKind.sameBody],
          rows: [column],
          tips: [script.marks.tips.first],
        ),
        label: (l) => l.miripMarks,
      ));
    }
  }

  // Big and small (や / ゃ).
  for (final (big, small) in script.small) {
    if (letter == big || letter == small) {
      final example = script.smallExample;
      entries.add((
        group: MiripGroup(
          kinds: const [MiripKind.sameBody],
          rows: [
            [MiripKana(big), MiripKana(small)],
          ],
          tips: [
            (l) => l.miripSmallTip(example.pair, example.word, example.romaji),
          ],
        ),
        label: (l) => l.miripSize,
      ));
    }
  }

  // The look-alike in the other script (か / カ).
  for (final (mine, other) in script.cross) {
    if (letter == mine) {
      final hiragana = katakana ? other : mine;
      final kata = katakana ? mine : other;
      final romaji = romajiOf(mine) ?? '';
      entries.add((
        group: MiripGroup(
          kinds: const [MiripKind.sameBody],
          rows: [
            [MiripKana(mine), MiripKana(other)],
          ],
          tips: [(l) => l.miripCrossTip(hiragana, kata, romaji)],
        ),
        label: (l) => katakana ? l.miripLikeHiragana : l.miripLikeKatakana,
      ));
    }
  }
  return entries;
}
