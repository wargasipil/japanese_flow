import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_flow/n5/jlpt_level.dart';
import 'package:japanese_flow/n5/n5_controller.dart';
import 'package:japanese_flow/n5/n5_deck.dart';
import 'package:japanese_flow/n5/n5_progress.dart';
import 'package:japanese_flow/n5/n5_settings.dart';
import 'package:japanese_flow/n5/n5_store.dart';
import 'package:japanese_flow/n5/n5_word.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'n5_page_test.dart' show frontText, openN5, tapKey;

/// Resume (1.4.1): each level keeps its unfinished session in its own
/// progress file; Lanjutkan opens the exact card, front side up.
void main() {
  final today = DateTime(2027, 1, 10, 9);

  /// A controller of [level] on [stores] (one shared settings object), loaded.
  Future<N5Controller> controller(
    WidgetTester tester,
    N5Settings settings,
    Map<JlptLevel, MemoryN5Store> stores, {
    JlptLevel level = JlptLevel.n5,
  }) async {
    final c = N5Controller(
      settings: settings,
      level: level,
      services: N5Services(stores: stores, clock: () => today),
    );
    await tester.runAsync(() => c.load(rootBundle));
    return c;
  }

  Future<N5Settings> settings([Map<String, Object> prefs = const {}]) async {
    SharedPreferences.setMockInitialValues({
      'n5_order': 'notYetFirst',
      ...prefs,
    });
    return N5Settings(await SharedPreferences.getInstance());
  }

  Map<JlptLevel, MemoryN5Store> stores() => {
    for (final l in JlptLevel.shipped) l: MemoryN5Store(),
  };

  /// Lets the queued store writes finish.
  Future<void> saved(WidgetTester tester) =>
      tester.runAsync(() => Future<void>.delayed(Duration.zero));

  Map<String, dynamic>? savedSession(MemoryN5Store store) =>
      (jsonDecode(store.json!) as Map<String, dynamic>)['session']
          as Map<String, dynamic>?;

  group('the open session', () {
    testWidgets('persists across a controller rebuild', (tester) async {
      final s = await settings();
      final st = stores();
      final c = await controller(tester, s, st);
      final session = c.newSession();
      expect(c.openSession, same(session));
      c.answer(session.current!, known: true, session: session);
      c.answer(session.current!, known: false, session: session);
      await saved(tester);
      expect(session.answered, 2);
      final current = session.current!.key;

      // A new controller on the same store (the app was closed).
      final again = await controller(tester, s, st);
      final open = again.openSession!;
      expect(open.answered, 2);
      expect(open.total, session.total);
      expect(open.current!.key, current);
      expect(open.toJson(), session.toJson());
      expect(open.knownCount, 1);
      expect(open.notYetCount, 1);
      // The answers were saved once each (not again on restore).
      expect(again.progress!.toJson(), c.progress!.toJson());
    });

    testWidgets('each level keeps its own', (tester) async {
      final s = await settings();
      final st = stores();
      final n5 = await controller(tester, s, st);
      final n4 = await controller(tester, s, st, level: JlptLevel.n4);
      final session = n5.newSession();
      n5.answer(session.current!, known: true, session: session);
      await saved(tester);
      expect(n4.openSession, isNull);
      expect(st[JlptLevel.n4]!.json, isNull);
      final s4 = n4.newSession();
      await saved(tester);
      expect(savedSession(st[JlptLevel.n4]!)!['queue'], s4.toJson()['queue']);
      // N5's is untouched by N4's.
      expect(savedSession(st[JlptLevel.n5]!)!['answered'], 1);
      expect(n5.openSession, same(session));
    });

    testWidgets('finishing every card clears it', (tester) async {
      final s = await settings();
      final st = stores();
      final c = await controller(tester, s, st);
      final session = c.newSession();
      while (!session.done) {
        c.answer(session.current!, known: true, session: session);
      }
      await saved(tester);
      expect(c.openSession, isNull);
      expect(savedSession(st[JlptLevel.n5]!), isNull);
    });

    testWidgets('a topic or Urutan change clears it (that level only)', (
      tester,
    ) async {
      final s = await settings();
      final st = stores();
      final n5 = await controller(tester, s, st);
      final n4 = await controller(tester, s, st, level: JlptLevel.n4);
      n5.newSession();
      n4.newSession();
      n5.topic = N5Topic.keluarga;
      await saved(tester);
      expect(n5.openSession, isNull);
      expect(savedSession(st[JlptLevel.n5]!), isNull);
      expect(n4.openSession, isNotNull, reason: 'N4 has its own topic');

      // Back to Semua does not bring it back.
      n5.topic = null;
      expect(n5.openSession, isNull);

      // Urutan is shared: every level's session ends.
      n5.newSession();
      s.order = N5Order.shuffle;
      await saved(tester);
      expect(n5.openSession, isNull);
      expect(n4.openSession, isNull);
      expect(savedSession(st[JlptLevel.n4]!), isNull);
    });

    testWidgets('a reset (topic or all) clears it', (tester) async {
      final s = await settings({'n5_topic': 'keluarga'});
      final st = stores();
      final c = await controller(tester, s, st);
      final session = c.newSession();
      c.answer(session.current!, known: true, session: session);
      await tester.runAsync(() => c.resetProgress(N5Topic.keluarga));
      expect(c.openSession, isNull);
      expect(savedSession(st[JlptLevel.n5]!), isNull);
      c.newSession();
      await tester.runAsync(() => c.resetProgress(null));
      expect(c.openSession, isNull);
      expect(savedSession(st[JlptLevel.n5]!), isNull);
    });

    testWidgets('Mulai sesi baru drops it; its answers stay', (tester) async {
      final s = await settings();
      final st = stores();
      final c = await controller(tester, s, st);
      final session = c.newSession();
      final first = session.current!;
      c.answer(first, known: true, session: session);
      c.dropSession();
      await saved(tester);
      expect(c.openSession, isNull);
      expect(savedSession(st[JlptLevel.n5]!), isNull);
      expect(c.progress!.of(first)!.known, isTrue);
    });

    testWidgets('words gone from the deck are dropped; none left = none', (
      tester,
    ) async {
      final deck = await tester.runAsync(() => N5Deck.load(rootBundle));
      final words = deck!.words;
      String file(List<String> queue) =>
          (N5Progress()
                ..savedSession = {
                  'topic': null,
                  'order': 'notYetFirst',
                  'queue': queue,
                  'answered': 4,
                  'known': ['gone|ない', words[0].key],
                  'notYet': <String>[],
                })
              .toJson();

      final s = await settings();
      final st = stores();
      st[JlptLevel.n5]!.json = file([
        'gone|ない',
        words[1].key,
        'old|ふるい',
        words[2].key,
      ]);
      final c = await controller(tester, s, st);
      final open = c.openSession!;
      expect(open.current, words[1]);
      expect(open.answered, 4);
      expect(open.total, 6);

      final st2 = stores();
      st2[JlptLevel.n5]!.json = file(['gone|ない', 'old|ふるい']);
      final c2 = await controller(tester, s, st2);
      expect(c2.openSession, isNull);
    });

    testWidgets('a saved session of another topic or Urutan is dropped', (
      tester,
    ) async {
      final s = await settings();
      final st = stores();
      final c = await controller(tester, s, st);
      final session = c.newSession();
      await saved(tester);
      final json = st[JlptLevel.n5]!.json!;
      final other = await settings({'n5_order': 'shuffle'});
      final st2 = stores();
      st2[JlptLevel.n5]!.json = json;
      expect((await controller(tester, other, st2)).openSession, isNull);
      expect(session.done, isFalse);
    });
  });

  group('the deck page', () {
    testWidgets('back keeps the session: Lanjutkan opens the same card, '
        'front side', (tester) async {
      final app = await openN5(tester);
      expect(find.text('Mulai belajar'), findsOneWidget);
      expect(find.byKey(const ValueKey('n5-new-session')), findsNothing);
      await tapKey(tester, 'n5-start');
      for (var i = 0; i < 2; i++) {
        await tapKey(tester, 'n5-flip');
        await tapKey(tester, 'n5-known');
      }
      final third = frontText(tester);
      // Left on its back side.
      await tapKey(tester, 'n5-flip');
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(find.text('Lanjutkan · 3/20'), findsOneWidget);
      final line = tester.widget<Text>(
        find.byKey(const ValueKey('n5-resume-line')),
      );
      expect(
        line.textSpan!.toPlainText(),
        'Sesi belum selesai: kartu 3 dari 20 · $third',
      );
      expect(find.text('Mulai sesi baru'), findsOneWidget);
      expect(app.store.json, contains('"session"'));

      await tapKey(tester, 'n5-start');
      expect(find.byKey(const ValueKey('n5-front')), findsOneWidget);
      expect(frontText(tester), third);
      expect(find.text('3 / 20'), findsOneWidget);
    });

    testWidgets('Mulai sesi baru starts a new set', (tester) async {
      await openN5(tester);
      await tapKey(tester, 'n5-start');
      final first = frontText(tester);
      await tapKey(tester, 'n5-flip');
      await tapKey(tester, 'n5-known');
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Lanjutkan · 2/20'), findsOneWidget);

      await tapKey(tester, 'n5-new-session');
      expect(find.text('1 / 20'), findsOneWidget);
      expect(frontText(tester), isNot(first), reason: 'first is Hafal now');
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Lanjutkan · 1/20'), findsOneWidget);
    });

    testWidgets('a session saved by an earlier run shows as Lanjutkan', (
      tester,
    ) async {
      final deck = await tester.runAsync(() => N5Deck.load(rootBundle));
      final words = deck!.words;
      final session = N5Session(
        words.skip(100).take(20).toList(),
        order: N5Order.notYetFirst,
      )..answer(known: true);
      final progress = N5Progress()
        ..answer(words[100], known: true, today: n5Day(DateTime(2027, 1, 10)))
        ..savedSession = session.toJson();
      await openN5(tester, progress: progress.toJson(), language: 'en');
      expect(find.text('Continue · 2/20'), findsOneWidget);
      expect(find.text('Start a new session'), findsOneWidget);
      await tapKey(tester, 'n5-start');
      expect(frontText(tester), words[101].kana);
    });
  });
}
