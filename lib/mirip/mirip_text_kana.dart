import 'package:material_ui/material_ui.dart';

import '../kana.dart';
import '../kana_sheet/kana_sheet.dart';

const _ja = Locale('ja');

/// A kana as text (system font) with a line under it, for the Mirip tab's
/// sections. A kana of the tables opens its sheet when tapped.
class MiripTextKana extends StatelessWidget {
  const MiripTextKana(
    this.kana, {
    super.key,
    required this.katakana,
    this.below,
    this.accent = false,
    this.fontSize = 26,
  });

  final String kana;

  /// Whose sheet it opens.
  final bool katakana;

  /// The line under the kana; null shows its romaji.
  final String? below;

  /// The kana in the accent color (a small kana, the other script).
  final bool accent;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final romaji = romajiOf(kana);
    return InkWell(
      key: ValueKey('mirip-text-$kana'),
      onTap: romaji == null
          ? null
          : () => showKanaSheet(
              context,
              kana: kana,
              romaji: romaji,
              katakana: katakana,
            ),
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 34,
              child: Center(
                child: Text(
                  kana,
                  locale: _ja,
                  style: TextStyle(
                    color: accent ? colors.primary : colors.onSurface,
                    fontSize: fontSize,
                    height: 1.2,
                  ),
                ),
              ),
            ),
            Text(
              below ?? romaji ?? '',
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
