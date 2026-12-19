import '../kana.dart';

/// Hiragana or katakana.
enum KanaScript { hiragana, katakana }

/// One tick box of the lock-screen card: a script and one of its tables.
typedef KanaGroup = ({KanaScript script, KanaTable table});

/// All six groups, in the order of the tick boxes.
const allKanaGroups = <KanaGroup>[
  (script: KanaScript.hiragana, table: KanaTable.basic),
  (script: KanaScript.hiragana, table: KanaTable.dakuten),
  (script: KanaScript.hiragana, table: KanaTable.combined),
  (script: KanaScript.katakana, table: KanaTable.basic),
  (script: KanaScript.katakana, table: KanaTable.dakuten),
  (script: KanaScript.katakana, table: KanaTable.combined),
];

/// A stable name for saving a group, like `hiragana.basic`.
String groupKey(KanaGroup group) => '${group.script.name}.${group.table.name}';

KanaGroup? groupFromKey(String key) {
  for (final group in allKanaGroups) {
    if (groupKey(group) == key) return group;
  }
  return null;
}

/// One kana that can come up on the lock screen.
class PoolKana {
  const PoolKana({
    required this.kana,
    required this.romaji,
    required this.script,
    required this.hiragana,
    required this.katakana,
  });

  /// The kana in its own [script].
  final String kana;
  final String romaji;
  final KanaScript script;

  /// The same sound in each script (for the Pasangan card).
  final String hiragana;
  final String katakana;

  /// A file-name-safe id, unique in the pool: `h_ka`, `k_kya`. Two kana share
  /// a romaji (じ/ぢ ji, ず/づ zu), so the table position is added for those.
  String get id =>
      '${script == KanaScript.hiragana ? 'h' : 'k'}_'
      '$romaji${hiragana == 'ぢ' || hiragana == 'づ' ? '2' : ''}';
}

/// The kana of one group, in table order.
List<PoolKana> kanaOfGroup(KanaGroup group) => [
  for (final row in group.table.rows)
    for (final cell in row.cells)
      if (cell != null)
        PoolKana(
          kana: group.script == KanaScript.hiragana
              ? cell.kana
              : toKatakana(cell.kana),
          romaji: cell.romaji,
          script: group.script,
          hiragana: cell.kana,
          katakana: toKatakana(cell.kana),
        ),
];

/// The kana of the ticked groups, in the order of [allKanaGroups].
List<PoolKana> kanaPool(Set<KanaGroup> groups) => [
  for (final group in allKanaGroups)
    if (groups.contains(group)) ...kanaOfGroup(group),
];
