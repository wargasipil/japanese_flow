import 'package:material_ui/material_ui.dart';

import '../mirip/mirip_still.dart';
import '../theme.dart';
import 'lock_card.dart';

/// Mirip: one group of look-alike kana drawn like the Mirip tab (the added
/// or different part in indigo, arrows for the stroke direction), its kind
/// above, the tip below, on brand indigo (mockup jf_mirip_lock_1). The top
/// stays free for Android's clock.
class MiripLockCard extends StatelessWidget {
  const MiripLockCard({super.key, required this.data, required this.u});

  final LockCardData data;

  /// One unit: the card's height / 800.
  final double u;

  @override
  Widget build(BuildContext context) {
    final mirip = data.mirip;
    return ColoredBox(
      color: LockColors.indigo,
      child: mirip == null
          ? null
          : Align(
              alignment: const Alignment(0, 0.12),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 28 * u),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      mirip.kinds.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: LockColors.accent,
                        fontSize: 13 * u,
                        letterSpacing: 2 * u,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 22 * u),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: MiripStill(
                        group: mirip.group,
                        strokes: mirip.strokes,
                        parts: mirip.parts,
                        ink: LockColors.kana,
                        accent: LockColors.accent,
                        muted: LockColors.soft,
                        kanaSize: 66 * u,
                        strokeWidth: 5,
                      ),
                    ),
                    SizedBox(height: 22 * u),
                    for (final tip in mirip.tips)
                      Padding(
                        padding: EdgeInsets.only(bottom: 6 * u),
                        child: Text(
                          tip,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: LockColors.strokeInk,
                            fontSize: 15 * u,
                            height: 1.4,
                          ),
                        ),
                      ),
                    SizedBox(height: 12 * u),
                    Text(
                      mirip.footer.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: LockColors.accent,
                        fontSize: 11 * u,
                        letterSpacing: 2 * u,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
