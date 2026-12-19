import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'lock_card.dart';

const _ja = Locale('ja');

/// Pasangan: the hiragana and katakana of one sound side by side on pure
/// black, which saves battery on OLED (mockup jf_lock_alts_1, style 4).
class PairLockCard extends StatelessWidget {
  const PairLockCard({super.key, required this.data, required this.u});

  final LockCardData data;
  final double u;

  @override
  Widget build(BuildContext context) {
    Widget half(String kana, String label, Color color) => Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 150 * u,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                kana,
                locale: _ja,
                style: TextStyle(
                  color: color,
                  fontSize: 120 * u,
                  height: 1.15,
                  fontWeight: FontWeight.w300,
                ),
              ),
            ),
          ),
          SizedBox(height: 14 * u),
          Text(
            label.toUpperCase(),
            style: TextStyle(
              color: LockColors.label,
              fontSize: 11 * u,
              letterSpacing: 2 * u,
            ),
          ),
        ],
      ),
    );

    return ColoredBox(
      color: LockColors.black,
      child: Align(
        alignment: const Alignment(0, 0.12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                half(data.hiragana, data.hiraganaLabel, LockColors.kana),
                Container(width: 1, height: 170 * u, color: LockColors.divider),
                half(data.katakana, data.katakanaLabel, LockColors.accent),
              ],
            ),
            SizedBox(height: 56 * u),
            Text(
              data.romaji,
              style: TextStyle(
                color: LockColors.romaji,
                fontSize: 30 * u,
                letterSpacing: 4 * u,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
