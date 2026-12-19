import 'package:material_ui/material_ui.dart';

import '../strokes/stroke_painter.dart';
import '../theme.dart';
import 'lock_card.dart';

/// Urutan goresan: the kana drawn from its KanjiVG strokes with numbered
/// starts, on brand indigo (mockup jf_lock_alts_1, style 2).
class StrokesLockCard extends StatelessWidget {
  const StrokesLockCard({super.key, required this.data, required this.u});

  final LockCardData data;
  final double u;

  @override
  Widget build(BuildContext context) {
    final drawing = data.drawing;
    return ColoredBox(
      color: LockColors.indigo,
      child: Align(
        alignment: const Alignment(0, 0.18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 300 * u,
              height: 260 * u,
              child: drawing == null
                  ? null
                  : CustomPaint(
                      painter: StrokePainter(
                        drawing: drawing,
                        doneColor: LockColors.strokeInk,
                        strokeWidth: 4.5,
                        numbers: StrokeNumbers.all,
                        numberColor: LockColors.numberFill,
                        numberFill: LockColors.numberFill,
                        numberTextColor: LockColors.kana,
                        padding: 10,
                        fontFamily: DefaultTextStyle.of(context)
                            .style
                            .fontFamily,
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
              data.strokeLabel.toUpperCase(),
              style: TextStyle(
                color: LockColors.accent,
                fontSize: 13 * u,
                letterSpacing: 2 * u,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
