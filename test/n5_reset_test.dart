import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_flow/main.dart';
import 'package:japanese_flow/n5/char_strokes.dart';
import 'package:japanese_flow/n5/n5_controller.dart';
import 'package:japanese_flow/n5/n5_deck.dart';
import 'package:japanese_flow/n5/n5_progress.dart';
import 'package:japanese_flow/n5/n5_settings.dart';
import 'package:japanese_flow/n5/n5_store.dart';
import 'package:japanese_flow/n5/n5_voice.dart';
import 'package:japanese_flow/n5/n5_word.dart';
import 'package:japanese_flow/settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeVoice implements N5Voice {
  @override
  Future<bool> speak(String kana) async => true;
}

final _now = DateTime(2027, 1, 10, 9);
final _today = n5Day(_now);

/// Saved progress: 12 Hafal + 3 Belum in Makanan & minuman, 20 Hafal + 4
/// Belum in Kata kerja, plus a key of a word no longer in the deck.
String _seed(N5Deck deck) {
  final p = N5Progress();
  void mark(N5Topic t, int known, int notYet) {
    final words = deck.of(t);
    for (final w in words.take(known)) {
      // Hafal today: due tomorrow, so only the Belum cards wait.
      p.answer(w, known: true, today: _today);
    }
    for (final w in words.skip(known).take(notYet)) {
      p.answer(w, known: false, today: _today);
    }
  }

  mark(N5Topic.makanan, 12, 3);
  mark(N5Topic.kataKerja, 20, 4);
  final map = jsonDecode(p.toJson()) as Map<String, dynamic>;
  (map['cards'] as Map<String, dynamic>)['gone|ない'] = [2, _today + 3];
  return jsonEncode(map);
}

N5Progress _saved(MemoryN5Store store) => N5Progress.fromJson(store.json!);

int _known(N5Progress p, N5Deck deck, [N5Topic? t]) => p.knownCount(deck.of(t));

Future<N5Deck> _deck(WidgetTester tester) async {
  await tester.runAsync(() async {
    await N5Deck.load();
    await CharStrokes.load();
  });
  return N5Deck.loaded!;
}

/// The app on the N5 page with the seeded progress.
Future<MemoryN5Store> _open(
  WidgetTester tester, {
  String language = 'id',
  N5Topic? topic,
}) async {
  final deck = await _deck(tester);
  SharedPreferences.setMockInitialValues({
    'language': language,
    'n5_seen': true,
    'n5_front': 'kanji',
    if (topic != null) 'n5_topic': topic.name,
  });
  tester.view.physicalSize = const Size(390, 844) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final settings = await AppSettings.load();
  final store = MemoryN5Store(_seed(deck));
  await tester.pumpWidget(
    MainApp(
      settings: settings,
      startPage: 'n5',
      n5Services: N5Services(
        store: store,
        voice: FakeVoice(),
        clock: () => _now,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return store;
}

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(ValueKey(key)));
  await tester.pumpAndSettle();
}

Future<void> _openDialog(WidgetTester tester) async {
  await _tap(tester, 'n5-progress-menu');
  await _tap(tester, 'n5-reset-item');
}

String _countsText(WidgetTester tester, String scope) =>
    tester.widget<Text>(find.byKey(ValueKey('n5-reset-$scope-counts'))).data!;

/// Lets the snack bar time out, so no timer is left at the end.
Future<void> _settleSnackBar(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

void main() {
  group('N5Progress reset', () {
    N5Word w(int i, N5Topic t) => N5Word(
      word: 'w$i',
      kana: 'か$i',
      romaji: 'ka$i',
      topic: t,
      en: 'en$i',
      id: 'id$i',
    );
    final food = [for (var i = 0; i < 5; i++) w(i, N5Topic.makanan)];
    final verbs = [for (var i = 5; i < 10; i++) w(i, N5Topic.kataKerja)];

    test('a topic reset leaves the other topics as they were', () {
      final p = N5Progress();
      for (final x in [...food, ...verbs]) {
        p.answer(x, known: true, today: 100);
      }
      p.answer(verbs[0], known: true, today: 101);
      p.answer(verbs[1], known: false, today: 101);
      p.reset(food);
      for (final x in food) {
        expect(p.of(x), isNull, reason: 'new again: Belum, no day, step 0');
      }
      expect(p.fresh(food), food);
      expect(p.waiting(food, 200), 0);
      expect(p.of(verbs[0])!.step, 2);
      expect(p.of(verbs[0])!.due, 104);
      expect(p.of(verbs[1])!.known, isFalse);
      expect(p.knownCount(verbs), 4);
    });

    test('reset all clears everything, also old keys', () {
      final p = N5Progress.fromJson(
        '{"v":1,"cards":{"w0|か0":[1,5],"gone|ない":[3,9]}}',
      );
      p.resetAll();
      expect(p.isEmpty, isTrue);
      expect(N5Progress.fromJson(p.toJson()).isEmpty, isTrue);
    });
  });

  group('N5Controller.resetProgress', () {
    Future<(N5Controller, MemoryN5Store, N5Deck)> controller(
      WidgetTester tester,
    ) async {
      final deck = await _deck(tester);
      SharedPreferences.setMockInitialValues({});
      final settings = N5Settings(await SharedPreferences.getInstance());
      final store = MemoryN5Store(_seed(deck));
      final c = N5Controller(
        settings: settings,
        services: N5Services(
          store: store,
          voice: FakeVoice(),
          clock: () => _now,
        ),
      );
      await tester.runAsync(() => c.load(rootBundle));
      return (c, store, deck);
    }

    testWidgets('a topic: saved, other topics intact, survives a reload', (
      tester,
    ) async {
      final (c, store, deck) = await controller(tester);
      var notified = 0;
      c.addListener(() => notified++);
      final n = await tester.runAsync(() => c.resetProgress(N5Topic.makanan));
      expect(n, deck.of(N5Topic.makanan).length);
      expect(notified, greaterThan(0));
      expect(_known(c.progress!, deck, N5Topic.makanan), 0);
      expect(c.progress!.waiting(deck.of(N5Topic.makanan), c.today), 0);
      // Saved: a fresh load of the store sees the same.
      final back = _saved(store);
      expect(_known(back, deck, N5Topic.makanan), 0);
      expect(back.notYet(deck.of(N5Topic.makanan)), isEmpty);
      expect(_known(back, deck, N5Topic.kataKerja), 20);
      expect(back.notYet(deck.of(N5Topic.kataKerja)).length, 4);
      expect(back.toJson(), contains('gone|ない'));
    });

    testWidgets('all: nothing saved is left', (tester) async {
      final (c, store, deck) = await controller(tester);
      final n = await tester.runAsync(() => c.resetProgress(null));
      expect(n, deck.words.length);
      expect(c.progress!.isEmpty, isTrue);
      expect(_saved(store).isEmpty, isTrue);
    });

    testWidgets('an open session does not bring the old state back', (
      tester,
    ) async {
      final (c, store, deck) = await controller(tester);
      final session = c.newSession();
      final first = session.current!;
      c.answer(first, known: true);
      session.answer(known: true);
      await tester.runAsync(() => c.resetProgress(null));
      // The session goes on: its next answer saves only that answer.
      final next = session.current!;
      c.answer(next, known: false);
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      final saved = _saved(store);
      expect(saved.of(first), isNull);
      expect(saved.of(next)!.known, isFalse);
      expect(saved.knownCount(deck.words), 0);
      expect(saved.notYet(deck.words), [next]);
    });
  });

  group('the reset on the N5 page', () {
    testWidgets('the ⋯ menu item opens the dialog', (tester) async {
      await _open(tester);
      await _tap(tester, 'n5-progress-menu');
      expect(find.text('Atur ulang progres…'), findsOneWidget);
      await _tap(tester, 'n5-reset-item');
      expect(find.byKey(const ValueKey('n5-reset-dialog')), findsOneWidget);
      expect(find.text('Atur ulang progres?'), findsOneWidget);
      expect(
        find.text(
          'Kartu yang dipilih kembali menjadi Belum dan jadwal ulangnya '
          'dihapus. Pengaturan kartu tidak berubah. Tidak bisa dibatalkan.',
        ),
        findsOneWidget,
      );
      expect(find.text('Batal'), findsOneWidget);
      expect(find.text('Atur ulang'), findsOneWidget);
    });

    testWidgets('Semua chosen: only "Semua kartu", with its counts', (
      tester,
    ) async {
      await _open(tester);
      final total = N5Deck.loaded!.words.length;
      await _openDialog(tester);
      expect(find.byKey(const ValueKey('n5-reset-topic')), findsNothing);
      expect(find.text('Semua kartu'), findsOneWidget);
      expect(_countsText(tester, 'all'), '$total kartu · 32 hafal');
      final group = tester.widget<RadioGroup<Object?>>(
        find.byWidgetPredicate((w) => w is RadioGroup),
      );
      expect(group.groupValue.toString(), 'N5ResetScope.all');
    });

    testWidgets('a topic chosen: the topic (default) and all, with counts', (
      tester,
    ) async {
      await _open(tester, topic: N5Topic.makanan);
      final deck = N5Deck.loaded!;
      final food = deck.of(N5Topic.makanan).length;
      await _openDialog(tester);
      expect(find.text('Topik ini: Makanan & minuman'), findsOneWidget);
      expect(find.text('Semua kartu'), findsOneWidget);
      expect(_countsText(tester, 'topic'), '$food kartu · 12 hafal');
      expect(
        _countsText(tester, 'all'),
        '${deck.words.length} kartu · 32 hafal',
      );
      final group = tester.widget<RadioGroup<Object?>>(
        find.byWidgetPredicate((w) => w is RadioGroup),
      );
      expect(group.groupValue.toString(), 'N5ResetScope.topic');
    });

    testWidgets('Batal changes nothing', (tester) async {
      final store = await _open(tester, topic: N5Topic.makanan);
      final before = store.json;
      await _openDialog(tester);
      await _tap(tester, 'n5-reset-cancel');
      expect(find.byKey(const ValueKey('n5-reset-dialog')), findsNothing);
      expect(store.json, before);
      expect(
        find.text('32 / ${N5Deck.loaded!.words.length} hafal'),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('n5-reset-done')), findsNothing);
    });

    testWidgets('Atur ulang on a topic: card updates, message, saved', (
      tester,
    ) async {
      final store = await _open(tester, topic: N5Topic.makanan);
      final deck = N5Deck.loaded!;
      final food = deck.of(N5Topic.makanan).length;
      expect(
        find.text('32 / ${N5Deck.loaded!.words.length} hafal'),
        findsOneWidget,
      );
      expect(find.text('7 kartu Belum menunggu hari ini'), findsOneWidget);
      await _openDialog(tester);
      await _tap(tester, 'n5-reset-confirm');
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('n5-reset-dialog')), findsNothing);
      // 32 - 12 Hafal; 7 - 3 Belum waiting.
      expect(find.text('20 / ${deck.words.length} hafal'), findsOneWidget);
      expect(find.text('4 kartu Belum menunggu hari ini'), findsOneWidget);
      expect(
        find.text('Progres Makanan & minuman diatur ulang ($food kartu)'),
        findsOneWidget,
      );
      // The page's choices stay.
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('n5_topic'), 'makanan');
      expect(prefs.getString('n5_front'), 'kanji');
      final saved = _saved(store);
      expect(_known(saved, deck, N5Topic.makanan), 0);
      expect(_known(saved, deck, N5Topic.kataKerja), 20);
      await _settleSnackBar(tester);
    });

    testWidgets('all cards from a topic, in English', (tester) async {
      final store = await _open(tester, language: 'en', topic: N5Topic.makanan);
      final total = N5Deck.loaded!.words.length;
      await _openDialog(tester);
      expect(find.text('Reset progress?'), findsOneWidget);
      expect(find.text('This topic: Food & drink'), findsOneWidget);
      expect(_countsText(tester, 'all'), '$total cards · 32 known');
      await _tap(tester, 'n5-reset-all');
      await _tap(tester, 'n5-reset-confirm');
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();
      expect(find.text('0 / $total known'), findsOneWidget);
      expect(find.text('No cards waiting today'), findsOneWidget);
      expect(
        find.text('Progress reset for all cards ($total cards)'),
        findsOneWidget,
      );
      expect(_saved(store).isEmpty, isTrue);
      await _settleSnackBar(tester);
    });
  });
}
