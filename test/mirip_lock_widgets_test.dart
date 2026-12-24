import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_flow/home_widgets/home_widget_channel.dart';
import 'package:japanese_flow/home_widgets/home_widget_kind.dart';
import 'package:japanese_flow/home_widgets/mirip_widget_art.dart';
import 'package:japanese_flow/home_widgets/widget_config_screen.dart';
import 'package:japanese_flow/home_widgets/widget_pool_file.dart';
import 'package:japanese_flow/kana.dart';
import 'package:japanese_flow/kana_sheet/kana_sheet.dart';
import 'package:japanese_flow/l10n/app_localizations.dart';
import 'package:japanese_flow/lock/kana_pool.dart';
import 'package:japanese_flow/lock/kana_words.dart';
import 'package:japanese_flow/lock/lock_card.dart';
import 'package:japanese_flow/lock/lock_settings.dart';
import 'package:japanese_flow/lock/lock_style.dart';
import 'package:japanese_flow/lock/mirip_card_text.dart';
import 'package:japanese_flow/lock/mirip_lock_pool.dart';
import 'package:japanese_flow/main.dart';
import 'package:japanese_flow/mirip/mirip_card.dart';
import 'package:japanese_flow/mirip/mirip_focus.dart';
import 'package:japanese_flow/mirip/mirip_groups.dart';
import 'package:japanese_flow/settings.dart';
import 'package:japanese_flow/strokes/kana_strokes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'home_widgets_test.dart' show FakeWidgetChannel, tempFolder;

final _strokes = KanaStrokes.fromJson(
  File('assets/kana_strokes.json').readAsStringSync(),
);
final _words = KanaWords.fromJson(
  File('assets/kana_words.json').readAsStringSync(),
);

Future<AppLocalizations> l10n(String code) =>
    AppLocalizations.delegate.load(Locale(code));

KanaGroup g(KanaScript script, KanaTable table) =>
    (script: script, table: table);

const _h = KanaScript.hiragana;
const _k = KanaScript.katakana;

Future<void> preload(WidgetTester tester) =>
    tester.runAsync(() => (KanaStrokes.load(), KanaWords.load()).wait);

/// Width and height of a PNG, from its IHDR chunk.
(int, int) pngSize(Uint8List png) {
  final header = ByteData.sublistView(png, 16, 24);
  return (header.getUint32(0), header.getUint32(4));
}

void main() {
  tearDown(() {
    HomeWidgetChannel.instance = HomeWidgetChannel();
    miripFocus.value = null;
  });

  group('Mirip lock style', () {
    test(
      'cards: the groups of each ticked script, dakuten card with Dakuten',
      () {
        final basic = miripLockPool({g(_h, KanaTable.basic)});
        expect(basic.map((e) => e.id), [for (var i = 0; i < 13; i++) 'h$i']);
        // Gabungan alone still means hiragana: its groups.
        expect(miripLockPool({g(_h, KanaTable.combined)}), hasLength(13));
        final dakuten = miripLockPool({g(_h, KanaTable.dakuten)});
        expect(dakuten, hasLength(14));
        expect(dakuten.last.id, 'h_marks');
        expect(miripLockPool({g(_k, KanaTable.basic)}), hasLength(11));
        final all = miripLockPool(allKanaGroups.toSet());
        expect(all, hasLength(26));
        expect(all.map((e) => e.id).toSet(), hasLength(26));
        // No standalone kana: every card has at least two kana.
        for (final e in all) {
          expect(e.group.kana.length, greaterThanOrEqualTo(2), reason: e.id);
        }
      },
    );

    test('the style is kept and is part of the render key', () async {
      SharedPreferences.setMockInitialValues({});
      final s = LockSettings(await SharedPreferences.getInstance());
      final before = s.renderKey;
      s.style = LockStyle.mirip;
      expect(s.renderKey, startsWith('mirip|'));
      expect(s.renderKey, isNot(before));
      expect(s.miripPool, hasLength(13));
      final again = LockSettings(await SharedPreferences.getInstance());
      expect(again.style, LockStyle.mirip);
      expect(LockStyle.mirip.label(await l10n('id')), 'Mirip');
      expect(LockStyle.mirip.label(await l10n('en')), 'Look-alike');
    });

    testWidgets('every group card lays out, texts in the app language', (
      tester,
    ) async {
      for (final lang in ['id', 'en']) {
        final l = await l10n(lang);
        for (final size in const [
          Size(400, 893),
          Size(360, 800),
          Size(70, 152),
        ]) {
          for (final entry in miripLockPool(allKanaGroups.toSet())) {
            await tester.pumpWidget(
              Directionality(
                textDirection: TextDirection.ltr,
                child: Center(
                  child: SizedBox.fromSize(
                    size: size,
                    child: LockCard(
                      style: LockStyle.mirip,
                      data: LockCardData.ofMirip(
                        MiripCardText.of(entry, l, strokes: _strokes),
                        l,
                      ),
                    ),
                  ),
                ),
              ),
            );
            expect(tester.takeException(), isNull, reason: entry.id);
          }
        }
      }
      final l = await l10n('id');
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: LockCard(
            style: LockStyle.mirip,
            data: LockCardData.ofMirip(
              MiripCardText.of(miripById('h11')!, l, strokes: _strokes),
              l,
            ),
          ),
        ),
      );
      expect(find.text('BADAN SAMA, BEDA DI SINI'), findsOneWidget);
      expect(find.text(l.miripTipH12), findsOneWidget);
      expect(find.text('HURUF MIRIP · HIRAGANA'), findsOneWidget);
      for (final romaji in ['ne', 're', 'wa']) {
        expect(find.text(romaji), findsOneWidget);
      }
    });

    testWidgets('Pengaturan > Layar kunci: Mirip counts groups', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({'language': 'id'});
      await preload(tester);
      tester.view.physicalSize = const Size(390, 2800) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final settings = await AppSettings.load();
      await tester.pumpWidget(
        MainApp(settings: settings, startPage: 'settings', startSub: 'lock'),
      );
      await tester.pumpAndSettle();
      expect(find.text('46 kana dalam acakan'), findsOneWidget);
      expect(find.text('Mirip'), findsWidgets);

      await tester.tap(find.byKey(const ValueKey('lock-style-mirip')));
      await tester.pump();
      expect(settings.lock.style, LockStyle.mirip);
      expect(find.text('13 kelompok dalam acakan'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('lock-group-katakana.dakuten')),
      );
      await tester.pump();
      // 13 hiragana + 11 katakana groups + the katakana dakuten card.
      expect(find.text('25 kelompok dalam acakan'), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('lock_style'), 'mirip');
    });
  });

  group('look-alike widgets (E Huruf mirip, F Bedakan)', () {
    test('they pick scripts only', () {
      for (final kind in [HomeWidgetKind.mirip, HomeWidgetKind.tellApart]) {
        expect(kind.scripts, isTrue);
        expect(kind.groupChoices, [
          g(_h, KanaTable.basic),
          g(_k, KanaTable.basic),
        ]);
        expect(
          kind.fitGroups([g(_k, KanaTable.dakuten), g(_k, KanaTable.basic)]),
          {g(_k, KanaTable.basic)},
        );
        expect(kind.fitGroups(const []), {g(_h, KanaTable.basic)});
      }
      expect(HomeWidgetKind.quiz.scripts, isFalse);
      expect(HomeWidgetKind.byName('tellApart'), HomeWidgetKind.tellApart);
    });

    test('pool file: the groups with kind, tip and kana', () async {
      final l = await l10n('id');
      final json = widgetPoolJson(
        kind: HomeWidgetKind.tellApart,
        groups: {g(_k, KanaTable.combined)},
        l: l,
        words: _words,
      );
      expect(json['kind'], 'tellApart');
      expect(json['groups'], ['katakana.basic']);
      final mirip = (json['mirip'] as List).cast<Map<String, Object?>>();
      expect(mirip, hasLength(11));
      final k0 = mirip.first;
      expect(k0['id'], 'k0');
      expect(k0['s'], 'k');
      expect(k0['kind'], 'arah goresan');
      expect(k0['tip'], l.miripTipK1);
      expect(k0['kana'], [
        {'k': 'シ', 'r': 'shi'},
        {'k': 'ン', 'r': 'n'},
        {'k': 'ツ', 'r': 'tsu'},
        {'k': 'ソ', 'r': 'so'},
      ]);
      final labels = json['labels'] as Map<String, String>;
      expect(labels['tellApartAsk'], 'Mana yang {romaji}?');
      expect(labels['tellApartName'], 'Bedakan');
      expect(labels['miripName'], 'Huruf mirip');

      final both = widgetPoolJson(
        kind: HomeWidgetKind.mirip,
        groups: {g(_h, KanaTable.basic), g(_k, KanaTable.basic)},
        l: await l10n('en'),
        words: _words,
      );
      final groups = (both['mirip'] as List).cast<Map<String, Object?>>();
      expect(groups, hasLength(24));
      expect(groups[11]['kind'], 'same body, different here');
      // Every kana of a group has its romaji.
      for (final group in groups) {
        for (final k in (group['kana'] as List).cast<Map>()) {
          expect(k['r'], romajiOf(k['k'] as String), reason: '$k');
        }
      }
      // The other widgets get no groups.
      expect(
        widgetPoolJson(
          kind: HomeWidgetKind.quiz,
          groups: {g(_h, KanaTable.basic)},
          l: l,
          words: _words,
        ).containsKey('mirip'),
        isFalse,
      );
    });

    testWidgets(
      'pictures: every group and kana, light and dark, per language',
      (tester) async {
        final folder = tempFolder();
        final id = await l10n('id');
        Future<bool> ensure(AppLocalizations l) async => (await tester.runAsync(
          () => MiripWidgetArt.ensure(
            folder: folder,
            l: l,
            view: tester.view,
            strokes: _strokes,
          ),
        ))!;

        expect(MiripWidgetArt.isCurrent(folder, 'id'), isFalse);
        expect(await ensure(id), isTrue);
        expect(MiripWidgetArt.isCurrent(folder, 'id'), isTrue);
        final pngs = Directory('$folder/mirip')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.png'))
            .toList();
        // 24 groups + 62 kana, two themes.
        expect(MiripWidgetArt.count, (24 + 62) * 2);
        expect(pngs, hasLength(MiripWidgetArt.count));
        for (final theme in ['light', 'dark']) {
          final group = File('$folder/mirip/$theme/h11.png').readAsBytesSync();
          expect(pngSize(group), (900, 252));
          final kana = File('$folder/mirip/$theme/k0_3.png').readAsBytesSync();
          expect(pngSize(kana), (360, 360));
        }
        // Current: nothing to do. Another language: drawn again.
        expect(await ensure(id), isFalse);
        expect(await ensure(await l10n('en')), isTrue);
        expect(MiripWidgetArt.isCurrent(folder, 'en'), isTrue);
        expect(
          Directory(folder).listSync().map((e) => e.path.split('/').last),
          ['mirip'],
        );
      },
    );

    testWidgets('setup screen: Hiragana and Katakana with their groups', (
      tester,
    ) async {
      Set<KanaGroup>? saved;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('id'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: WidgetConfigScreen(
            kind: HomeWidgetKind.tellApart,
            onSave: (groups) => saved = groups,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Widget Bedakan'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('widget-group-hiragana.basic')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('widget-group-hiragana.dakuten')),
        findsNothing,
      );
      expect(find.text('13 kelompok huruf mirip'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('widget-group-katakana.basic')),
      );
      await tester.pump();
      expect(find.text('24 kelompok huruf mirip'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('widget-group-hiragana.basic')),
      );
      await tester.pump();
      expect(find.text('11 kelompok huruf mirip'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('widget-config-save')));
      await tester.pump();
      expect(saved, {g(_k, KanaTable.basic)});
      expect(find.text('Menyiapkan gambar…'), findsOneWidget);
    });

    test('a link with a group', () {
      final link = KanaLink.fromMap({
        'kana': 'ね',
        'romaji': 'ne',
        'katakana': false,
        'tab': 'write',
        'mirip': 'h11',
      })!;
      expect(link.mirip, 'h11');
      expect(KanaLink.fromMap({'kana': 'ね', 'mirip': ''})!.mirip, isNull);
    });

    testWidgets('a widget tap opens the group in the Mirip tab and plays it', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({'language': 'id'});
      await preload(tester);
      final channel = FakeWidgetChannel(
        startLink: const KanaLink(
          kana: 'シ',
          romaji: 'shi',
          katakana: true,
          mirip: 'k5',
        ),
      );
      HomeWidgetChannel.instance = channel;
      final settings = await AppSettings.load();
      await tester.pumpWidget(MainApp(settings: settings));
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(find.byType(KanaSheet), findsNothing);
      expect(find.widgetWithText(AppBar, 'Katakana'), findsOneWidget);
      final playing = tester
          .stateList<MiripCardState>(find.byType(MiripCard))
          .where((s) => s.playing)
          .toList();
      expect(playing, hasLength(1));
      expect(playing.single.widget.group, miripById('k5')!.group);
      // Its card is on screen.
      final box = tester.getRect(find.byWidget(playing.single.widget));
      expect(
        box.top,
        lessThan(
          tester.view.physicalSize.height / tester.view.devicePixelRatio,
        ),
      );
      expect(box.bottom, greaterThan(0));

      // A second tap, on a hiragana group, while the app runs.
      channel.linkController.add(
        const KanaLink(kana: 'ね', romaji: 'ne', katakana: false, mirip: 'h11'),
      );
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(find.widgetWithText(AppBar, 'Hiragana'), findsOneWidget);
      expect(
        tester
            .stateList<MiripCardState>(find.byType(MiripCard))
            .where(
              (s) => s.playing && s.widget.group == miripById('h11')!.group,
            ),
        hasLength(1),
      );
    });
  });

  test('ARB: the new texts exist in both languages', () {
    final en = jsonDecode(
      File('lib/l10n/app_en.arb').readAsStringSync(),
    ) as Map<String, dynamic>;
    final id = jsonDecode(
      File('lib/l10n/app_id.arb').readAsStringSync(),
    ) as Map<String, dynamic>;
    for (final key in [
      'lockStyleMirip',
      'lockPoolGroups',
      'lockMiripFooter',
      'widgetMiripName',
      'widgetTellApartName',
      'widgetTellApartAsk',
      'widgetArtPreparing',
    ]) {
      expect(en[key], isA<String>(), reason: key);
      expect(id[key], isA<String>(), reason: key);
      expect(id[key], isNot(en[key]), reason: key);
    }
  });
}
