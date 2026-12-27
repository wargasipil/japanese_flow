import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_flow/main.dart';
import 'package:japanese_flow/n5/char_strokes.dart';
import 'package:japanese_flow/n5/jlpt_level.dart';
import 'package:japanese_flow/n5/n5_controller.dart';
import 'package:japanese_flow/n5/n5_deck.dart';
import 'package:japanese_flow/n5/n5_progress.dart';
import 'package:japanese_flow/n5/n5_store.dart';
import 'package:japanese_flow/n5/n5_voice.dart';
import 'package:japanese_flow/n5/n5_word.dart';
import 'package:japanese_flow/settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeVoice implements N5Voice {
  FakeVoice({this.installed = true});

  bool installed;
  final spoken = <String>[];

  @override
  Future<bool> speak(String kana) async {
    if (!installed) return false;
    spoken.add(kana);
    return true;
  }
}

/// The app on the N5 page (or the menu, or [level]'s page), on a 390 x 844
/// phone. In list order the deck starts with ああ; topic Kata kerja starts
/// with 会う / あう. Sessions run in Urutan daftar (list order) so they are
/// predictable; `order: null` leaves the choice unset (Acak semua).
/// [progress] is the saved N5 progress JSON to start with; [n4Store] and
/// [n3Store] hold N4's and N3's.
Future<({AppSettings settings, MemoryN5Store store, FakeVoice voice})> openN5(
  WidgetTester tester, {
  String language = 'id',
  Map<String, Object> prefs = const {},
  bool menu = false,
  bool voiceInstalled = true,
  String? order = 'notYetFirst',
  String? progress,
  JlptLevel level = JlptLevel.n5,
  MemoryN5Store? n4Store,
  MemoryN5Store? n3Store,
}) async {
  SharedPreferences.setMockInitialValues({
    'language': language,
    'n5_order': ?order,
    ...prefs,
  });
  await tester.runAsync(() async {
    for (final l in JlptLevel.shipped) {
      await N5Deck.load(null, l);
    }
    await CharStrokes.load();
  });
  tester.view.physicalSize = const Size(390, 844) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final settings = await AppSettings.load();
  final store = MemoryN5Store(progress);
  final voice = FakeVoice(installed: voiceInstalled);
  await tester.pumpWidget(
    MainApp(
      settings: settings,
      startPage: menu ? null : level.name,
      startMenu: menu,
      n5Services: N5Services(
        store: store,
        stores: {
          JlptLevel.n4: n4Store ?? MemoryN5Store(),
          JlptLevel.n3: n3Store ?? MemoryN5Store(),
        },
        voice: voice,
        clock: () => DateTime(2027, 1, 10, 9),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (settings: settings, store: store, voice: voice);
}

Future<void> tapKey(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(ValueKey(key)));
  await tester.pumpAndSettle();
}

String frontText(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const ValueKey('n5-front-text'))).data!;

void main() {
  testWidgets(
    'the menu has N5, N4 and N3 Flashcard under Kosakata, marked Baru',
    (tester) async {
      await openN5(tester, menu: true);
      expect(find.text('KOSAKATA'), findsOneWidget);
      expect(find.text('N5 Flashcard'), findsOneWidget);
      expect(find.text('N4 Flashcard'), findsOneWidget);
      expect(find.text('N3 Flashcard'), findsOneWidget);
      expect(find.text('Baru'), findsNWidgets(3));
      await tapKey(tester, 'menu-n5');
      expect(find.widgetWithText(AppBar, 'N5 Flashcard'), findsOneWidget);
      expect(find.byKey(const ValueKey('n5-progress')), findsOneWidget);
      expect(find.text('Mulai belajar'), findsOneWidget);
      expect(
        find.text('0 / ${N5Deck.loaded!.words.length} hafal'),
        findsOneWidget,
      );
    },
  );

  testWidgets('the deck page: progress, defaults, topics with counts', (
    tester,
  ) async {
    await openN5(tester, order: null);
    final total = N5Deck.loaded!.words.length;
    expect(find.text('Semua $total'), findsOneWidget);
    expect(find.textContaining('/ $total hafal'), findsOneWidget);
    expect(find.text('Tidak ada kartu yang menunggu hari ini'), findsOneWidget);
    SegmentedButton<Object?> seg(String key) =>
        tester.widget<SegmentedButton<Object?>>(find.byKey(ValueKey(key)));
    expect(seg('n5-front').selected.single.toString(), 'N5Front.kana');
    expect(
      seg('n5-direction').selected.single.toString(),
      'N5Direction.toMeaning',
    );
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('n5-order-value'))).data,
      'Acak semua',
    );

    // The folded topics open; a chip picks the topic.
    await tester.ensureVisible(find.byKey(const ValueKey('n5-topic-more')));
    await tapKey(tester, 'n5-topic-more');
    await tester.ensureVisible(find.byKey(const ValueKey('n5-topic-ungkapan')));
    await tapKey(tester, 'n5-topic-ungkapan');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('n5_topic'), 'ungkapan');
  });

  testWidgets('a session: kana front, tap flips, Belum and Hafal', (
    tester,
  ) async {
    final app = await openN5(tester, prefs: {'n5_topic': 'kataKerja'});
    await tapKey(tester, 'n5-start');
    expect(find.widgetWithText(AppBar, 'Kata kerja'), findsOneWidget);
    expect(find.text('1 / 20'), findsOneWidget);
    expect(frontText(tester), 'あう');

    // Tapping the front flips.
    await tapKey(tester, 'n5-front');
    expect(find.byKey(const ValueKey('n5-back')), findsOneWidget);
    // The kanji line, one tappable letter per kanji.
    expect(find.byKey(const ValueKey('n5-kanji-line')), findsOneWidget);
    expect(find.text('会'), findsOneWidget);
    expect(find.text('au'), findsOneWidget);
    expect(find.text('bertemu'), findsOneWidget);
    expect(find.text('Ketuk huruf untuk cara menulis'), findsOneWidget);
    expect(
      find.text(
        'Belum: muncul lagi di sesi ini · Hafal: muncul lagi dalam 1 hari',
      ),
      findsOneWidget,
    );

    // The speaker reads the kana.
    await tapKey(tester, 'n5-speak');
    expect(app.voice.spoken, ['あう']);

    // Belum: the next card; 会う comes back later; saved.
    await tapKey(tester, 'n5-not-yet');
    expect(find.text('2 / 21'), findsOneWidget);
    expect(frontText(tester), isNot('あう'));
    expect(app.store.json, contains('"会う|あう":[0,'));

    await tapKey(tester, 'n5-flip');
    await tapKey(tester, 'n5-known');
    expect(find.text('3 / 21'), findsOneWidget);
    await tapKey(tester, 'n5-flip');
    await tapKey(tester, 'n5-known');
    expect(frontText(tester), 'あう', reason: 'Belum card back after two');

    // Back on the deck page the progress moved.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.textContaining('2 / '), findsWidgets);
    expect(find.text('1 kartu Belum menunggu hari ini'), findsOneWidget);
    expect(app.settings.n5.seen, isTrue);
  });

  testWidgets('Tulisan Kanji shows the kanji; kana-only words stay kana', (
    tester,
  ) async {
    await openN5(
      tester,
      prefs: {'n5_front': 'kanji', 'n5_topic': 'kataTunjuk'},
    );
    await tapKey(tester, 'n5-start');
    // The first Kata tunjuk word, あそこ, is written in kana.
    expect(frontText(tester), 'あそこ');
    await tapKey(tester, 'n5-front');
    expect(find.text('BIASA DITULIS KANA'), findsOneWidget);
    expect(find.text('KANJI'), findsNothing);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // A word with kanji in Kanji mode: 会う, the first Kata kerja word (the
    // chips are open: Kata tunjuk is one of the folded topics).
    await tester.ensureVisible(
      find.byKey(const ValueKey('n5-topic-kataKerja')),
    );
    await tapKey(tester, 'n5-topic-kataKerja');
    await tapKey(tester, 'n5-start');
    expect(frontText(tester), '会う');
  });

  testWidgets('Arti -> Jepang asks the meaning; the language switches it', (
    tester,
  ) async {
    final app = await openN5(
      tester,
      prefs: {'n5_direction': 'toJapanese', 'n5_topic': 'kataKerja'},
    );
    await tapKey(tester, 'n5-start');
    expect(frontText(tester), 'bertemu');
    expect(
      find.byKey(const ValueKey('n5-speak')),
      findsNothing,
      reason: 'the voice would tell the answer',
    );
    await tapKey(tester, 'n5-front');
    expect(find.text('会'), findsOneWidget);
    expect(find.byKey(const ValueKey('n5-meaning')), findsOneWidget);

    app.settings.language = AppLanguage.en;
    await tester.pumpAndSettle();
    expect(find.text('to meet'), findsOneWidget);
    expect(find.text('Got it'), findsOneWidget);
  });

  testWidgets('a back letter opens its writing sheet; the row switches', (
    tester,
  ) async {
    await openN5(tester, prefs: {'n5_topic': 'kataKerja'});
    await tapKey(tester, 'n5-start');
    await tapKey(tester, 'n5-front');

    // Kana: あ of あう.
    await tester.tap(find.byKey(const ValueKey('n5-letter-0')));
    await tester.pumpAndSettle();
    Text sheetChar() =>
        tester.widget<Text>(find.byKey(const ValueKey('letter-sheet-char')));
    expect(sheetChar().data, 'あ');
    expect(find.text('Hiragana · 3 goresan'), findsOneWidget);
    expect(find.text('Cara menulis'), findsOneWidget);
    // The row: 会 あ う.
    expect(find.byKey(const ValueKey('letter-row-2')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('letter-row-0')));
    await tester.pumpAndSettle();
    expect(sheetChar().data, '会');
    expect(find.text('Kanji'), findsWidgets);
    expect(find.text('6 goresan · dari 会う'), findsOneWidget);
    await tester.tap(find.text('Coba tulis'));
    await tester.pumpAndSettle();
    expect(find.text('Hapus'), findsOneWidget);
    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();

    // Kanji: 会 on the kanji line.
    await tester.tap(find.byKey(const ValueKey('n5-kanji-0')));
    await tester.pumpAndSettle();
    expect(sheetChar().data, '会');
  });

  testWidgets('the back shows the example; its translation only in id', (
    tester,
  ) async {
    final app = await openN5(tester, prefs: {'n5_topic': 'kataKerja'});
    await tapKey(tester, 'n5-start');
    await tapKey(tester, 'n5-front');
    // 会う: the JTC example and its Indonesian, under the meaning.
    expect(find.text('CONTOH'), findsOneWidget);
    expect(find.text('駅で友達に会います。'), findsOneWidget);
    expect(find.text('Saya akan bertemu teman di stasiun.'), findsOneWidget);
    // Its small speaker reads the sentence.
    await tester.ensureVisible(find.byKey(const ValueKey('n5-example-speak')));
    await tapKey(tester, 'n5-example-speak');
    expect(app.voice.spoken, ['駅で友達に会います。']);

    // English: the Japanese sentence only (no English translation).
    app.settings.language = AppLanguage.en;
    await tester.pumpAndSettle();
    expect(find.text('EXAMPLE'), findsOneWidget);
    expect(find.text('駅で友達に会います。'), findsOneWidget);
    expect(find.byKey(const ValueKey('n5-example-id')), findsNothing);
    expect(find.text('to meet'), findsOneWidget);
  });

  testWidgets('other readings show as "juga"', (tester) async {
    // Every Angka word but 四 is known for today: the session is 四 alone.
    final deck = N5Deck.fromJson(
      File('assets/n5/deck.json').readAsStringSync(),
    );
    final seeded = N5Progress();
    for (final w in deck.of(N5Topic.angka)) {
      if (w.key == '四|よん') continue;
      seeded.answer(w, known: true, today: n5Day(DateTime(2027, 1, 10, 9)));
    }
    await openN5(
      tester,
      prefs: {'n5_topic': 'angka'},
      progress: seeded.toJson(),
    );
    await tapKey(tester, 'n5-start');
    expect(frontText(tester), 'よん');
    await tapKey(tester, 'n5-front');
    expect(find.text('juga: し'), findsOneWidget);
  });

  testWidgets('no Japanese voice: a sheet tells how to add one', (
    tester,
  ) async {
    await openN5(tester, voiceInstalled: false);
    await tapKey(tester, 'n5-start');
    await tapKey(tester, 'n5-speak');
    expect(find.byKey(const ValueKey('n5-voice-sheet')), findsOneWidget);
    expect(find.text('Suara Jepang belum ada di HP ini'), findsOneWidget);
    await tester.tap(find.text('Mengerti'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('n5-voice-sheet')), findsNothing);
  });

  testWidgets('the end of a session', (tester) async {
    // Every Keluarga word but three is known (due tomorrow): one short
    // session finishes the topic for today.
    final deck = N5Deck.fromJson(
      File('assets/n5/deck.json').readAsStringSync(),
    );
    final family = deck.of(N5Topic.keluarga);
    final seeded = N5Progress();
    for (final w in family.skip(3)) {
      seeded.answer(w, known: true, today: n5Day(DateTime(2027, 1, 10, 9)));
    }
    await openN5(
      tester,
      prefs: {'n5_topic': 'keluarga'},
      progress: seeded.toJson(),
    );
    await tapKey(tester, 'n5-start');
    const count = 3;
    for (var i = 0; i < count; i++) {
      await tapKey(tester, 'n5-flip');
      await tapKey(tester, 'n5-known');
    }
    expect(find.byKey(const ValueKey('n5-done')), findsOneWidget);
    expect(find.text('$count kata hafal · 0 kata belum'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('n5-done-again')),
      findsNothing,
      reason: 'every card of the topic is known for today',
    );
    await tapKey(tester, 'n5-done-back');
    expect(find.byKey(const ValueKey('n5-nothing-today')), findsOneWidget);
    expect(
      tester
          .widget<ButtonStyleButton>(find.byKey(const ValueKey('n5-start')))
          .enabled,
      isFalse,
    );
  });
}
