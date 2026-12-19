import 'dart:ui';

/// One stroke of a kana: its outline as a [Path] and the point where the pen
/// goes down.
class SvgStroke {
  const SvgStroke(this.path, this.start);

  final Path path;
  final Offset start;
}

final _token = RegExp(r'[MmLlCcSs]|[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?');

/// Parses the SVG path data KanjiVG uses (M, L, C and S, absolute and
/// relative, with implicit repeats) into a [Path].
SvgStroke parseSvgStroke(String data) {
  final tokens = _token.allMatches(data).map((m) => m[0]!).toList();
  final path = Path();
  var i = 0;
  var command = '';
  var current = Offset.zero;
  Offset? start;
  // The second control point of the last curve, for S.
  Offset? lastControl;

  double number() {
    if (i >= tokens.length) throw FormatException('Path ends early', data);
    final value = double.tryParse(tokens[i]);
    if (value == null) throw FormatException('Expected a number', data);
    i++;
    return value;
  }

  Offset point(bool relative) {
    final p = Offset(number(), number());
    return relative ? current + p : p;
  }

  while (i < tokens.length) {
    if (RegExp(r'^[A-Za-z]$').hasMatch(tokens[i])) {
      command = tokens[i++];
    } else if (command.isEmpty) {
      throw FormatException('Path must start with a command', data);
    }
    final relative = command == command.toLowerCase();
    switch (command.toUpperCase()) {
      case 'M':
        current = point(relative);
        path.moveTo(current.dx, current.dy);
        start ??= current;
        lastControl = null;
        // Extra pairs after M are lines.
        command = relative ? 'l' : 'L';
      case 'L':
        current = point(relative);
        path.lineTo(current.dx, current.dy);
        lastControl = null;
      case 'C':
        final c1 = point(relative);
        final c2 = point(relative);
        final end = point(relative);
        path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, end.dx, end.dy);
        lastControl = c2;
        current = end;
      case 'S':
        final c1 = lastControl == null ? current : current * 2 - lastControl;
        final c2 = point(relative);
        final end = point(relative);
        path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, end.dx, end.dy);
        lastControl = c2;
        current = end;
      default:
        throw FormatException('Unsupported command $command', data);
    }
  }
  if (start == null) throw FormatException('Empty path', data);
  return SvgStroke(path, start);
}
