import 'package:material_ui/material_ui.dart';

/// The square writing pad of the kana sheet: a bordered box with dashed
/// centre guides, like a page of a Japanese exercise book.
class KanaPad extends StatelessWidget {
  const KanaPad({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AspectRatio(
      aspectRatio: 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border.all(color: colors.outlineVariant),
          borderRadius: BorderRadius.circular(8),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: CustomPaint(
            painter: _GuidePainter(colors.outline),
            child: SizedBox.expand(child: child),
          ),
        ),
      ),
    );
  }
}

class _GuidePainter extends CustomPainter {
  _GuidePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    const dash = 6.0, gap = 5.0, inset = 12.0;
    for (var x = inset; x < size.width - inset; x += dash + gap) {
      final end = (x + dash).clamp(0, size.width - inset).toDouble();
      canvas.drawLine(
        Offset(x, size.height / 2),
        Offset(end, size.height / 2),
        paint,
      );
    }
    for (var y = inset; y < size.height - inset; y += dash + gap) {
      final end = (y + dash).clamp(0, size.height - inset).toDouble();
      canvas.drawLine(
        Offset(size.width / 2, y),
        Offset(size.width / 2, end),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_GuidePainter old) => old.color != color;
}
