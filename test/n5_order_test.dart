import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_flow/n5/n5_progress.dart';
import 'package:japanese_flow/n5/n5_settings.dart';
import 'package:japanese_flow/n5/n5_word.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'n5_page_test.dart' show openN5, tapKey;

N5Word _w(int i) => N5Word(
  word: 'w$i',
  kana: 'か$i',
  romaji: 'ka$i',
  topic: N5Topic.benda,
  en: 'en$i',
  id: 'id$i',
);

void main() {
  final words = [for (var i = 0; i < 40; i++) _w(i)];
  final day0 = n5Day(DateTime(2027, 1, 10, 9));

  /// Two due reviews (the older one first), two Belum cards, the rest new.
  N5Progress progress() => N5Progress()
    ..answer(words[30], known: true, today: day0 - 3) // due day0 - 2
    ..answer(words[25], known: true, today: day0 - 7) // due day0 - 6
    ..answer(words[12], known: false, today: day0)
    ..answer(words[5], known: false, today: day0);
  final reviews = [words[25], words[30], words[5], words[12]];
  final listNew = [
    for (final w in words)
      if (!reviews.contains(w)) w,
  ].take(n5SessionSize - reviews.length).toList();

  group('order settings', () {
    Future<N5Order> stored(Map<String, Object> prefs) async {
      SharedPreferences.setMockInitialValues(prefs);
      return N5Settings(await SharedPreferences.getInstance()).order;
    }

    test('never chosen: Acak semua', () async {
      expect(await stored({}), N5Order.shuffle);
    });

    test('old values: Belum dulu is Urutan daftar, Acak stays', () async {
      expect(await stored({'n5_order': 'notYetFirst'}), N5Order.notYetFirst);
      expect(await stored({'n5_order': 'shuffle'}), N5Order.shuffle);
      expect(await stored({'n5_order': 'reviewsFirst'}), N5Order.reviewsFirst);
      expect(await stored({'n5_order': 'unknown'}), N5Order.shuffle);
    });

    test('the stored names stay stable', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settings = N5Settings(prefs);
      for (final (order, name) in [
        (N5Order.shuffle, 'shuffle'),
        (N5Order.reviewsFirst, 'reviewsFirst'),
        (N5Order.notYetFirst, 'notYetFirst'),
      ]) {
        settings.order = order;
        expect(prefs.getString('n5_order'), name);
      }
    });
  });

  group('session order', () {
    test('Urutan daftar: reviews in order, then new words in list order', () {
      final s = progress().session(
        words,
        today: day0,
        order: N5Order.notYetFirst,
        random: Random(3),
      );
      expect(s, [...reviews, ...listNew]);
    });

    test('Ulangan dulu: reviews first in order, new words at random', () {
      for (final seed in [1, 2, 3]) {
        final s = progress().session(
          words,
          today: day0,
          order: N5Order.reviewsFirst,
          random: Random(seed),
        );
        expect(s.length, n5SessionSize);
        expect(s.take(4), reviews, reason: 'due oldest first, then Belum');
        final fresh = s.skip(4).toList();
        expect(fresh.toSet().length, fresh.length);
        expect(fresh.any(reviews.contains), isFalse);
        expect(fresh, isNot(listNew), reason: 'seed $seed');
        // Random new words come from the whole deck, not only the first 16.
        expect(fresh.any((w) => !listNew.contains(w)), isTrue);
      }
    });

    test('Acak semua: the same kinds of cards, mixed', () {
      final s = progress().session(
        words,
        today: day0,
        order: N5Order.shuffle,
        random: Random(1),
      );
      expect(s.length, n5SessionSize);
      expect(s.toSet().containsAll(reviews), isTrue);
      expect(s.take(4).toList(), isNot(reviews));
      final positions = [for (final r in reviews) s.indexOf(r)];
      expect(positions.any((p) => p >= 4), isTrue, reason: 'reviews mixed');
    });
  });

  group('the Urutan row and sheet', () {
    String rowValue(WidgetTester tester) =>
        tester.widget<Text>(find.byKey(const ValueKey('n5-order-value'))).data!;

    testWidgets('the row shows the current choice', (tester) async {
      await openN5(tester, order: 'notYetFirst');
      expect(find.text('Urutan'), findsOneWidget);
      expect(rowValue(tester), 'Urutan daftar');
    });

    testWidgets('the sheet lists three choices; a pick is kept', (
      tester,
    ) async {
      await openN5(tester, order: null);
      expect(rowValue(tester), 'Acak semua');
      await tester.ensureVisible(find.byKey(const ValueKey('n5-order')));
      await tapKey(tester, 'n5-order');
      expect(find.byKey(const ValueKey('n5-order-sheet')), findsOneWidget);
      expect(find.text('Urutan kartu'), findsOneWidget);
      expect(find.text('Berlaku untuk sesi berikutnya.'), findsOneWidget);
      expect(find.text('Bawaan'), findsOneWidget);
      for (final name in ['shuffle', 'reviewsFirst', 'notYetFirst']) {
        expect(find.byKey(ValueKey('n5-order-$name')), findsOneWidget);
      }
      final radios = tester.widgetList<RadioGroup<N5Order>>(
        find.byType(RadioGroup<N5Order>),
      );
      expect(radios.single.groupValue, N5Order.shuffle);

      await tapKey(tester, 'n5-order-reviewsFirst');
      expect(find.byKey(const ValueKey('n5-order-sheet')), findsNothing);
      expect(rowValue(tester), 'Ulangan dulu, kata baru acak');
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('n5_order'), 'reviewsFirst');

      // Again, with the radio itself.
      await tapKey(tester, 'n5-order');
      await tester.tap(
        find.descendant(
          of: find.byKey(const ValueKey('n5-order-notYetFirst')),
          matching: find.byType(Radio<N5Order>),
        ),
      );
      await tester.pumpAndSettle();
      expect(rowValue(tester), 'Urutan daftar');
      expect(prefs.getString('n5_order'), 'notYetFirst');
    });

    testWidgets('English texts', (tester) async {
      await openN5(tester, language: 'en', order: null);
      expect(rowValue(tester), 'Shuffle all');
      await tester.ensureVisible(find.byKey(const ValueKey('n5-order')));
      await tapKey(tester, 'n5-order');
      expect(find.text('Card order'), findsOneWidget);
      expect(find.text('Reviews first, new words shuffled'), findsOneWidget);
      expect(find.text('List order'), findsOneWidget);
      expect(find.text('Default'), findsOneWidget);
    });
  });
}
