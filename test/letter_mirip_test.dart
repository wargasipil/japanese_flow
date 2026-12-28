import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_flow/l10n/app_localizations.dart';
import 'package:japanese_flow/mirip/mirip_card.dart';
import 'package:japanese_flow/mirip/mirip_groups.dart';
import 'package:japanese_flow/mirip/mirip_kanji_info.dart';
import 'package:japanese_flow/mirip/mirip_sheet.dart';
import 'package:japanese_flow/n5/char_strokes.dart';
import 'package:japanese_flow/n5/jlpt_level.dart';
import 'package:japanese_flow/n5/n5_letter_sheet.dart';
import 'package:japanese_flow/n5/n5_word.dart';
import 'package:japanese_flow/theme.dart';
import 'package:material_ui/material_ui.dart';

/// The writing sheet's Mirip tab (1.4.1): kana reuse the Mirip groups,
/// kanji the hand-checked list in `mirip_kanji.dart`.
void main() {
  final strokes = CharStrokes.mergeAll([
    File('assets/kana_strokes.json').readAsStringSync(),
    for (final level in JlptLevel.shipped)
      File(level.strokesAsset).readAsStringSync(),
  ]);
  final deckText = [
    for (final level in JlptLevel.shipped)
      for (final w
          in (jsonDecode(File(level.deckAsset).readAsStringSync())
                  as Map<String, dynamic>)['words']
              as List)
        (w as Map<String, dynamic>)['w'] as String,
  ].join();

  group('kanji look-alikes', () {
    test('at least 40 groups, every kanji with strokes and real marks', () {
      expect(miripKanji, hasLength(50));
      final kanji = <String>{};
      for (final group in miripKanji) {
        expect(group.kinds, hasLength(1));
        expect(group.kinds.single, isIn([MiripKind.sameBody, MiripKind.added]));
        expect(group.kana.length, greaterThanOrEqualTo(2));
        for (final k in group.kana) {
          kanji.add(k.kana);
          expect(isKanjiChar(k.kana), isTrue, reason: k.kana);
          expect(strokes.has(k.kana), isTrue, reason: k.kana);
          expect(deckText, contains(k.kana), reason: '${k.kana} in a deck');
          final count = strokes.drawing(k.kana).length;
          for (final mark in k.marks) {
            expect(
              mark.stroke,
              inInclusiveRange(0, count - 1),
              reason: '${k.kana} stroke ${mark.stroke}',
            );
          }
        }
        // Links sit between two kanji; only "added" cards have them.
        for (final row in group.rows) {
          for (final (i, item) in row.indexed) {
            if (item is MiripLink) {
              expect(group.kinds.single, MiripKind.added);
              expect(row[i - 1], isA<MiripKana>());
              expect(row[i + 1], isA<MiripKana>());
            }
          }
        }
        // Something is marked on every card.
        expect(group.kana.expand((k) => k.marks), isNotEmpty);
      }
      expect(kanji, hasLength(112));
      // 学 has none: the empty state's example in the mockup.
      expect(kanji, isNot(contains('学')));
    });

    test('no kanji in two groups of the same kind', () {
      for (final kind in [MiripKind.sameBody, MiripKind.added]) {
        final seen = <String>{};
        for (final group in miripKanji.where((g) => g.kinds.contains(kind))) {
          for (final k in group.kana) {
            expect(seen.add(k.kana), isTrue, reason: '${k.kana} ($kind)');
          }
        }
      }
    });

    test('tips in both languages, a reading + meaning for each kanji', () {
      for (final lang in ['id', 'en']) {
        final l = lookupAppLocalizations(Locale(lang));
        final tips = <String>{};
        for (final group in miripKanji) {
          final tip = group.tips.single(l);
          expect(tip.trim(), isNotEmpty);
          expect(tips.add(tip), isTrue, reason: tip);
          // The tip is about its own kanji.
          expect(group.kana.any((k) => tip.contains(k.kana)), isTrue);
        }
      }
      final kanji = {for (final g in miripKanji) ...g.kana.map((k) => k.kana)};
      expect(miripKanjiInfo.keys.toSet(), kanji);
      for (final info in miripKanjiInfo.values) {
        expect(info.romaji, matches(RegExp(r'^[a-zāīūēō]+$')));
        expect(info.id, isNotEmpty);
        expect(info.en, isNotEmpty);
      }
      expect(miripKanjiInfo['末']!.caption('id'), 'matsu\nakhir');
      expect(miripKanjiInfo['末']!.caption('en'), 'matsu\nend');
    });
  });

  group('sheet entries', () {
    Set<String> others(String letter) =>
        miripSheetOthers(letter, miripSheetEntries(letter));

    test('kana reuse the Mirip groups and the extra cards', () {
      expect(others('シ'), {'ン', 'ツ', 'ソ'});
      expect(others('ば'), {'ぱ'});
      expect(others('ゃ'), {'や'});
      expect(others('か'), {'カ'});
      expect(others('カ'), {'か'});
      expect(others('ね'), containsAll(['れ', 'わ']));
      // Every kana of a card has strokes (the small kana too).
      for (final letter in ['シ', 'ば', 'ゃ', 'っ', 'ッ', 'か', 'カ']) {
        for (final e in miripSheetEntries(letter)) {
          for (final k in e.group.kana) {
            expect(strokes.has(k.kana), isTrue, reason: k.kana);
          }
        }
      }
      // The same list each time (the cards keep their state).
      expect(miripSheetEntries('シ'), same(miripSheetEntries('シ')));
    });

    test('kanji: their groups; none for 学 and ー', () {
      expect(others('末'), {'未'});
      expect(others('白'), {'日', '目', '百', '自'});
      expect(others('学'), isEmpty);
      expect(miripSheetEntries('ー'), isEmpty);
    });
  });

  group('the Mirip tab', () {
    const shatsu = N5Word(
      word: 'シャツ',
      kana: 'シャツ',
      romaji: 'shatsu',
      topic: N5Topic.pakaian,
      en: 'shirt',
      id: 'kemeja',
    );
    const shuumatsu = N5Word(
      word: '週末',
      kana: 'しゅうまつ',
      romaji: 'shūmatsu',
      topic: N5Topic.waktu,
      en: 'weekend',
      id: 'akhir pekan',
    );
    const gakkou = N5Word(
      word: '学校',
      kana: 'がっこう',
      romaji: 'gakkō',
      topic: N5Topic.sekolah,
      en: 'school',
      id: 'sekolah',
    );

    Future<void> open(
      WidgetTester tester,
      N5Word word,
      String letter, {
      String lang = 'id',
    }) async {
      await tester.runAsync(CharStrokes.load);
      tester.view.physicalSize = const Size(390, 844) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: lightTheme,
          locale: Locale(lang),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showLetterSheet(
                  context,
                  word: word,
                  letter: letter,
                  ticking: false,
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    Finder count() => find.byKey(const ValueKey('letter-mirip-count'));
    String sheetChar(WidgetTester tester) => tester
        .widgetList<Text>(find.byKey(const ValueKey('letter-sheet-char')))
        .last
        .data!;

    testWidgets('kana シ: count 3, the card marks it, tap ツ opens ツ', (
      tester,
    ) async {
      await open(tester, shatsu, 'シ');
      expect(find.text('Mirip'), findsOneWidget);
      expect(
        find.descendant(of: count(), matching: find.text('3')),
        findsOneWidget,
      );
      await tester.tap(find.text('Mirip'));
      await tester.pumpAndSettle();
      expect(find.byType(MiripCard), findsOneWidget);
      expect(find.text('ARAH GORESAN'), findsOneWidget);
      expect(find.text('ini'), findsOneWidget);
      // A tap on シ itself plays the card (no new sheet).
      await tester.tap(find.byKey(const ValueKey('mirip-シ')));
      await tester.pump();
      expect(
        tester.state<MiripCardState>(find.byType(MiripCard)).playing,
        isTrue,
      );
      expect(find.byKey(const ValueKey('letter-sheet-char')), findsOneWidget);
      // Another letter of the row keeps the tab, with its own cards.
      await tester.tap(find.byKey(const ValueKey('letter-row-2')));
      await tester.pumpAndSettle();
      expect(sheetChar(tester), 'ツ');
      // ツ: its group and the big/small pair ツ / ッ.
      expect(find.byType(MiripCard), findsNWidgets(2));
      expect(find.text('BESAR DAN KECIL'), findsOneWidget);

      // A tap on ソ in the card opens ソ's own sheet over this one.
      await tester.tap(find.byKey(const ValueKey('mirip-ソ')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('letter-sheet-char')), findsNWidgets(2));
      expect(sheetChar(tester), 'ソ');
      expect(find.text('Cara menulis'), findsNWidgets(2));
    });

    testWidgets('kanji 末: count 1, reading + meaning, tip, play', (
      tester,
    ) async {
      await open(tester, shuumatsu, '末');
      expect(
        find.descendant(of: count(), matching: find.text('1')),
        findsOneWidget,
      );
      await tester.tap(find.text('Mirip'));
      await tester.pumpAndSettle();
      expect(find.text('BADAN SAMA, BEDA DI SINI'), findsOneWidget);
      expect(find.text('matsu\nakhir'), findsOneWidget);
      expect(find.text('mi\nbelum'), findsOneWidget);
      expect(
        find.text('末: garis atas lebih panjang. 未: garis bawah lebih panjang.'),
        findsOneWidget,
      );
      // A tap on the card plays it.
      await tester.tap(find.text('BADAN SAMA, BEDA DI SINI'));
      await tester.pump();
      expect(
        tester.state<MiripCardState>(find.byType(MiripCard)).playing,
        isTrue,
      );
      // 未 opens its own sheet: "5 goresan", no word row.
      await tester.tap(find.byKey(const ValueKey('mirip-未')));
      await tester.pumpAndSettle();
      expect(sheetChar(tester), '未');
      expect(find.text('5 goresan'), findsOneWidget);
    });

    testWidgets('no look-alike (学): no count, the empty state', (tester) async {
      await open(tester, gakkou, '学');
      expect(count(), findsNothing);
      await tester.tap(find.text('Mirip'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('letter-mirip-none')), findsOneWidget);
      expect(
        find.text(
          'Tidak ada huruf yang mirip dengan 学 di daftar kami.',
          findRichText: true,
        ),
        findsOneWidget,
      );
      expect(find.byType(MiripCard), findsNothing);
    });

    testWidgets('English: Look-alike, meanings and the empty state', (
      tester,
    ) async {
      await open(tester, gakkou, '学', lang: 'en');
      await tester.tap(find.text('Look-alike'));
      await tester.pumpAndSettle();
      expect(
        find.text('No letter in our list looks like 学.', findRichText: true),
        findsOneWidget,
      );
      // 校 (the row's 2nd letter) has 交 as a look-alike.
      await tester.tap(find.byKey(const ValueKey('letter-row-1')));
      await tester.pumpAndSettle();
      expect(find.text('kō\nschool'), findsOneWidget);
      expect(find.text('this'), findsOneWidget);
      expect(find.text('+ part'), findsOneWidget);
    });
  });
}
