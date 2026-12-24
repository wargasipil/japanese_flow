import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'mirip_groups.dart';
import 'mirip_text_kana.dart';
import 'mirip_tip.dart';

/// "Besar dan kecil": each big kana next to its small one (accent, smaller,
/// "kecil" under it), and how a small kana is read.
class MiripSmallCard extends StatelessWidget {
  const MiripSmallCard({super.key, required this.script});

  final MiripScript script;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final example = script.smallExample;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 10,
                children: [
                  for (final (big, small) in script.small)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        MiripTextKana(big, katakana: script.katakana),
                        MiripTextKana(
                          small,
                          katakana: script.katakana,
                          below: l.miripSmall,
                          accent: true,
                          fontSize: 26,
                        ),
                      ],
                    ),
                ],
              ),
            ),
            Divider(
              height: 17,
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
            MiripTip(
              l.miripSmallTip(example.pair, example.word, example.romaji),
            ),
          ],
        ),
      ),
    );
  }
}
