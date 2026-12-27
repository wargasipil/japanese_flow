import 'package:material_ui/material_ui.dart';

const _ja = Locale('ja');

/// A line of Japanese where some letters can be tapped (the card back): each
/// tappable letter gets a dotted underline and a finger-sized target (at
/// least 44 dp wide), the others are plain text. Long words wrap.
class N5TapLine extends StatelessWidget {
  const N5TapLine({
    super.key,
    required this.text,
    required this.fontSize,
    required this.canTap,
    required this.onTap,
    this.color,
    this.fontWeight = FontWeight.w600,
    this.idPrefix = 'n5-letter',
  });

  final String text;
  final double fontSize;

  /// Whether this letter opens the writing sheet.
  final bool Function(String char) canTap;
  final ValueChanged<String> onTap;
  final Color? color;
  final FontWeight fontWeight;

  /// Keys are `<idPrefix>-<index>` (tests, phone checks).
  final String idPrefix;

  /// The smallest tap target width, in dp.
  static const minTarget = 44.0;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final style = TextStyle(
      color: color ?? colors.onSurface,
      fontSize: fontSize,
      height: 1.2,
      fontWeight: fontWeight,
    );
    final width = fontSize * 1.08 < minTarget ? minTarget : fontSize * 1.08;
    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        for (final (i, char) in text.split('').indexed)
          if (canTap(char))
            Semantics(
              button: true,
              label: char,
              excludeSemantics: true,
              child: InkWell(
                key: ValueKey('$idPrefix-$i'),
                onTap: () => onTap(char),
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: width,
                  height: fontSize * 1.2 + 16,
                  child: CustomPaint(
                    painter: _DottedUnderline(colors.primary),
                    child: Center(
                      child: Text(char, locale: _ja, style: style),
                    ),
                  ),
                ),
              ),
            )
          else
            SizedBox(
              height: fontSize * 1.2 + 16,
              // Only as wide as the letter (Center alone would take the
              // whole line, one letter per row).
              child: Align(
                widthFactor: 1,
                child: Text(char, locale: _ja, style: style),
              ),
            ),
      ],
    );
  }
}

class _DottedUnderline extends CustomPainter {
  _DottedUnderline(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    const dot = 2.4, gap = 3.2, inset = 5.0;
    final y = size.height - 5;
    for (var x = inset; x + dot <= size.width - inset; x += dot + gap) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y - dot / 2, dot, dot),
          const Radius.circular(dot / 2),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DottedUnderline old) => old.color != color;
}
