import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_flow/n5/n5_progress.dart';
import 'package:japanese_flow/n5/n5_settings.dart';
import 'package:japanese_flow/n5/n5_store.dart';
import 'package:japanese_flow/n5/n5_word.dart';
import 'package:shared_preferences/shared_preferences.dart';

N5Word _w(int i, [N5Topic topic = N5Topic.benda]) => N5Word(
  word: 'w$i',
  kana: 'か$i',
  romaji: 'ka$i',
  topic: topic,
  en: 'en$i',
  id: 'id$i',
);

void main() {
  final words = [for (var i = 0; i < 30; i++) _w(i)];
  final day0 = n5Day(DateTime(2027, 1, 10, 9));

  test('days follow local midnight', () {
    expect(n5Day(DateTime(2027, 1, 10, 23, 59)), day0);
    expect(n5Day(DateTime(2027, 1, 11, 0, 1)), day0 + 1);
    expect(n5Day(DateTime(2027, 3, 1)) - n5Day(DateTime(2027, 2, 28)), 1);
  });

  test('Hafal steps up 1, 3, 7, 14, 30, 60 days; Belum resets', () {
    final p = N5Progress();
    final w = words.first;
    var today = day0;
    final seen = <int>[];
    for (var i = 0; i < 8; i++) {
      expect(p.nextInterval(w), n5Intervals[min(i, 5)]);
      p.answer(w, known: true, today: today);
      seen.add(p.of(w)!.due - today);
      today = p.of(w)!.due;
    }
    expect(seen, [1, 3, 7, 14, 30, 60, 60, 60]);
    expect(p.knownCount(words), 1);

    p.answer(w, known: false, today: today);
    expect(p.of(w)!.step, 0);
    expect(p.of(w)!.due, today);
    expect(p.knownCount(words), 0);
    expect(p.nextInterval(w), 1);
  });

  test('due and waiting counts move with the clock', () {
    final p = N5Progress();
    p.answer(words[0], known: true, today: day0); // due day0 + 1
    p.answer(words[1], known: true, today: day0);
    p.answer(words[1], known: true, today: day0 + 1); // due day0 + 4
    p.answer(words[2], known: false, today: day0); // Belum: waits now
    expect(p.waiting(words, day0), 1);
    expect(p.due(words, day0), isEmpty);
    expect(p.due(words, day0 + 1), [words[0]]);
    expect(p.waiting(words, day0 + 1), 2);
    expect(p.due(words, day0 + 4), [words[0], words[1]]);
    expect(p.waiting(words, day0 + 4), 3);
  });

  test('a session: due first, then Belum, then new in list order, max 20', () {
    final p = N5Progress();
    p.answer(words[10], known: false, today: day0);
    p.answer(words[20], known: true, today: day0 - 5); // due long ago
    final s = p.session(words, today: day0);
    expect(s.length, n5SessionSize);
    expect(s[0], words[20]);
    expect(s[1], words[10]);
    expect(s.sublist(2, 5), [words[0], words[1], words[2]]);
    expect(s.toSet().length, s.length);
  });

  test('shuffle takes the same kinds of cards in random order', () {
    final p = N5Progress();
    p.answer(words[10], known: false, today: day0);
    final s = p.session(
      words,
      today: day0,
      order: N5Order.shuffle,
      random: Random(1),
    );
    expect(s.length, n5SessionSize);
    expect(s, contains(words[10]));
    expect(
      s.take(5).toList(),
      isNot([words[10], words[0], words[1], words[2], words[3]]),
    );
  });

  test('nothing to study when every card is known and not due', () {
    final p = N5Progress();
    final few = words.take(3).toList();
    for (final w in few) {
      p.answer(w, known: true, today: day0);
    }
    expect(p.session(few, today: day0), isEmpty);
    expect(p.session(few, today: day0 + 1), few);
  });

  test('Belum puts the card back a few cards later in the session', () {
    final s = N5Session(words.take(5).toList());
    expect(s.current, words[0]);
    s.answer(known: false);
    expect(s.total, 6);
    expect([s.current], [words[1]]);
    s.answer(known: true);
    s.answer(known: true);
    expect(s.current, words[0], reason: 'back after two other cards');
    s.answer(known: true);
    s.answer(known: true);
    s.answer(known: true);
    expect(s.done, isTrue);
    expect(s.answered, 6);
    expect(s.knownCount, 5);
    expect(s.notYetCount, 1);

    final last = N5Session([words[0]]);
    last.answer(known: false);
    expect(last.current, words[0], reason: 'the only card comes back');
  });

  test('progress survives a save and load', () async {
    final p = N5Progress();
    p.answer(words[0], known: true, today: day0);
    p.answer(words[1], known: false, today: day0);
    final store = MemoryN5Store();
    await store.save(p.toJson());
    final back = N5Progress.fromJson((await store.load())!);
    expect(back.of(words[0])!.due, day0 + 1);
    expect(back.of(words[1])!.known, isFalse);
    expect(back.of(words[2]), isNull);
  });

  test(
    'page settings: defaults Kana, Jepang -> Arti, Acak semua; kept',
    () async {
      SharedPreferences.setMockInitialValues({});
      var settings = N5Settings(await SharedPreferences.getInstance());
      expect(settings.front, N5Front.kana);
      expect(settings.direction, N5Direction.toMeaning);
      expect(settings.order, N5Order.shuffle);
      expect(settings.topic, isNull);
      expect(settings.seen, isFalse);

      var changes = 0;
      settings.addListener(() => changes++);
      settings
        ..front = N5Front.kanji
        ..direction = N5Direction.toJapanese
        ..order = N5Order.reviewsFirst
        ..topic = N5Topic.waktu
        ..markSeen();
      expect(changes, 5);

      settings = N5Settings(await SharedPreferences.getInstance());
      expect(settings.front, N5Front.kanji);
      expect(settings.direction, N5Direction.toJapanese);
      expect(settings.order, N5Order.reviewsFirst);
      expect(settings.topic, N5Topic.waktu);
      expect(settings.seen, isTrue);
      settings.topic = null;
      expect(settings.topic, isNull);
    },
  );
}
