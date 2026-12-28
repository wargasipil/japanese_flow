// Renders the N5 Flashcard screens to PNG with the host's Noto Sans CJK, so
// the Japanese text is exact (web previews may show tofu while the CJK
// font loads). Not part of `flutter test`: it needs those fonts.
//
//   flutter test tool/render_n5_test.dart --dart-define=OUT=$HOME/jf_n5
//
// Each screen in light and dark, Indonesian and English: the menu, the deck
// page, the card front (Kana, Kanji), the back, a kana-only back, Arti ->
// Jepang (front and back), the writing sheet for a kana and for a kanji,
// the voice sheet and the end of a session.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_flow/app_home.dart';
import 'package:japanese_flow/l10n/app_localizations.dart';
import 'package:japanese_flow/mirip/mirip_card.dart';
import 'package:japanese_flow/mirip/mirip_groups.dart';
import 'package:japanese_flow/mirip/mirip_kanji_info.dart';
import 'package:japanese_flow/n5/char_strokes.dart';
import 'package:japanese_flow/n5/jlpt_level.dart';
import 'package:japanese_flow/n5/n5_controller.dart';
import 'package:japanese_flow/n5/n5_deck.dart';
import 'package:japanese_flow/n5/n5_progress.dart';
import 'package:japanese_flow/n5/n5_store.dart';
import 'package:japanese_flow/n5/n5_study_page.dart';
import 'package:japanese_flow/n5/n5_voice.dart';
import 'package:japanese_flow/n5/n5_voice_sheet.dart';
import 'package:japanese_flow/n5/n5_word.dart';
import 'package:japanese_flow/settings.dart';
import 'package:japanese_flow/strokes/kana_strokes.dart';
import 'package:japanese_flow/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _fonts = [
  '/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc',
  '/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc',
];

ThemeData _named(ThemeData t) => t.copyWith(
  appBarTheme: t.appBarTheme.copyWith(
    titleTextStyle: t.appBarTheme.titleTextStyle!.copyWith(
      fontFamily: 'Roboto',
    ),
  ),
);

class _Silent implements N5Voice {
  @override
  Future<bool> speak(String kana) async => true;
}

final _now = DateTime(2027, 1, 10, 9);

/// Some progress, so the deck page shows real numbers.
String _seed(N5Deck deck) {
  final p = N5Progress();
  final today = n5Day(_now);
  for (final w in deck.words.take(48)) {
    p.answer(w, known: true, today: today - 2);
  }
  for (final w in deck.words.skip(48).take(7)) {
    p.answer(w, known: false, today: today - 1);
  }
  return p.toJson();
}

/// [_seed] plus an unfinished session of 20 cards (no topic, Acak semua)
/// left at card [at], whose card is [current] (resume, 1.4.1).
String _seedOpen(N5Deck deck, {required int at, required N5Word current}) {
  final p = N5Progress.fromJson(_seed(deck));
  final others = deck.words.skip(60).where((w) => w != current).take(19);
  final cards = [...others.take(at - 1), current, ...others.skip(at - 1)];
  final session = N5Session(cards, order: N5Order.shuffle);
  for (var i = 1; i < at; i++) {
    session.answer(known: true);
  }
  p.savedSession = session.toJson();
  return p.toJson();
}

void main() {
  testWidgets('render N5 Flashcard', (tester) async {
    const out = String.fromEnvironment('OUT', defaultValue: '/tmp');
    // --dart-define=JTL5_ONLY=true: only the menu, deck and card backs.
    const jtl5Only = bool.fromEnvironment('JTL5_ONLY');
    // --dart-define=JTL4_ONLY=true: only the menu and the N4 screens.
    const jtl4Only = bool.fromEnvironment('JTL4_ONLY');
    // --dart-define=JTL3_ONLY=true: only the menu and the N3 screens.
    const jtl3Only = bool.fromEnvironment('JTL3_ONLY');
    // --dart-define=JFN8_ONLY=true: resume (deck footer) and the writing
    // sheet's Mirip tab, plus every kanji look-alike card (light, id).
    const jfn8Only = bool.fromEnvironment('JFN8_ONLY');
    late KanaStrokes strokes;
    await tester.runAsync(() async {
      // Ahem: text styles without a family (the app bar title).
      for (final family in [
        'FlutterTest',
        'Ahem',
        'Roboto',
        'Noto Sans CJK JP',
      ]) {
        final loader = FontLoader(family);
        for (final path in _fonts) {
          final bytes = File(path).readAsBytesSync();
          loader.addFont(Future.value(ByteData.sublistView(bytes)));
        }
        await loader.load();
      }
      await (FontLoader('packages/lucide_icons_flutter/Lucide')..addFont(
            rootBundle.load('packages/lucide_icons_flutter/assets/lucide.ttf'),
          ))
          .load();
      // Material's own icons (the Back arrow).
      await (FontLoader(
        'MaterialIcons',
      )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
      await N5Deck.load();
      await N5Deck.load(null, JlptLevel.n4);
      await N5Deck.load(null, JlptLevel.n3);
      strokes = await CharStrokes.load();
    });
    final deck = N5Deck.loaded!;
    final n4Deck = N5Deck.loadedOf(JlptLevel.n4)!;
    N5Word word(String w) => deck.words.firstWhere((x) => x.word == w);
    N5Word n4Word(String w) => n4Deck.words.firstWhere((x) => x.word == w);
    final n3Deck = N5Deck.loadedOf(JlptLevel.n3)!;
    N5Word n3Word(String w) => n3Deck.words.firstWhere((x) => x.word == w);
    WidgetsApp.debugAllowBannerOverride = false;
    // flutter test draws elevation as a black outline; real shadows here
    // (the ⋯ menu, the dialog, the message). Set back before the end.
    debugDisableShadows = false;
    tester.view.physicalSize = const Size(390, 844) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final boundary = GlobalKey();
    Future<void> shot(String name) async {
      await tester.pump(const Duration(milliseconds: 50));
      final render =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final png = await tester.runAsync(() async {
        final image = await render.toImage(pixelRatio: 2);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        image.dispose();
        return data!.buffer.asUint8List();
      });
      final file = '$out/$name.png';
      File(file).writeAsBytesSync(png!);
      // ignore: avoid_print
      print('$file ${png.length}');
    }

    for (final dark in [false, true]) {
      for (final lang in ['id', 'en']) {
        final tag = '${dark ? 'dark' : 'light'}_$lang';
        Future<
          ({
            GlobalKey<NavigatorState> nav,
            N5Controller c,
            AppSettings settings,
          })
        >
        app({
          Map<String, Object> prefs = const {},
          bool menu = false,
          JlptLevel level = JlptLevel.n5,
          Map<JlptLevel, String> seeds = const {},
        }) async {
          // A tool run by `flutter test`: the mock preferences are fine here.
          // ignore: invalid_use_of_visible_for_testing_member
          SharedPreferences.setMockInitialValues({
            'language': lang,
            'theme_mode': dark ? 'dark' : 'light',
            ...prefs,
          });
          final settings = await AppSettings.load();
          final services = N5Services(
            store: MemoryN5Store(seeds[JlptLevel.n5] ?? _seed(deck)),
            stores: {
              JlptLevel.n4: MemoryN5Store(seeds[JlptLevel.n4] ?? _seed(n4Deck)),
              JlptLevel.n3: MemoryN5Store(seeds[JlptLevel.n3] ?? _seed(n3Deck)),
            },
            voice: _Silent(),
            clock: () => _now,
          );
          final nav = GlobalKey<NavigatorState>();
          await tester.pumpWidget(const SizedBox());
          await tester.pumpWidget(
            RepaintBoundary(
              key: boundary,
              // MainApp with one change: the app bar title names its font
              // (flutter test draws text without a font family as boxes).
              child: MaterialApp(
                navigatorKey: nav,
                theme: _named(lightTheme),
                darkTheme: _named(darkTheme),
                themeMode: settings.themeMode,
                locale: settings.locale,
                supportedLocales: AppLocalizations.supportedLocales,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                home: AppHome(
                  settings: settings,
                  startPage: menu ? null : level.name,
                  startMenu: menu,
                  n5Services: services,
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final c = N5Controller(
            settings: settings.n5,
            services: services,
            level: level,
          );
          await tester.runAsync(() => c.load(rootBundle));
          return (nav: nav, c: c, settings: settings);
        }

        Future<void> study(
          N5Word w, {
          Map<String, Object> prefs = const {},
          bool flipped = false,
          JlptLevel level = JlptLevel.n5,
        }) async {
          final a = await app(prefs: prefs, level: level);
          final words = switch (level) {
            JlptLevel.n4 => n4Deck.words,
            JlptLevel.n3 => n3Deck.words,
            JlptLevel.n5 => deck.words,
          };
          a.nav.currentState!.push(
            MaterialPageRoute<void>(
              builder: (_) => N5StudyPage(
                controller: a.c,
                session: N5Session([w, ...words.where((x) => x != w).take(23)]),
                flipped: flipped,
              ),
            ),
          );
          await tester.pumpAndSettle();
        }

        if (jfn8Only) {
          // Resume: N5 left at card 7 (ことば), N3 at card 3; N4 has none.
          await app(
            seeds: {
              JlptLevel.n5: _seedOpen(
                deck,
                at: 7,
                current: deck.words.firstWhere((w) => w.kana == 'ことば'),
              ),
            },
          );
          await shot('jfn8_deck_resume_n5_$tag');
          await app(level: JlptLevel.n4);
          await shot('jfn8_deck_no_session_n4_$tag');
          await app(
            level: JlptLevel.n3,
            seeds: {
              JlptLevel.n3: _seedOpen(n3Deck, at: 3, current: n3Deck.words[5]),
            },
          );
          await shot('jfn8_deck_resume_n3_$tag');

          // The writing sheet's Mirip tab: シ of シャツ, 末 of 週末, 学 of
          // 学校 (no look-alike).
          final mirip = lang == 'id' ? 'Mirip' : 'Look-alike';
          for (final (name, w, key) in [
            ('shi', 'シャツ', 'n5-letter-0'),
            ('matsu', '週末', 'n5-kanji-1'),
            ('gaku', '学校', 'n5-kanji-0'),
          ]) {
            await study(word(w), flipped: true);
            await tester.tap(find.byKey(ValueKey(key)));
            for (var i = 0; i < 5; i++) {
              await tester.pump(const Duration(milliseconds: 100));
            }
            await tester.tap(find.text(mirip).hitTestable());
            for (var i = 0; i < 5; i++) {
              await tester.pump(const Duration(milliseconds: 100));
            }
            await shot('jfn8_sheet_mirip_${name}_$tag');
            if (name == 'matsu') {
              // A tap on the card plays it: mid-animation.
              await tester.tap(
                find.text(
                  lang == 'id'
                      ? 'BADAN SAMA, BEDA DI SINI'
                      : 'SAME BODY, DIFFERENT HERE',
                ),
              );
              for (var i = 0; i < 52; i++) {
                await tester.pump(const Duration(milliseconds: 100));
              }
              await shot('jfn8_sheet_mirip_matsu_play_$tag');
              // A tap on 未 opens its own sheet.
              await tester.tap(find.byKey(const ValueKey('mirip-未')));
              for (var i = 0; i < 8; i++) {
                await tester.pump(const Duration(milliseconds: 100));
              }
              await shot('jfn8_sheet_mirip_other_$tag');
            }
          }

          // Every kanji group, 4 cards a page (light id + dark en).
          if (tag == 'light_id' || tag == 'dark_en') {
            final groups = miripKanji;
            for (var page = 0; page * 4 < groups.length; page++) {
              await tester.pumpWidget(const SizedBox());
              await tester.pumpWidget(
                RepaintBoundary(
                  key: boundary,
                  child: MaterialApp(
                    theme: _named(lightTheme),
                    darkTheme: _named(darkTheme),
                    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
                    locale: Locale(lang),
                    supportedLocales: AppLocalizations.supportedLocales,
                    localizationsDelegates:
                        AppLocalizations.localizationsDelegates,
                    home: Scaffold(
                      body: ListView(
                        padding: const EdgeInsets.all(12),
                        children: [
                          for (final (i, g)
                              in groups.skip(page * 4).take(4).indexed)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Stack(
                                children: [
                                  MiripCard(
                                    group: g,
                                    strokes: strokes,
                                    katakana: false,
                                    size: 56,
                                    ticking: false,
                                    caption: (k) =>
                                        miripKanjiInfo[k]?.caption(lang) ?? '',
                                  ),
                                  Positioned(
                                    right: 30,
                                    top: 8,
                                    child: Text(
                                      'J${page * 4 + i + 1}',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Colors.red,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
              await tester.pump(const Duration(milliseconds: 100));
              await shot(
                'jfn8_kanji_${tag}_p${(page + 1).toString().padLeft(2, '0')}',
              );
            }
          }
          continue;
        }

        await app(menu: true);
        await shot('n5_menu_$tag');

        // N3 (1.4.0): its deck page, its 24 topics, card backs.
        await app(level: JlptLevel.n3);
        await shot('n3_deck_$tag');
        await tester.ensureVisible(find.byKey(const ValueKey('n5-topic-more')));
        await tester.tap(find.byKey(const ValueKey('n5-topic-more')));
        await tester.pumpAndSettle();
        await tester.drag(
          find.byKey(const ValueKey('n5-page')),
          const Offset(0, -300),
        );
        await tester.pumpAndSettle();
        await shot('n3_deck_topics_$tag');
        await study(n3Word('曖昧'), flipped: true, level: JlptLevel.n3);
        await shot('n3_back_$tag');
        await study(n3Word('面接'), flipped: true, level: JlptLevel.n3);
        await shot('n3_back_karier_$tag');
        await study(n3Word('測る'), flipped: true, level: JlptLevel.n3);
        await shot('n3_back_juga_$tag');
        final n3Longest = n3Deck.words.reduce(
          (a, b) =>
              (a.example ?? '').length + (a.exampleId ?? '').length >=
                  (b.example ?? '').length + (b.exampleId ?? '').length
              ? a
              : b,
        );
        await study(n3Longest, flipped: true, level: JlptLevel.n3);
        await shot('n3_back_long_$tag');
        await study(n3Word('曖昧'), flipped: true, level: JlptLevel.n3);
        await tester.tap(find.byKey(const ValueKey('n5-kanji-0')));
        for (var i = 0; i < 42; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        await shot('n3_sheet_kanji_$tag');
        if (jtl3Only) continue;

        // N4 (1.3.0): its deck page, its 23 topics, card backs.
        await app(level: JlptLevel.n4);
        await shot('n4_deck_$tag');
        await tester.ensureVisible(find.byKey(const ValueKey('n5-topic-more')));
        await tester.tap(find.byKey(const ValueKey('n5-topic-more')));
        await tester.pumpAndSettle();
        await tester.drag(
          find.byKey(const ValueKey('n5-page')),
          const Offset(0, -300),
        );
        await tester.pumpAndSettle();
        await shot('n4_deck_topics_$tag');
        await study(n4Word('諦める'), flipped: true, level: JlptLevel.n4);
        await shot('n4_back_$tag');
        await study(n4Word('今度'), flipped: true, level: JlptLevel.n4);
        await shot('n4_back_parts_$tag');
        await study(n4Word('硬い'), flipped: true, level: JlptLevel.n4);
        await shot('n4_back_juga_$tag');
        final n4Longest = n4Deck.words.reduce(
          (a, b) =>
              (a.example ?? '').length + (a.exampleId ?? '').length >=
                  (b.example ?? '').length + (b.exampleId ?? '').length
              ? a
              : b,
        );
        await study(n4Longest, flipped: true, level: JlptLevel.n4);
        await shot('n4_back_long_$tag');
        await study(n4Word('諦める'), flipped: true, level: JlptLevel.n4);
        await tester.tap(find.byKey(const ValueKey('n5-kanji-0')));
        for (var i = 0; i < 42; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        await shot('n4_sheet_kanji_$tag');
        if (jtl4Only) continue;

        await app();
        await shot('n5_deck_$tag');
        // The merged topics (1.2.0): all 21 chips open.
        await tester.ensureVisible(find.byKey(const ValueKey('n5-topic-more')));
        await tester.tap(find.byKey(const ValueKey('n5-topic-more')));
        await tester.pumpAndSettle();
        await tester.drag(
          find.byKey(const ValueKey('n5-page')),
          const Offset(0, -300),
        );
        await tester.pumpAndSettle();
        await shot('n5_deck_topics_$tag');

        // The back with the example sentence (1.2.0): ours with JTC's
        // example, "juga" readings, a JTC phrase, the longest example.
        await study(word('学校'), flipped: true);
        await shot('n5_back_$tag');
        await study(word('医者'), flipped: true);
        await shot('n5_back_juga_$tag');
        await study(word('どうぞお上がりください'), flipped: true);
        await shot('n5_back_phrase_$tag');
        final longest = deck.words.reduce(
          (a, b) =>
              (a.example ?? '').length + (a.exampleId ?? '').length >=
                  (b.example ?? '').length + (b.exampleId ?? '').length
              ? a
              : b,
        );
        await study(longest, flipped: true);
        await shot('n5_back_long_$tag');
        if (jtl5Only) continue;

        await app();
        // Scrolled to the end: the last chip row clears the footer.
        await tester.drag(
          find.byKey(const ValueKey('n5-page')),
          const Offset(0, -600),
        );
        await tester.pumpAndSettle();
        await shot('n5_deck_end_$tag');

        // Urutan (JFN7): the row (on n5_deck) opens the order sheet; the
        // second shot has Urutan daftar chosen (an old Belum dulu value).
        await app();
        await tester.ensureVisible(find.byKey(const ValueKey('n5-order')));
        await tester.pumpAndSettle();
        await shot('n5_order_row_$tag');
        await tester.tap(find.byKey(const ValueKey('n5-order')));
        await tester.pumpAndSettle();
        await shot('n5_order_sheet_$tag');
        await app(prefs: {'n5_order': 'notYetFirst'});
        await tester.tap(find.byKey(const ValueKey('n5-order')));
        await tester.pumpAndSettle();
        await shot('n5_order_sheet_list_$tag');

        // Reset progress (JFN6): the ⋯ menu, the dialog with Semua and with
        // a topic, then the page after the topic reset with its message.
        Future<void> openReset() async {
          await tester.tap(find.byKey(const ValueKey('n5-progress-menu')));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const ValueKey('n5-reset-item')));
          await tester.pumpAndSettle();
        }

        await app();
        await tester.tap(find.byKey(const ValueKey('n5-progress-menu')));
        await tester.pumpAndSettle();
        await shot('n5_reset_menu_$tag');
        await tester.tap(find.byKey(const ValueKey('n5-reset-item')));
        await tester.pumpAndSettle();
        await shot('n5_reset_dialog_all_$tag');
        await app(prefs: {'n5_topic': 'kataKerja'});
        await openReset();
        await shot('n5_reset_dialog_topic_$tag');
        await tester.tap(find.byKey(const ValueKey('n5-reset-confirm')));
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pumpAndSettle();
        await shot('n5_reset_done_$tag');
        // Let the message time out (no timer left behind).
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();

        await study(word('学校'));
        await shot('n5_front_kana_$tag');
        await study(word('学校'), prefs: {'n5_front': 'kanji'});
        await shot('n5_front_kanji_$tag');
        await study(word('これ'), flipped: true);
        await shot('n5_back_kana_only_$tag');
        await study(word('学校'), prefs: {'n5_direction': 'toJapanese'});
        await shot('n5_reverse_front_$tag');
        await study(
          word('学校'),
          prefs: {'n5_direction': 'toJapanese'},
          flipped: true,
        );
        await shot('n5_reverse_back_$tag');

        // The writing sheet: が (kana), then 学 (kanji), mid-animation.
        await study(word('学校'), flipped: true);
        await tester.tap(find.byKey(const ValueKey('n5-letter-0')));
        for (var i = 0; i < 26; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        await shot('n5_sheet_kana_$tag');
        await tester.tap(find.byKey(const ValueKey('letter-row-0')));
        for (var i = 0; i < 42; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        await shot('n5_sheet_kanji_$tag');
        await tester.tap(
          find.text(lang == 'id' ? 'Coba tulis' : 'Try writing'),
        );
        await tester.pumpAndSettle();
        await shot('n5_sheet_trace_$tag');

        await study(word('学校'));
        showVoiceSheet(tester.element(find.byKey(const ValueKey('n5-front'))));
        await tester.pumpAndSettle();
        await shot('n5_voice_sheet_$tag');

        // The end of a session.
        final a = await app();
        a.nav.currentState!.push(
          MaterialPageRoute<void>(
            builder: (_) => N5StudyPage(
              controller: a.c,
              session: N5Session(deck.words.take(3).toList())
                ..answer(known: true)
                ..answer(known: false)
                ..answer(known: true)
                ..answer(known: true),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await shot('n5_done_$tag');
      }
    }
    await tester.pumpWidget(const SizedBox());
    debugDisableShadows = true;
  });
}
