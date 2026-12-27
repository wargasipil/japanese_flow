import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_flow/n5/jlpt_level.dart';
import 'package:japanese_flow/n5/n5_deck.dart';
import 'package:japanese_flow/n5/n5_store.dart';
import 'package:japanese_flow/settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'n5_page_test.dart' show frontText, openN5, tapKey;

/// N4 Flashcard (1.3.0): the same page as N5 with the N4 deck, its own
/// progress, topic and "Baru".
void main() {
  testWidgets('the menu item N4 Flashcard opens the N4 deck with its count', (
    tester,
  ) async {
    await openN5(tester, menu: true);
    await tapKey(tester, 'menu-n4');
    expect(find.widgetWithText(AppBar, 'N4 Flashcard'), findsOneWidget);
    final total = N5Deck.loadedOf(JlptLevel.n4)!.words.length;
    expect(total, isNot(N5Deck.loaded!.words.length));
    expect(find.text('0 / $total hafal'), findsOneWidget);
    expect(find.text('Semua $total'), findsOneWidget);
    // N4's own topics: the first chips.
    expect(find.text('Keluarga 16'), findsOneWidget);
    expect(find.text('Orang & hubungan 27'), findsOneWidget);
  });

  testWidgets('an N4 session: example on the back, its own progress', (
    tester,
  ) async {
    final n4Store = MemoryN5Store();
    final app = await openN5(
      tester,
      level: JlptLevel.n4,
      prefs: {'n4_topic': 'perasaan', 'n5_topic': 'kataKerja'},
      n4Store: n4Store,
    );
    expect(find.widgetWithText(AppBar, 'N4 Flashcard'), findsOneWidget);
    await tapKey(tester, 'n5-start');
    expect(find.widgetWithText(AppBar, 'Perasaan'), findsOneWidget);
    expect(frontText(tester), 'あきらめる');
    await tapKey(tester, 'n5-front');
    expect(find.text('akirameru'), findsOneWidget);
    expect(find.text('menyerah; merelakan'), findsOneWidget);
    expect(find.text('CONTOH'), findsOneWidget);
    expect(find.text('難しくても、最後まで諦めないでください。'), findsOneWidget);
    expect(
      find.text('Meskipun sulit, jangan menyerah sampai akhir.'),
      findsOneWidget,
    );
    // The kanji of the word opens its writing sheet (N4 strokes).
    expect(find.text('諦'), findsOneWidget);

    // English: the meaning in English, the sentence without translation.
    app.settings.language = AppLanguage.en;
    await tester.pumpAndSettle();
    expect(find.text('EXAMPLE'), findsOneWidget);
    expect(find.text('難しくても、最後まで諦めないでください。'), findsOneWidget);
    expect(find.byKey(const ValueKey('n5-example-id')), findsNothing);
    expect(find.text('to give up, to abandon (hope, plans)'), findsOneWidget);

    // Hafal goes to N4's store only; N5's topic and "Baru" stay.
    await tapKey(tester, 'n5-known');
    expect(n4Store.json, contains('"諦める|あきらめる":'));
    expect(app.store.json, isNull);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('n5_topic'), 'kataKerja');
    expect(prefs.getBool('n4_seen'), isTrue);
    expect(prefs.getBool('n5_seen'), isNot(isTrue));
  });

  testWidgets('a kanji on an N4 back opens its stroke sheet', (tester) async {
    await openN5(tester, level: JlptLevel.n4, prefs: {'n4_topic': 'perasaan'});
    await tapKey(tester, 'n5-start');
    await tapKey(tester, 'n5-front');
    // 諦 on the kanji line: a kanji only the N4 strokes file has.
    await tapKey(tester, 'n5-kanji-0');
    Text sheetChar() =>
        tester.widget<Text>(find.byKey(const ValueKey('letter-sheet-char')));
    expect(sheetChar().data, '諦');
    expect(find.text('Cara menulis'), findsOneWidget);
    expect(find.text('16 goresan · dari 諦める'), findsOneWidget);
    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();
  });
}
