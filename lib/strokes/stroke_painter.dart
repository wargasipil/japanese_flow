import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'kana_strokes.dart';

/// Which strokes get their order number.
enum StrokeNumbers { none, drawn, all }

/// Paints a [KanaDrawing], fitted and centred in its box: strokes before
/// [current] in [doneColor], stroke [current] drawn up to [progress] in
/// [currentColor], the rest in [pendingColor] (or not at all when null).
class StrokePainter extends CustomPainter {
  StrokePainter({
    required this.drawing,
    required this.doneColor,
    this.current,
    this.progress = 1,
    this.currentColor,
    this.pendingColor,
    this.strokeWidth = 6,
    this.numbers = StrokeNumbers.none,
    this.numberColor,
    this.numberFill,
    this.numberTextColor,
    this.padding = 8,
    this.fontFamily,
  });

  final KanaDrawing drawing;

  /// The stroke being drawn; null draws every stroke in [doneColor].
  final int? current;
  final double progress;
  final Color doneColor;
  final Color? currentColor;
  final Color? pendingColor;

  /// In KanjiVG units (a box is 109).
  final double strokeWidth;
  final StrokeNumbers numbers;

  /// The ring and digit of a number; the current stroke's uses
  /// [currentColor].
  final Color? numberColor;

  /// The number's disc; null leaves the disc empty.
  final Color? numberFill;

  /// The digit's color when the disc is filled.
  final Color? numberTextColor;

  /// Room around the drawing, in KanjiVG units, so numbers fit.
  final double padding;

  /// The numbers' font; null is the system font.
  final String? fontFamily;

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
    final current = this.current;
    for (final (i, stroke) in drawing.strokes.indexed) {
      if (current == null || i < current) {
        canvas.drawPath(stroke.path, pen..color = doneColor);
      } else if (i == current) {
        if (pendingColor case final pending?) {
          canvas.drawPath(stroke.path, pen..color = pending);
        }
        canvas.drawPath(
          _partial(stroke.path, progress),
          pen..color = currentColor ?? doneColor,
        );
      } else if (pendingColor case final pending?) {
        canvas.drawPath(stroke.path, pen..color = pending);
      }
    }

    for (final (i, stroke) in drawing.strokes.indexed) {
      final show = switch (numbers) {
        StrokeNumbers.none => false,
        StrokeNumbers.drawn => current == null || i <= current,
        StrokeNumbers.all => true,
      };
      if (show) {
        _number(canvas, stroke.path, stroke.start, i + 1, i == current);
      }
    }
    canvas.restore();
  }

  static Path _partial(Path path, double progress) {
    final out = Path();
    if (progress <= 0) return out;
    for (final metric in path.computeMetrics()) {
      out.addPath(metric.extractPath(0, metric.length * progress), Offset.zero);
    }
    return out;
  }

  void _number(Canvas canvas, Path path, Offset start, int n, bool isCurrent) {
    // Sit just before the pen-down point, against the stroke's direction.
    final metric = path.computeMetrics().firstOrNull;
    final tangent =
        metric?.getTangentForOffset(0)?.vector ?? const Offset(1, 0);
    final dir = tangent.distance == 0
        ? const Offset(1, 0)
        : tangent / tangent.distance;
    const radius = 5.5;
    final centre = start - dir * (radius + 3);
    final color = isCurrent
        ? (currentColor ?? doneColor)
        : (numberColor ?? doneColor);
    if (numberFill case final fill?) {
      canvas.drawCircle(
        centre,
        radius,
        Paint()..color = isCurrent ? color : fill,
      );
    } else {
      canvas.drawCircle(
        centre,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = color,
      );
    }
    final text = TextPainter(
      text: TextSpan(
        text: '$n',
        style: TextStyle(
          color: numberFill != null ? (numberTextColor ?? doneColor) : color,
          fontSize: 7,
          fontFamily: fontFamily,
          fontWeight: FontWeight.w700,
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(canvas, centre - Offset(text.width / 2, text.height / 2));
    text.dispose();
  }

  @override
  bool shouldRepaint(StrokePainter old) =>
      old.drawing != drawing ||
      old.current != current ||
      old.progress != progress ||
      old.doneColor != doneColor ||
      old.currentColor != currentColor ||
      old.pendingColor != pendingColor ||
      old.numbers != numbers ||
      old.strokeWidth != strokeWidth;
}
