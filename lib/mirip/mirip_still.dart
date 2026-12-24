import 'package:material_ui/material_ui.dart';

import '../kana.dart';
import '../strokes/kana_strokes.dart';
import 'mirip_groups.dart';
import 'mirip_link_view.dart';
import 'mirip_painter.dart';
import 'mirip_timeline.dart';

/// A Mirip group as a still picture: its rows of kana (the drawing with the
/// accent part, romaji under it) and the links between them (icon + word).
/// Needs no [Theme] or [Localizations]: colors and the link words come in,
/// so the lock card and the widget pictures (drawn off screen) use it.
class MiripStill extends StatelessWidget {
  const MiripStill({
    super.key,
    required this.group,
    required this.strokes,
    required this.parts,
    required this.ink,
    required this.accent,
    required this.muted,
    this.kanaSize = 64,
    this.strokeWidth = 6,
    this.oneRow = false,
  });

  final MiripGroup group;
  final KanaStrokes strokes;

  /// The words under the links, in the app's language.
  final Map<MiripPart, String> parts;
  final Color ink;
  final Color accent;

  /// The romaji.
  final Color muted;

  /// The side of each drawing, in logical pixels.
  final double kanaSize;

  /// In KanjiVG units (a box is 109).
  final double strokeWidth;

  /// All rows on one line, a gap between them (the wide home-screen widget).
  final bool oneRow;

  @override
  Widget build(BuildContext context) {
    final s = kanaSize;
    Widget item(MiripItem item) => switch (item) {
      MiripKana() => _kana(item),
      MiripLink() => _link(item),
    };
    if (oneRow) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, row) in group.rows.indexed) ...[
            if (i > 0) SizedBox(width: s * 0.3),
            ...row.map(item),
          ],
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: s * 0.18,
      children: [
        for (final row in group.rows)
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: row.map(item).toList(),
          ),
      ],
    );
  }

  Widget _kana(MiripKana kana) {
    final s = kanaSize;
    final drawing = strokes.drawing(kana.kana);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: s * 0.06),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomPaint(
            size: Size.square(s),
            painter: MiripPainter(
              drawing: drawing,
              marks: kana.marks,
              frame: MiripFrame.full(drawing.length, kana.marks.length),
              ink: ink,
              accent: accent,
              strokeWidth: strokeWidth,
            ),
          ),
          SizedBox(height: s * 0.06),
          Text(
            romajiOf(kana.kana) ?? '',
            style: TextStyle(color: muted, fontSize: s * 0.25, height: 1.2),
          ),
        ],
      ),
    );
  }

  Widget _link(MiripLink link) {
    final s = kanaSize;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: s * 0.04),
      child: SizedBox(
        height: s,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(MiripLinkView.iconOf(link), size: s * 0.3, color: accent),
            Text(
              parts[link.part] ?? '',
              style: TextStyle(
                color: accent,
                fontSize: s * 0.18,
                height: 1.2,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
