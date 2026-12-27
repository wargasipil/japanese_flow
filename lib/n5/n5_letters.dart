import '../kana.dart';
import 'n5_word.dart';

/// Small kana and their big sound (っ = small tsu).
const _small = {
  'っ': 'tsu', 'ゃ': 'ya', 'ゅ': 'yu', 'ょ': 'yo', 'ぁ': 'a', 'ぃ': 'i', //
  'ぅ': 'u', 'ぇ': 'e', 'ぉ': 'o', 'ゎ': 'wa',
};

/// Whether [char] is hiragana or katakana (not ー).
bool isKanaChar(String char) {
  final c = char.codeUnitAt(0);
  return (c >= 0x3041 && c <= 0x3096) || (c >= 0x30A1 && c <= 0x30FA);
}

bool isKatakanaChar(String char) {
  final c = char.codeUnitAt(0);
  return c >= 0x30A1 && c <= 0x30FA;
}

/// Letters with a writing sheet: kana and kanji. The long-vowel mark ー is
/// not a letter.
bool isWritable(String char) => isKanaChar(char) || isKanjiChar(char);

String _hira(String char) => isKatakanaChar(char)
    ? String.fromCharCode(char.codeUnitAt(0) - 0x60)
    : char;

/// The sound of one kana ("ga"); for a small kana its big sound, see
/// [isSmallKana].
String? kanaSound(String char) => romajiOf(char) ?? _small[_hira(char)];

bool isSmallKana(String char) => _small.containsKey(_hira(char));

/// The letter row of the writing sheet: the word's kanji, then its kana,
/// each letter once, in order (学校がっこう -> 学 校 が っ こ う).
List<String> lettersOf(N5Word word) {
  final seen = <String>{};
  return [
    if (!word.kanaOnly)
      for (final c in word.word.split(''))
        if (isKanjiChar(c) && seen.add(c)) c,
    for (final c in word.kana.split(''))
      if (isWritable(c) && seen.add(c)) c,
  ];
}
