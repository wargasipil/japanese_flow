import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_flow/kana.dart';
import 'package:japanese_flow/l10n/app_localizations.dart';
import 'package:japanese_flow/lock/kana_pool.dart';
import 'package:japanese_flow/lock/kana_words.dart';
import 'package:japanese_flow/lock/lock_card.dart';
import 'package:japanese_flow/lock/lock_settings.dart';
import 'package:japanese_flow/lock/lock_style.dart';
import 'package:japanese_flow/lock/widget_png.dart';
import 'package:japanese_flow/main.dart';
import 'package:japanese_flow/settings.dart';
import 'package:japanese_flow/strokes/kana_strokes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _strokes = KanaStrokes.fromJson(
  File('assets/kana_strokes.json').readAsStringSync(),
);
final _words = KanaWords.fromJson(
  File('assets/kana_words.json').readAsStringSync(),
);

void main() {
  group('lock settings', () {
    test('default: only Hiragana Dasar, Klasik, off', () async {
      SharedPreferences.setMockInitialValues({});
      final s = LockSettings(await SharedPreferences.getInstance());
      expect(s.enabled, isFalse);
      expect(s.style, LockStyle.classic);
      expect(s.groups, {LockSettings.defaultGroup});
      expect(s.poolCount, 46);
    });

    test('pool counts: 46 basic, 25 dakuten, 33 combined per script', () {
      expect(kanaOfGroup(allKanaGroups[0]), hasLength(46));
      expect(kanaOfGroup(allKanaGroups[1]), hasLength(25));
      expect(kanaOfGroup(allKanaGroups[2]), hasLength(33));
      final all = kanaPool(allKanaGroups.toSet());
      expect(all, hasLength(208));
      // Every card gets its own file name.
      expect(all.map((k) => k.id).toSet(), hasLength(208));
    });

    test('the last ticked group stays ticked', () async {
      SharedPreferences.setMockInitialValues({});
      final s = LockSettings(await SharedPreferences.getInstance());
      expect(s.isLastGroup(LockSettings.defaultGroup), isTrue);
      expect(s.setGroup(LockSettings.defaultGroup, false), isFalse);
      expect(s.groups, {LockSettings.defaultGroup});
      final kataBasic = allKanaGroups[3];
      s.setGroup(kataBasic, true);
      expect(s.poolCount, 92);
      expect(s.setGroup(LockSettings.defaultGroup, false), isTrue);
      expect(s.groups, {kataBasic});
      expect(s.pool.first.kana, 'ア');
    });

    test('kept across restarts', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final s = LockSettings(prefs)
        ..enabled = true
        ..style = LockStyle.poster;
      s.setGroup(allKanaGroups[5], true);
      s.target = LockTarget.both;
      final again = LockSettings(prefs);
      expect(again.target, LockTarget.both);
      expect(again.enabled, isTrue);
      expect(again.style, LockStyle.poster);
      expect(again.groups, {LockSettings.defaultGroup, allKanaGroups[5]});
      expect(again.poolCount, 46 + 33);
      // The target doesn't change the cards, so it is not in the key.
      expect(again.renderKey, 'poster|hiragana.basic,katakana.combined');
    });

    test('default target: lock screen only', () async {
      SharedPreferences.setMockInitialValues({});
      final s = LockSettings(await SharedPreferences.getInstance());
      expect(s.target, LockTarget.lock);
    });
  });

  group('example words', () {
    // No common word has these sounds in this script; the word is written
    // in the other script, and its note says so.
    const otherScript = {'みゅ', 'ビョ', 'ピャ'};

    String flip(String s) => String.fromCharCodes(
      s.codeUnits.map(
        (c) => c >= 0x3041 && c <= 0x3096
            ? c + 0x60
            : c >= 0x30A1 && c <= 0x30F6
            ? c - 0x60
            : c,
      ),
    );

    test('one word for each of the 148 kana and every pool kana', () {
      final stroked = (jsonDecode(
        File('assets/kana_strokes.json').readAsStringSync(),
      ) as Map).keys.cast<String>();
      expect(stroked, hasLength(148));
      final pool = kanaPool(allKanaGroups.toSet()).map((k) => k.kana);
      for (final kana in {...stroked, ...pool}) {
        final word = _words[kana];
        expect(word, isNotNull, reason: kana);
        expect(word!.reading, isNotEmpty, reason: kana);
        expect(word.meaningId, isNotEmpty, reason: kana);
        expect(word.meaningEn, isNotEmpty, reason: kana);
        if (otherScript.contains(kana)) {
          expect(word.word, contains(flip(kana)), reason: kana);
        } else {
          expect(word.word, contains(kana), reason: kana);
        }
      }
    });

    test('words the brief asked for', () {
      expect(_words['か']!.word, 'かさ');
      expect(_words['ん']!.word, 'ほん');
      expect(_words['ぢ']!.word, 'はなぢ');
      expect(_words['づ']!.word, 'つづく');
      expect(_words['を']!.word, 'を');
      expect(_words['を']!.note('id'), isNotNull);
      expect(_words['カ']!.word, 'カメラ');
      expect(_words['か']!.meaning('en'), 'umbrella');
      expect(_words['か']!.meaning('id'), 'payung');
    });
  });

  group('lock cards', () {
    Future<AppLocalizations> l10n(String code) =>
        AppLocalizations.delegate.load(Locale(code));

    testWidgets('every style lays out at phone and thumbnail size', (
      tester,
    ) async {
      final l = await l10n('id');
      final pool = kanaPool(allKanaGroups.toSet());
      // Short and long kana and words, both scripts, combined ones.
      final picks = pool.where(
        (k) => [
          'か',
          'を',
          'ん',
          'ぢ',
          'りょ',
          'ぴゃ',
          'カ',
          'ハ',
          'ヲ',
          'リョ',
          'キュ',
          'ヅ',
        ].contains(k.kana),
      );
      expect(picks, hasLength(12));
      for (final size in const [
        Size(390, 844),
        Size(360, 800),
        Size(70, 152),
      ]) {
        for (final style in LockStyle.values) {
          for (final kana in picks) {
            await tester.pumpWidget(
              Directionality(
                textDirection: TextDirection.ltr,
                child: Center(
                  child: SizedBox.fromSize(
                    size: size,
                    child: LockCard(
                      style: style,
                      data: LockCardData.of(
                        kana,
                        l,
                        strokes: _strokes,
                        words: _words,
                      ),
                    ),
                  ),
                ),
              ),
            );
            expect(tester.takeException(), isNull, reason: '$style $kana');
          }
        }
      }
    });

    testWidgets('a card renders off screen to a phone-size PNG', (
      tester,
    ) async {
      final l = await l10n('en');
      final kana = kanaPool({LockSettings.defaultGroup}).first;
      final data = LockCardData.of(kana, l, strokes: _strokes, words: _words);
      expect(data.word!.meaning(data.languageCode), 'rain');
      final png = await tester.runAsync(
        () => renderWidgetPng(
          LockCard(data: data, style: LockStyle.poster),
          view: tester.view,
          size: const Size(360, 800),
          pixelRatio: 2,
        ),
      );
      expect(png!.sublist(1, 4), 'PNG'.codeUnits);
      // Width and height from the IHDR chunk.
      final header = ByteData.sublistView(png, 16, 24);
      expect(header.getUint32(0), 720);
      expect(header.getUint32(4), 1600);
    });
  });

  group('Pengaturan > Layar kunci', () {
    testWidgets('ticks, pool count, style choice', (tester) async {
      SharedPreferences.setMockInitialValues({'language': 'id'});
      await tester.runAsync(() => (KanaStrokes.load(), KanaWords.load()).wait);
      // Tall enough for the whole lock-screen card.
      tester.view.physicalSize = const Size(390, 2800) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final settings = await AppSettings.load();
      await tester.pumpWidget(
        MainApp(settings: settings, startPage: 'settings', startSub: 'lock'),
      );
      await tester.pumpAndSettle();

      expect(find.widgetWithText(AppBar, 'Layar kunci'), findsOneWidget);
      expect(find.text('Kana di layar kunci'), findsOneWidget);
      expect(find.text('46 kana dalam acakan'), findsOneWidget);

      // The only ticked box cannot be unticked.
      final basic = find.byKey(const ValueKey('lock-group-hiragana.basic'));
      await tester.tap(basic);
      await tester.pump();
      expect(find.text('46 kana dalam acakan'), findsOneWidget);
      expect(find.text('Pilih minimal satu kelompok kana.'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('lock-group-katakana.dakuten')),
      );
      await tester.pump();
      expect(find.text('71 kana dalam acakan'), findsOneWidget);
      await tester.tap(basic);
      await tester.pump();
      expect(find.text('25 kana dalam acakan'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('lock-style-pair')));
      await tester.pump();
      expect(settings.lock.style, LockStyle.pair);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('lock_style'), 'pair');
      expect(prefs.getStringList('lock_groups'), ['katakana.dakuten']);
    });
  });

  test('toKatakana is the pair of every hiragana in the pool', () {
    for (final k in kanaPool({LockSettings.defaultGroup})) {
      expect(k.katakana, toKatakana(k.hiragana));
    }
  });
}
