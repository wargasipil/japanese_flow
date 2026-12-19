import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'lock_card.dart';

const _ja = Locale('ja');

/// Klasik: the big kana, its romaji and script on brand indigo, with a small
/// 火 mark in the corner (mockup jf_lockscreen_1).
class ClassicLockCard extends StatelessWidget {
  const ClassicLockCard({super.key, required this.data, required this.u});

  final LockCardData data;

  /// One unit: the card's height / 800.
  final double u;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: LockColors.indigo,
      child: Stack(
        children: [
          Align(
            alignment: const Alignment(0, 0.18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 330 * u,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      data.kana,
                      locale: _ja,
                      style: TextStyle(
                        color: LockColors.kana,
                        fontSize: 190 * u,
                        height: 1.15,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 36 * u),
                Text(
                  data.romaji,
                  style: TextStyle(
                    color: LockColors.soft,
                    fontSize: 30 * u,
                    letterSpacing: 4 * u,
                  ),
                ),
                SizedBox(height: 10 * u),
                Text(
                  data.scriptLabel.toUpperCase(),
                  style: TextStyle(
                    color: LockColors.accent,
                    fontSize: 13 * u,
                    letterSpacing: 2 * u,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: 26 * u,
            bottom: 40 * u,
            child: Container(
              width: 36 * u,
              height: 36 * u,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: LockColors.markFill,
                borderRadius: BorderRadius.circular(8 * u),
              ),
              child: Text(
                '火',
                locale: _ja,
                style: TextStyle(
                  color: LockColors.strokeInk,
                  fontSize: 20 * u,
                  height: 1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
