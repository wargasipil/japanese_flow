import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_flow/kana.dart';
import 'package:japanese_flow/main.dart';
import 'package:japanese_flow/mirip/mirip_card.dart';
import 'package:japanese_flow/mirip/mirip_groups.dart';
import 'package:japanese_flow/mirip/mirip_timeline.dart';
import 'package:japanese_flow/settings.dart';
import 'package:japanese_flow/strokes/kana_strokes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _strokes = KanaStrokes.fromJson(
  File('assets/kana_strokes.json').readAsStringSync(),
);

List<String> _basic({required bool katakana}) => [
  for (final row in KanaTable.basic.rows)
    for (final cell in row.cells)
      if (cell != null) katakana ? toKatakana(cell.kana) : cell.kana,
];

Future<void> _openMirip(
  WidgetTester tester, {
  String language = 'id',
  String page = 'hiragana',
}) async {
  SharedPreferences.setMockInitialValues({'language': language});
  await tester.runAsync(KanaStrokes.load);
  tester.view.physicalSize = const Size(390, 844) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MainApp(settings: await AppSettings.load(), startPage: page),
  );
  await tester.pumpAndSettle();
  await tester.tap(
    find.text(language == 'id' ? 'Mirip' : 'Look-alike').hitTestable(),
  );
  await tester.pumpAndSettle();
}

/// The card that shows [text] (a tip).
Finder _cardWith(String text) =>
    find.ancestor(of: find.text(text), matching: find.byType(MiripCard));

void main() {
  for (final script in [miripHiragana, miripKatakana]) {
    final name = script.katakana ? 'katakana' : 'hiragana';

    test('$name: groups + standalone are the 46 basic kana, each once', () {
      final shown = [
        for (final group in script.groups)
          for (final kana in group.kana) kana.kana,
        ...script.standalone,
      ];
      expect(shown, hasLength(46));
      expect(shown.toSet(), _basic(katakana: script.katakana).toSet());
      expect(script.groups, hasLength(script.katakana ? 11 : 13));
      expect(script.standalone, hasLength(15));
    });

    test('$name: every kana has strokes, every mark a real stroke', () {
      for (final group in [...script.groups, script.marks]) {
        expect(group.tips, isNotEmpty);
        for (final kana in group.kana) {
          expect(_strokes.has(kana.kana), isTrue, reason: kana.kana);
          expect(romajiOf(kana.kana), isNotNull, reason: kana.kana);
          final count = _strokes.drawing(kana.kana).length;
          for (final mark in kana.marks) {
            expect(
              mark.stroke,
              inInclusiveRange(0, count - 1),
              reason: '${kana.kana} stroke ${mark.stroke}',
            );
            expect(mark.from, inInclusiveRange(0, 0.95), reason: kana.kana);
          }
        }
        // A link always sits between two kana.
        for (final row in group.rows) {
          for (final (i, item) in row.indexed) {
            if (item is! MiripLink) continue;
            expect(i, inInclusiveRange(1, row.length - 2));
            expect(row[i - 1], isA<MiripKana>());
            expect(row[i + 1], isA<MiripKana>());
          }
        }
      }
    });

    test('$name: the dakuten marks are the strokes added to the kana', () {
      for (final kana in script.marks.kana) {
        // In Unicode ば = は + 1 and ぱ = は + 2.
        final handakuten = kana.marks.length == 1;
        final plain = String.fromCharCode(
          kana.kana.codeUnitAt(0) - (handakuten ? 2 : 1),
        );
        final from = _strokes.drawing(plain).length;
        final to = _strokes.drawing(kana.kana).length;
        expect(
          [for (final m in kana.marks) m.stroke],
          [for (var i = from; i < to; i++) i],
          reason: kana.kana,
        );
      }
    });

    test('$name: small and cross pairs', () {
      for (final (big, small) in script.small) {
        expect(romajiOf(big), isNotNull);
        expect(romajiOf(small), isNull);
      }
      expect(script.cross, hasLength(10));
      for (final (mine, other) in script.cross) {
        expect(romajiOf(mine), romajiOf(other));
        expect(_basic(katakana: script.katakana), contains(mine));
      }
    });
  }

  test('timeline: bodies, then the added stroke, then the turn', () {
    // き <- さ -> ち: き's first stroke is the added line.
    final group = miripHiragana.groups[4];
    expect(group.kana.map((k) => k.kana), ['き', 'さ', 'ち']);
    final timeline = MiripTimeline(group, _strokes);
    // Ink: 3 steps (き without its line, さ), the line: step 3, the turn: 4.
    expect(timeline.length, 5);
    expect(timeline.frame(0, 1, 0.5).ink, [1, 1, 0.5, 0]);
    expect(timeline.frame(0, 2, 0.5).marks, [0]);
    expect(timeline.frame(0, 3, 0.5).marks, [0.5]);
    expect(timeline.turnOf(2)?.$1, 1);
    expect(timeline.turnOf(1), isNull);
    expect(timeline.frame(2, 3, 1).shown, isFalse);
    expect(timeline.frame(2, 4, 0.25).turn, 0.25);
    expect(timeline.done(2).shown, isTrue);
    expect(timeline.done(2).turn, isNull);
    expect(timeline.done(0).marks, [1]);
  });

  test('timeline: same-body marks draw together', () {
    // ね れ わ: one body stroke and the shared stroke's ending each.
    final group = miripHiragana.groups[11];
    final timeline = MiripTimeline(group, _strokes);
    expect(timeline.length, 3);
    for (var cell = 0; cell < 3; cell++) {
      expect(timeline.frame(cell, 2, 0.5).marks, [0.5]);
      expect(timeline.frame(cell, 1, 0.5).ink, [1, 0.5]);
    }
  });

  testWidgets('the Mirip tab shows the groups and the sections', (
    tester,
  ) async {
    await _openMirip(tester);
    expect(
      find.textContaining('Huruf mirip dikelompokkan.', findRichText: true),
      findsOneWidget,
    );
    expect(find.byType(MiripCard), findsNWidgets(13 + 1));
    expect(find.text('BADAN SAMA, BEDA DI SINI'), findsWidgets);
    expect(find.text('TAMBAH GORESAN · DIPUTAR / DICERMIN'), findsOneWidget);
    expect(find.text('め = の + coret. ぬ = め + ikal kecil.'), findsOneWidget);
    expect(find.text('TANPA KEMBARAN (15)'), findsOneWidget);
    expect(find.text('DAKUTEN DAN HANDAKUTEN'), findsOneWidget);
    expect(find.text('じ/ぢ dan ず/づ bunyinya sama: ji dan zu.'), findsOneWidget);
    expect(find.text('BESAR DAN KECIL'), findsOneWidget);
    expect(find.text('MIRIP KATAKANA'), findsOneWidget);
    expect(find.text('kecil'), findsNWidgets(4));
  });

  testWidgets('tapping a card plays it, and the animation ends', (
    tester,
  ) async {
    await _openMirip(tester);
    const tip = 'め = の + coret. ぬ = め + ikal kecil.';
    await tester.ensureVisible(find.text(tip));
    await tester.pumpAndSettle();
    final card = tester.state<MiripCardState>(_cardWith(tip));
    expect(card.playing, isFalse);
    await tester.tap(find.text(tip));
    await tester.pump();
    expect(card.playing, isTrue);
    await tester.pump(const Duration(seconds: 2));
    expect(card.playing, isTrue);
    await tester.pumpAndSettle();
    expect(card.playing, isFalse);

    // A turn plays too: く turns into へ.
    const turn = 'へ = く diputar.';
    await tester.ensureVisible(find.text(turn));
    await tester.pumpAndSettle();
    await tester.tap(find.text(turn));
    await tester.pump();
    // Step 0 = く's stroke (0.9 s + 0.3 s gap), then the turn.
    await tester.pump(const Duration(milliseconds: 1600));
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('mirip-へ')),
        matching: find.byType(Transform),
      ),
      findsWidgets,
    );
    await tester.pumpAndSettle();
    expect(tester.state<MiripCardState>(_cardWith(turn)).playing, isFalse);
  });

  testWidgets('tapping a kana opens its sheet', (tester) async {
    await _openMirip(tester);
    final no = find.byKey(const ValueKey('mirip-ぬ'));
    await tester.ensureVisible(no);
    await tester.pumpAndSettle();
    await tester.tap(no);
    await tester.pumpAndSettle();
    expect(find.text('Hiragana · 2 goresan'), findsOneWidget);
    expect(find.text('nu'), findsWidgets);
    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();

    // The kana without a look-alike open their sheet too.
    final e = find.byKey(const ValueKey('mirip-text-ん'));
    await tester.ensureVisible(e);
    await tester.pumpAndSettle();
    await tester.tap(e);
    await tester.pumpAndSettle();
    expect(find.text('Hiragana · 1 goresan'), findsOneWidget);
  });

  testWidgets('katakana, in English', (tester) async {
    await _openMirip(tester, language: 'en', page: 'katakana');
    expect(
      find.textContaining('Look-alike kana are grouped.', findRichText: true),
      findsOneWidget,
    );
    expect(find.byType(MiripCard), findsNWidgets(11 + 1));
    expect(find.text('STROKE DIRECTION'), findsOneWidget);
    const tip =
        'シ\u00a0ン: the long stroke goes up from the bottom. '
        'ツ\u00a0ソ: down from the top.';
    expect(find.text(tip), findsOneWidget);
    expect(find.text('LOOK-ALIKE IN HIRAGANA'), findsOneWidget);
    expect(find.text('NO LOOK-ALIKE (15)'), findsOneWidget);
    expect(find.text('small'), findsNWidgets(4));
    expect(
      find.text(
        'Small = joins the kana before it: キ\u2060ャ = kya, '
        'ベ\u2060ッ\u2060ド = beddo.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text(tip));
    await tester.pump();
    expect(tester.state<MiripCardState>(_cardWith(tip)).playing, isTrue);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('mirip-ツ')));
    await tester.pumpAndSettle();
    expect(find.text('Katakana · 3 strokes'), findsOneWidget);
  });
}
