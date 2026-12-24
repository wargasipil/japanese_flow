/// One of the three tables of a kana page. The characters are hiragana; use
/// [toKatakana] for the katakana of the same sound.
enum KanaTable {
  basic(
    ['a', 'i', 'u', 'e', 'o'],
    [
      KanaRow('', 'あ い う え お', 'a i u e o'),
      KanaRow('k', 'か き く け こ', 'ka ki ku ke ko'),
      KanaRow('s', 'さ し す せ そ', 'sa shi su se so'),
      KanaRow('t', 'た ち つ て と', 'ta chi tsu te to'),
      KanaRow('n', 'な に ぬ ね の', 'na ni nu ne no'),
      KanaRow('h', 'は ひ ふ へ ほ', 'ha hi fu he ho'),
      KanaRow('m', 'ま み む め も', 'ma mi mu me mo'),
      KanaRow('y', 'や - ゆ - よ', 'ya - yu - yo'),
      KanaRow('r', 'ら り る れ ろ', 'ra ri ru re ro'),
      KanaRow('w', 'わ - - - を', 'wa - - - wo'),
      KanaRow('', 'ん - - - -', 'n - - - -'),
    ],
  ),
  dakuten(
    ['a', 'i', 'u', 'e', 'o'],
    [
      KanaRow('g', 'が ぎ ぐ げ ご', 'ga gi gu ge go'),
      KanaRow('z', 'ざ じ ず ぜ ぞ', 'za ji zu ze zo'),
      KanaRow('d', 'だ ぢ づ で ど', 'da ji zu de do'),
      KanaRow('b', 'ば び ぶ べ ぼ', 'ba bi bu be bo'),
      KanaRow('p', 'ぱ ぴ ぷ ぺ ぽ', 'pa pi pu pe po'),
    ],
  ),
  combined(
    ['ya', 'yu', 'yo'],
    [
      KanaRow('k', 'きゃ きゅ きょ', 'kya kyu kyo'),
      KanaRow('s', 'しゃ しゅ しょ', 'sha shu sho'),
      KanaRow('t', 'ちゃ ちゅ ちょ', 'cha chu cho'),
      KanaRow('n', 'にゃ にゅ にょ', 'nya nyu nyo'),
      KanaRow('h', 'ひゃ ひゅ ひょ', 'hya hyu hyo'),
      KanaRow('m', 'みゃ みゅ みょ', 'mya myu myo'),
      KanaRow('r', 'りゃ りゅ りょ', 'rya ryu ryo'),
      KanaRow('g', 'ぎゃ ぎゅ ぎょ', 'gya gyu gyo'),
      KanaRow('z', 'じゃ じゅ じょ', 'ja ju jo'),
      KanaRow('b', 'びゃ びゅ びょ', 'bya byu byo'),
      KanaRow('p', 'ぴゃ ぴゅ ぴょ', 'pya pyu pyo'),
    ],
  );

  const KanaTable(this.columns, this.rows);

  final List<String> columns;
  final List<KanaRow> rows;
}

class KanaRow {
  const KanaRow(this.label, this._kana, this._romaji);

  final String label;
  final String _kana;
  final String _romaji;

  /// The row's cells in column order; null where no such kana exists.
  List<({String kana, String romaji})?> get cells {
    final kana = _kana.split(' ');
    final romaji = _romaji.split(' ');
    return [
      for (final (i, k) in kana.indexed)
        k == '-' ? null : (kana: k, romaji: romaji[i]),
    ];
  }
}

/// In Unicode every katakana sits 0x60 after its hiragana.
String toKatakana(String hiragana) =>
    String.fromCharCodes(hiragana.codeUnits.map((c) => c + 0x60));

/// The romaji of a hiragana or katakana of the tables; null for any other
/// text (small kana).
String? romajiOf(String kana) =>
    _romaji[String.fromCharCodes(
      kana.codeUnits.map((c) => c >= 0x30A1 && c <= 0x30F6 ? c - 0x60 : c),
    )];

final _romaji = {
  for (final table in KanaTable.values)
    for (final row in table.rows)
      for (final cell in row.cells)
        if (cell != null) cell.kana: cell.romaji,
};
