import 'package:flutter/gestures.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../strokes/kana_strokes.dart';
import '../strokes/stroke_painter.dart';
import 'kana_pad.dart';
import 'trace_controller.dart';

/// "Coba tulis": free tracing over the faint kana. No checking (San's
/// choice); undo, clear, and show/hide the faint kana.
class TracePad extends StatefulWidget {
  const TracePad({super.key, required this.drawing, this.controller});

  final KanaDrawing drawing;
  final TraceController? controller;

  @override
  State<TracePad> createState() => _TracePadState();
}

class _TracePadState extends State<TracePad> {
  late final TraceController _trace = widget.controller ?? TraceController();

  @override
  void initState() {
    super.initState();
    _trace.addListener(_changed);
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _trace.removeListener(_changed);
    if (widget.controller == null) _trace.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final square = OutlinedButton.styleFrom(
      fixedSize: const Size.square(44),
      minimumSize: const Size.square(44),
      padding: EdgeInsets.zero,
      foregroundColor: colors.onSurface,
      side: BorderSide(color: colors.outlineVariant),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KanaPad(
          child: LayoutBuilder(
            builder: (context, box) {
              final size = box.biggest;
              Offset at(Offset p) =>
                  Offset(p.dx / size.width, p.dy / size.height);
              return RawGestureDetector(
                key: const ValueKey('trace-area'),
                // Win the pointer at once, so drawing never drags the sheet.
                gestures: {
                  _EagerPan: GestureRecognizerFactoryWithHandlers<_EagerPan>(
                    _EagerPan.new,
                    (pan) => pan
                      ..dragStartBehavior = DragStartBehavior.down
                      ..onStart = ((d) => _trace.begin(at(d.localPosition)))
                      ..onUpdate = ((d) => _trace.extend(at(d.localPosition))),
                  ),
                },
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (_trace.guide)
                      CustomPaint(
                        painter: StrokePainter(
                          drawing: widget.drawing,
                          doneColor: colors.outlineVariant,
                          strokeWidth: 10,
                          padding: 10,
                        ),
                      ),
                    CustomPaint(
                      painter: _InkPainter(_trace.strokes, colors.primary),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Text(
          l.traceHint,
          textAlign: TextAlign.center,
          style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
        ),
        const SizedBox(height: 12),
        Row(
          spacing: 8,
          children: [
            OutlinedButton(
              onPressed: _trace.isEmpty ? null : _trace.undo,
              style: square,
              child: Tooltip(
                message: l.traceUndo,
                child: const Icon(LucideIcons.undo2, size: 20),
              ),
            ),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _trace.isEmpty ? null : _trace.clear,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(44),
                  foregroundColor: colors.onSurface,
                  side: BorderSide(color: colors.outlineVariant),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                icon: const Icon(LucideIcons.eraser, size: 18),
                label: Text(
                  l.traceClear,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
            OutlinedButton(
              onPressed: _trace.toggleGuide,
              style: square,
              child: Tooltip(
                message: _trace.guide ? l.traceHideGuide : l.traceShowGuide,
                child: Icon(
                  _trace.guide ? LucideIcons.eye : LucideIcons.eyeOff,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// A pan that claims the pointer on touch, before the sheet's drag can.
class _EagerPan extends PanGestureRecognizer {
  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}

class _InkPainter extends CustomPainter {
  _InkPainter(this.strokes, this.color);

  final List<List<Offset>> strokes;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.055
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final stroke in strokes) {
      final points = [
        for (final p in stroke) Offset(p.dx * size.width, p.dy * size.height),
      ];
      if (points.length == 1) {
        canvas.drawCircle(
          points.first,
          pen.strokeWidth / 2,
          Paint()..color = color,
        );
        continue;
      }
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final p in points.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path, pen);
    }
  }

  @override
  bool shouldRepaint(_InkPainter old) => true;
}
