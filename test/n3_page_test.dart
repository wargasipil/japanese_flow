import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_flow/n5/jlpt_level.dart';
import 'package:japanese_flow/n5/n5_deck.dart';
import 'package:japanese_flow/n5/n5_store.dart';
import 'package:japanese_flow/settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'n5_page_test.dart' show frontText, openN5, tapKey;

/// N3 Flashcard (1.4.0): the same page as N5 and N4 with the N3 deck, its
/// own progress, topic and "Baru".
void main() {
  testWidgets('the menu item N3 Flashcard opens the N3 deck with its count', (
    tester,
  ) async {
    await openN5(tester, menu: true);
    await tester.ensureVisible(find.byKey(const ValueKey('menu-n3')));
    await tester.pumpAndSettle();
    await tapKey(tester, 'menu-n3');
    expect(find.widgetWithText(AppBar, 'N3 Flashcard'), findsOneWidget);
    final total = N5Deck.loadedOf(JlptLevel.n3)!.words.length;
    expect(total, isNot(N5Deck.loadedOf(JlptLevel.n4)!.words.length));
    expect(find.text('0 / $total hafal'), findsOneWidget);
    expect(find.text('Semua $total'), findsOneWidget);
    // N3's own topics: the first chips.
    expect(find.text('Keluarga 27'), findsOneWidget);
    expect(find.text('Orang & hubungan 72'), findsOneWidget);
  });

  testWidgets('an N3 session: example on the back, its own progress', (
    tester,
  ) async {
    final n3Store = MemoryN5Store();
    final n4Store = MemoryN5Store();
    final app = await openN5(
      tester,
      level: JlptLevel.n3,
      prefs: {'n3_topic': 'kataSifat', 'n5_topic': 'kataKerja'},
      n3Store: n3Store,
      n4Store: n4Store,
    );
    expect(find.widgetWithText(AppBar, 'N3 Flashcard'), findsOneWidget);
    await tapKey(tester, 'n5-start');
    expect(find.widgetWithText(AppBar, 'Kata sifat'), findsOneWidget);
    expect(frontText(tester), 'あいまい');
    await tapKey(tester, 'n5-front');
    expect(find.text('aimai'), findsOneWidget);
    expect(find.text('samar, tidak jelas, ambigu'), findsOneWidget);
    expect(find.text('CONTOH'), findsOneWidget);
    expect(find.text('曖昧な返事をしないで、はっきり言ってください。'), findsOneWidget);
    expect(
      find.text(
        'Jangan memberi jawaban yang tidak jelas, tolong katakan '
        'dengan tegas.',
      ),
      findsOneWidget,
    );

    // English: the meaning in English, the sentence without translation.
    app.settings.language = AppLanguage.en;
    await tester.pumpAndSettle();
    expect(find.text('EXAMPLE'), findsOneWidget);
    expect(find.text('曖昧な返事をしないで、はっきり言ってください。'), findsOneWidget);
    expect(find.byKey(const ValueKey('n5-example-id')), findsNothing);
    expect(find.text('vague, ambiguous, unclear'), findsOneWidget);

    // Hafal goes to N3's store only; N5's topic and "Baru" stay.
    await tapKey(tester, 'n5-known');
    expect(n3Store.json, contains('"曖昧|あいまい":'));
    expect(app.store.json, isNull);
    expect(n4Store.json, isNull);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('n5_topic'), 'kataKerja');
    expect(prefs.getBool('n3_seen'), isTrue);
    expect(prefs.getBool('n4_seen'), isNot(isTrue));
    expect(prefs.getBool('n5_seen'), isNot(isTrue));
  });

  testWidgets('a kanji on an N3 back opens its stroke sheet', (tester) async {
    await openN5(tester, level: JlptLevel.n3, prefs: {'n3_topic': 'kataSifat'});
    await tapKey(tester, 'n5-start');
    await tapKey(tester, 'n5-front');
    // 曖 on the kanji line: a kanji only the N3 strokes file has.
    await tapKey(tester, 'n5-kanji-0');
    Text sheetChar() =>
        tester.widget<Text>(find.byKey(const ValueKey('letter-sheet-char')));
    expect(sheetChar().data, '曖');
    expect(find.text('Cara menulis'), findsOneWidget);
    expect(find.text('17 goresan · dari 曖昧'), findsOneWidget);
    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();
  });
}
