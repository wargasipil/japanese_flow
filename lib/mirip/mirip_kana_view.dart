import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../kana.dart';
import '../strokes/kana_strokes.dart';
import 'mirip_group.dart';
import 'mirip_painter.dart';
import 'mirip_timeline.dart';

/// One kana of a Mirip card: the drawing at [frame], its romaji under it.
/// While [frame] turns, [turnFrom] (the kana before it) turns or flips into
/// it as [link] says, in the accent color, and fades into this kana.
class MiripKanaView extends StatelessWidget {
  const MiripKanaView({
    super.key,
    required this.kana,
    required this.drawing,
    required this.frame,
    required this.size,
    this.turnFrom,
    this.link,
    this.onTap,
    this.caption,
    this.current,
  });

  final MiripKana kana;
  final KanaDrawing drawing;
  final MiripFrame frame;

  /// The drawing's side, in logical pixels.
  final double size;
  final KanaDrawing? turnFrom;
  final MiripLink? link;
  final VoidCallback? onTap;

  /// The lines under the drawing instead of the romaji (a kanji's reading
  /// and meaning); three lines at most.
  final String? caption;

  /// The marker word when this is the letter the sheet is about ("ini"):
  /// the letter gets a soft brand background and the word under it.
  final String? current;

  /// The part of a turn spent turning; the rest crossfades.
  static const _turning = 0.75;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final romaji = romajiOf(kana.kana) ?? '';
    final caption = this.caption;
    final current = this.current;
    final turn = frame.turn;
    final fade = turn == null
        ? 1.0
        : ((turn - _turning) / (1 - _turning)).clamp(0.0, 1.0);

    Widget paint(KanaDrawing d, MiripFrame f, Color ink, List<MiripMark> m) =>
        CustomPaint(
          size: Size.square(size),
          painter: MiripPainter(
            drawing: d,
            marks: m,
            frame: f,
            ink: ink,
            accent: colors.primary,
          ),
        );

    final from = turnFrom;
    final link = this.link;
    final label = caption ?? romaji;
    return Semantics(
      button: onTap != null,
      selected: current != null,
      label: '${kana.kana} $label${current == null ? '' : ' ($current)'}',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(current == null ? 6 : 10),
        child: Ink(
          decoration: current == null
              ? null
              : BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
          padding: current == null && caption == null
              ? const EdgeInsets.symmetric(horizontal: 2, vertical: 2)
              : const EdgeInsets.fromLTRB(8, 6, 8, 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.square(
                dimension: size,
                child: Stack(
                  children: [
                    if (frame.shown)
                      Opacity(
                        opacity: fade,
                        child: paint(
                          drawing,
                          frame,
                          colors.onSurface,
                          kana.marks,
                        ),
                      ),
                    if (turn != null && from != null && link != null)
                      Opacity(
                        opacity: 1 - fade,
                        child: _turned(
                          link,
                          Curves.easeInOut.transform(
                            math.min(turn / _turning, 1),
                          ),
                          paint(
                            from,
                            MiripFrame.full(from.length, 0),
                            colors.primary,
                            const [],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (caption == null)
                Text(
                  romaji,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                    height: 16 / 12,
                  ),
                )
              else
                SizedBox(
                  width: size + 32,
                  child: Text(
                    caption,
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: current == null
                          ? colors.onSurfaceVariant
                          : colors.onPrimaryContainer,
                      fontSize: 12,
                      height: 16 / 12,
                    ),
                  ),
                ),
              if (current != null)
                Text(
                  current,
                  style: TextStyle(
                    color: colors.primary,
                    fontSize: 12,
                    height: 16 / 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// [child] turned [t] (0 to 1) of the way: rotated, then flipped.
  static Widget _turned(MiripLink link, double t, Widget child) => Transform(
    alignment: Alignment.center,
    transform: Matrix4.diagonal3Values(
      link.flip ? math.cos(math.pi * t) : 1,
      1,
      1,
    ),
    child: Transform.rotate(
      angle: link.angle * math.pi / 180 * t,
      child: child,
    ),
  );
}
