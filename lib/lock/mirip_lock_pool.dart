import '../kana.dart';
import '../mirip/mirip_groups.dart';
import 'kana_pool.dart';

/// The cards of the Mirip lock style: one per look-alike group. A script's
/// groups come in when any of its boxes is ticked; its dakuten-vs-handakuten
/// card too when its Dakuten box is. Kana without a look-alike make no card.
List<MiripEntry> miripLockPool(Set<KanaGroup> groups) => [
  for (final script in KanaScript.values)
    if (groups.any((g) => g.script == script))
      ...miripEntries(
        katakana: script == KanaScript.katakana,
        marks: groups.contains((script: script, table: KanaTable.dakuten)),
      ),
];
