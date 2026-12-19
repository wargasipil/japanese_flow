import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_flow/kana.dart';
import 'package:japanese_flow/strokes/kana_strokes.dart';
import 'package:japanese_flow/strokes/svg_path.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('parseSvgStroke', () {
    test('absolute and relative curves give the same shape', () {
      final rel = parseSvgStroke('M10,10c5,0,10,5,10,10');
      final abs = parseSvgStroke('M10,10C15,10,20,15,20,20');
      expect(rel.start, const Offset(10, 10));
      expect(rel.path.getBounds(), abs.path.getBounds());
    });

    test('reads numbers without separators, like KanjiVG writes them', () {
      // "-8.5" starts a new number; ".5.5" is two numbers.
      final s = parseSvgStroke('M24.62,38.62c25.5-8.5,29.5-4.13,29.5,7.62');
      expect(s.start, const Offset(24.62, 38.62));
      final b = parseSvgStroke('M0,0l.5.5').path.getBounds();
      expect(b.right, closeTo(0.5, 1e-9));
      expect(b.bottom, closeTo(0.5, 1e-9));
    });

    test('S mirrors the last control point; L and implicit lines', () {
      final s = parseSvgStroke('M0,0C0,10,10,10,10,0S20,-10,20,0');
      final c = parseSvgStroke('M0,0C0,10,10,10,10,0C10,-10,20,-10,20,0');
      expect(s.path.getBounds(), c.path.getBounds());
      final l = parseSvgStroke('M0,0 10,0 l0,10 L0,10');
      expect(l.path.getBounds(), const Rect.fromLTRB(0, 0, 10, 10));
      final ls = parseSvgStroke('M0,0s5,5,10,0');
      expect(ls.path.getBounds().right, 10);
    });

    test('rejects broken data', () {
      expect(() => parseSvgStroke(''), throwsFormatException);
      expect(() => parseSvgStroke('10,10'), throwsFormatException);
      expect(() => parseSvgStroke('M10'), throwsFormatException);
      expect(() => parseSvgStroke('M0,0A1,1,0,0,0,5,5'), throwsFormatException);
    });
  });

  group('KanjiVG data', () {
    final strokes = KanaStrokes.fromJson(
      File('assets/kana_strokes.json').readAsStringSync(),
    );
    final kana = [
      for (final table in KanaTable.values)
        for (final row in table.rows)
          for (final cell in row.cells)
            if (cell != null) cell.kana,
    ];

    test('every kana of the tables has strokes, in both scripts', () {
      expect(kana, hasLength(46 + 25 + 33));
      for (final k in [...kana, ...kana.map(toKatakana)]) {
        expect(strokes.has(k), isTrue, reason: k);
        final drawing = strokes.drawing(k);
        expect(drawing.length, greaterThan(0), reason: k);
        for (final s in drawing.strokes) {
          final b = s.path.getBounds();
          // Bounds include curve control points, so allow a little.
          expect(b.left, greaterThan(-10), reason: k);
          expect(b.right, lessThan(drawing.size.width + 10), reason: k);
          expect(b.bottom, lessThan(kanjiVgBox + 10), reason: k);
        }
      }
    });

    test('stroke counts a learner knows', () {
      expect(strokes.drawing('か').length, 3);
      expect(strokes.drawing('あ').length, 3);
      expect(strokes.drawing('し').length, 1);
      expect(strokes.drawing('ふ').length, 4);
      expect(strokes.drawing('ア').length, 2);
      expect(strokes.drawing('ン').length, 2);
    });

    test('a combined kana is both characters side by side', () {
      final kya = strokes.drawing('きゃ');
      expect(
        kya.length,
        strokes.drawing('き').length + strokes.drawing('ゃ').length,
      );
      expect(kya.size.width, greaterThan(kanjiVgBox));
      // The small ゃ is drawn to the right of き.
      expect(kya.strokes.last.start.dx, greaterThan(kanjiVgBox * 0.8));
    });
  });
}
