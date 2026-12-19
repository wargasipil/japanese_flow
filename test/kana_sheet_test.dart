import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_flow/kana_sheet/trace_controller.dart';
import 'package:japanese_flow/main.dart';
import 'package:japanese_flow/settings.dart';
import 'package:japanese_flow/strokes/kana_strokes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> openHiragana(WidgetTester tester, {String language = 'id'}) async {
  SharedPreferences.setMockInitialValues({'language': language});
  await tester.runAsync(KanaStrokes.load);
  tester.view.physicalSize = const Size(390, 844) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MainApp(settings: await AppSettings.load(), startPage: 'hiragana'),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('tapping a kana opens its sheet; the tabs switch', (
    tester,
  ) async {
    await openHiragana(tester);
    await tester.tap(find.text('か'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Hiragana · 3 goresan'), findsOneWidget);
    expect(find.text('Cara menulis'), findsOneWidget);
    // Auto-plays: the solid button reads Jeda (pause) while drawing.
    expect(find.text('Jeda'), findsOneWidget);
    expect(find.text('Goresan 1 dari 3'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Goresan 3 dari 3'), findsOneWidget);
    expect(find.text('Putar'), findsOneWidget);

    await tester.tap(find.byTooltip('Goresan sebelumnya'));
    await tester.pump();
    expect(find.text('Goresan 2 dari 3'), findsOneWidget);
    await tester.tap(find.byTooltip('Goresan berikutnya'));
    await tester.pump();
    expect(find.text('Goresan 3 dari 3'), findsOneWidget);
    await tester.tap(find.text('1x'));
    await tester.pump();
    expect(find.text('0.5x'), findsOneWidget);

    await tester.tap(find.text('Coba tulis'));
    await tester.pumpAndSettle();
    expect(find.text('Ikuti bentuk samar dengan jarimu.'), findsOneWidget);
    expect(find.text('Hapus'), findsOneWidget);

    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();
    expect(find.text('Coba tulis'), findsNothing);
  });

  testWidgets('katakana cells open the katakana sheet, in English', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'language': 'en'});
    await tester.runAsync(KanaStrokes.load);
    await tester.pumpWidget(
      MainApp(settings: await AppSettings.load(), startPage: 'katakana'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('カ'));
    await tester.pumpAndSettle();
    expect(find.text('Katakana · 2 strokes'), findsOneWidget);
    expect(find.text('Stroke 2 of 2'), findsOneWidget);
  });

  testWidgets('tracing draws strokes; undo, clear and the guide', (
    tester,
  ) async {
    await openHiragana(tester);
    await tester.tap(find.text('か'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Coba tulis'));
    await tester.pumpAndSettle();

    bool enabled(Finder label) => tester
        .widget<ButtonStyleButton>(
          find
              .ancestor(
                of: label,
                matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
              )
              .first,
        )
        .enabled;
    final undo = find.byTooltip('Batalkan goresan terakhir');
    final clear = find.text('Hapus');
    expect(enabled(undo), isFalse);

    final centre = tester.getCenter(find.byKey(const ValueKey('trace-area')));
    // Drawing downwards must not drag the sheet closed.
    await tester.dragFrom(centre, const Offset(0, 120));
    await tester.pumpAndSettle();
    await tester.dragFrom(centre - const Offset(60, 0), const Offset(120, 0));
    await tester.pumpAndSettle();
    expect(find.text('Coba tulis'), findsOneWidget);

    // Two strokes: two undos empty the pad.
    expect(enabled(undo), isTrue);
    await tester.tap(undo);
    await tester.pump();
    expect(enabled(undo), isTrue);
    await tester.tap(undo);
    await tester.pump();
    expect(enabled(undo), isFalse);
    expect(enabled(clear), isFalse);

    await tester.dragFrom(centre, const Offset(40, 40));
    await tester.pumpAndSettle();
    expect(enabled(clear), isTrue);
    await tester.tap(clear);
    await tester.pump();
    expect(enabled(clear), isFalse);

    await tester.tap(find.byTooltip('Sembunyikan contoh'));
    await tester.pump();
    expect(find.byTooltip('Tampilkan contoh'), findsOneWidget);
  });

  test('trace controller keeps strokes in pad fractions', () {
    final trace = TraceController();
    trace.extend(const Offset(.5, .5)); // no stroke yet: ignored
    trace.begin(const Offset(.1, .1));
    trace.extend(const Offset(.2, .2));
    expect(trace.strokes.single, [const Offset(.1, .1), const Offset(.2, .2)]);
    trace.undo();
    trace.undo();
    expect(trace.isEmpty, isTrue);
  });
}
