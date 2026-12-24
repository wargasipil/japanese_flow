import 'package:material_ui/material_ui.dart';

import '../kana.dart';
import '../kana_sheet/kana_sheet.dart';
import 'mirip_groups.dart';

const _ja = Locale('ja');

/// "Mirip katakana" (or "Mirip hiragana" on the Katakana page): kana of this
/// page's script over their look-alike in the other script (accent), five to
/// a row. A tap opens this script's kana sheet.
class MiripCrossCard extends StatelessWidget {
  const MiripCrossCard({super.key, required this.script});

  final MiripScript script;

  static const _perRow = 5;

  @override
  Widget build(BuildContext context) {
    final pairs = script.cross;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Column(
          children: [
            for (var i = 0; i < pairs.length; i += _perRow)
              Row(
                children: [
                  for (var j = i; j < i + _perRow; j++)
                    Expanded(
                      child: j < pairs.length
                          ? _Pair(pairs[j], katakana: script.katakana)
                          : const SizedBox(),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _Pair extends StatelessWidget {
  const _Pair(this.pair, {required this.katakana});

  final (String, String) pair;
  final bool katakana;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (mine, other) = pair;
    final romaji = romajiOf(mine) ?? '';
    TextStyle kana(Color color) =>
        TextStyle(color: color, fontSize: 24, height: 30 / 24);
    return InkWell(
      key: ValueKey('mirip-cross-$mine'),
      onTap: () => showKanaSheet(
        context,
        kana: mine,
        romaji: romaji,
        katakana: katakana,
      ),
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            Text(mine, locale: _ja, style: kana(colors.onSurface)),
            Text(other, locale: _ja, style: kana(colors.primary)),
            Text(
              romaji,
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 12,
                height: 16 / 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
