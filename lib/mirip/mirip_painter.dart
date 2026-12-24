import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../strokes/kana_strokes.dart';
import 'mirip_group.dart';
import 'mirip_timeline.dart';

/// Paints one kana of a Mirip card, fitted and centred in its box: its
/// strokes in [ink], the [marks] (parts of strokes) in [accent] with an
/// arrow head where a mark asks for one, as far as [frame] says.
class MiripPainter extends CustomPainter {
  MiripPainter({
    required this.drawing,
    required this.marks,
    required this.frame,
    required this.ink,
    required this.accent,
    this.strokeWidth = 6,
    this.padding = 4,
  });

  final KanaDrawing drawing;
  final List<MiripMark> marks;
  final MiripFrame frame;
  final Color ink;
  final Color accent;

  /// In KanjiVG units (a box is 109).
  final double strokeWidth;

  /// Room around the drawing, in KanjiVG units.
  final double padding;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Size(
      drawing.size.width + padding * 2,
      drawing.size.height + padding * 2,
    );
    final scale = math.min(size.width / box.width, size.height / box.height);
    canvas.save();
    canvas.translate(
      (size.width - box.width * scale) / 2 + padding * scale,
      (size.height - box.height * scale) / 2 + padding * scale,
    );
    canvas.scale(scale);

    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final (i, stroke) in drawing.strokes.indexed) {
      var end = 1.0;
      for (final mark in marks) {
        if (mark.stroke == i && mark.from < end) end = mark.from;
      }
      final drawn = i < frame.ink.length ? frame.ink[i] : 1.0;
      if (end > 0 && drawn > 0) {
        canvas.drawPath(_part(stroke.path, 0, end * drawn), pen..color = ink);
      }
    }
    for (final (m, mark) in marks.indexed) {
      if (mark.stroke >= drawing.length) continue;
      final drawn = m < frame.marks.length ? frame.marks[m] : 1.0;
      if (drawn <= 0) continue;
      final path = drawing.strokes[mark.stroke].path;
      final to = mark.from + (1 - mark.from) * drawn;
      canvas.drawPath(_part(path, mark.from, to), pen..color = accent);
      if (mark.arrow) _arrowHead(canvas, path, to);
    }
    canvas.restore();
  }

  /// The piece of [path] from fraction [from] to [to] of its length.
  static Path _part(Path path, double from, double to) {
    final metrics = path.computeMetrics().toList();
    final total = metrics.fold(0.0, (sum, m) => sum + m.length);
    final out = Path();
    var start = 0.0;
    for (final metric in metrics) {
      final a = math.max(from * total - start, 0.0);
      final b = math.min(to * total - start, metric.length);
      if (b > a) out.addPath(metric.extractPath(a, b), Offset.zero);
      start += metric.length;
    }
    return out;
  }

  /// A filled arrow head at fraction [at] of [path], pointing the way the
  /// pen moves.
  void _arrowHead(Canvas canvas, Path path, double at) {
    final metrics = path.computeMetrics().toList();
    final total = metrics.fold(0.0, (sum, m) => sum + m.length);
    var offset = at * total;
    for (final metric in metrics) {
      if (offset <= metric.length + 1e-6) {
        final tangent = metric.getTangentForOffset(
          offset.clamp(0, metric.length),
        );
        if (tangent == null || tangent.vector.distance == 0) return;
        final dir = tangent.vector / tangent.vector.distance;
        final normal = Offset(-dir.dy, dir.dx);
        final size = strokeWidth * 2.2;
        final tip = tangent.position + dir * size * 0.9;
        final back = tangent.position - dir * size * 0.3;
        canvas.drawPath(
          Path()
            ..moveTo(tip.dx, tip.dy)
            ..lineTo(back.dx + normal.dx * size, back.dy + normal.dy * size)
            ..lineTo(back.dx - normal.dx * size, back.dy - normal.dy * size)
            ..close(),
          Paint()..color = accent,
        );
        return;
      }
      offset -= metric.length;
    }
  }

  @override
  bool shouldRepaint(MiripPainter old) =>
      old.drawing != drawing ||
      old.ink != ink ||
      old.accent != accent ||
      old.strokeWidth != strokeWidth ||
      old.marks != marks ||
      !listEquals(old.frame.ink, frame.ink) ||
      !listEquals(old.frame.marks, frame.marks);
}
