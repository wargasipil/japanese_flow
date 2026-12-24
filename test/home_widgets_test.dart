import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_flow/home_widgets/home_widget_channel.dart';
import 'package:japanese_flow/home_widgets/home_widget_kind.dart';
import 'package:japanese_flow/home_widgets/widget_config_app.dart';
import 'package:japanese_flow/home_widgets/widget_config_screen.dart';
import 'package:japanese_flow/home_widgets/widget_files.dart';
import 'package:japanese_flow/home_widgets/widget_pool_file.dart';
import 'package:japanese_flow/home_widgets/widgets_card.dart';
import 'package:japanese_flow/kana.dart';
import 'package:japanese_flow/kana_sheet/kana_sheet.dart';
import 'package:japanese_flow/l10n/app_localizations.dart';
import 'package:japanese_flow/lock/kana_pool.dart';
import 'package:japanese_flow/lock/kana_words.dart';
import 'package:japanese_flow/main.dart';
import 'package:japanese_flow/settings.dart';
import 'package:japanese_flow/strokes/kana_strokes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _words = KanaWords.fromJson(
  File('assets/kana_words.json').readAsStringSync(),
);

Future<AppLocalizations> l10n(String code) =>
    AppLocalizations.delegate.load(Locale(code));

KanaGroup g(KanaScript script, KanaTable table) =>
    (script: script, table: table);

/// The Android side, faked: a real folder for the files, and a record of
/// every call.
class FakeWidgetChannel extends HomeWidgetChannel {
  FakeWidgetChannel({
    this.dir,
    this.canPin = true,
    this.installed = const {},
    this.startLink,
  });

  final String? dir;
  final bool canPin;
  final Map<HomeWidgetKind, int> installed;
  KanaLink? startLink;
  final linkController = StreamController<KanaLink>.broadcast();
  final refreshed = <List<int>?>[];
  final pins = <(HomeWidgetKind, String)>[];
  final done = <int>[];
  int cancels = 0;

  @override
  Future<String?> folder() async => dir;

  @override
  Future<void> refresh([List<int>? ids]) async => refreshed.add(ids);

  @override
  Future<Map<HomeWidgetKind, int>> counts() async => installed;

  @override
  Future<bool> pin(HomeWidgetKind kind, String pendingPath) async {
    pins.add((kind, pendingPath));
    return canPin;
  }

  @override
  Future<KanaLink?> initialLink() async {
    final link = startLink;
    startLink = null;
    return link;
  }

  @override
  Stream<KanaLink> get links => linkController.stream;

  @override
  Future<void> configDone(int id) async => done.add(id);

  @override
  Future<void> configCancel() async => cancels++;
}

String tempFolder() {
  final dir = Directory.systemTemp.createTempSync('jf_widgets');
  addTearDown(() => dir.deleteSync(recursive: true));
  return dir.path;
}

Map<String, dynamic> readJson(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

Future<void> preload(WidgetTester tester) =>
    tester.runAsync(() => (KanaStrokes.load(), KanaWords.load()).wait);

Widget localized(Widget home, {String locale = 'id'}) => MaterialApp(
  locale: Locale(locale),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  home: home,
);

void main() {
  tearDown(() => HomeWidgetChannel.instance = HomeWidgetChannel());

  group('pool file', () {
    test('Kana, Hiragana Dasar, Indonesian: kana, words and texts', () async {
      final json = widgetPoolJson(
        kind: HomeWidgetKind.kana,
        groups: {defaultWidgetGroup},
        l: await l10n('id'),
        words: _words,
      );
      expect(json['kind'], 'kana');
      expect(json['lang'], 'id');
      expect(json['groups'], ['hiragana.basic']);
      final kana = json['kana']! as List;
      expect(kana, hasLength(46));
      expect(kana.first, {
        'k': 'あ',
        'r': 'a',
        's': 'h',
        'o': 'ア',
        'w': 'あめ',
        'wr': 'ame',
        'm': 'hujan',
      });
      final labels = json['labels']! as Map;
      expect(labels['reveal'], 'Lihat bacaan');
      expect(labels['hiragana'], 'Hiragana');
      expect(labels['quizAsk'], 'Bacanya apa?');
      expect(labels['quizWrong'], 'Hampir! {kana} = {romaji}');
      expect(labels['quizScore'], 'Hari ini: {right} benar dari {total}');
      expect(labels['more'], 'Lagi');
      // Every romaji of the three tables, once (ji and zu come twice).
      final romaji = json['romaji']! as List;
      expect(romaji, hasLength(46 + 25 + 33 - 2));
      expect(romaji.toSet(), hasLength(romaji.length));
      expect(romaji, containsAll(['kya', 'ji', 'n']));
      // It is plain JSON for Kotlin.
      expect(jsonDecode(jsonEncode(json)), json);
    });

    test('katakana groups in English', () async {
      final json = widgetPoolJson(
        kind: HomeWidgetKind.word,
        groups: {
          g(KanaScript.katakana, KanaTable.combined),
          g(KanaScript.katakana, KanaTable.dakuten),
        },
        l: await l10n('en'),
        words: _words,
      );
      expect(json['lang'], 'en');
      // In table order, whatever order they were ticked in.
      expect(json['groups'], ['katakana.dakuten', 'katakana.combined']);
      final kana = (json['kana']! as List).cast<Map>();
      expect(kana, hasLength(25 + 33));
      expect(kana.first['k'], 'ガ');
      expect(kana.first['s'], 'k');
      expect(kana.first['o'], 'が');
      expect(kana.first['m'], _words['ガ']!.meaningEn);
      expect(kana.last['k'], 'ピョ');
      // Every kana of the tables has a word.
      expect(kana.where((k) => k['w'] == null), isEmpty);
      final labels = json['labels']! as Map;
      expect(labels['reveal'], 'Show reading');
      expect(labels['quizScore'], 'Today: {right} of {total} right');
    });

    test('Pasangan picks tables: katakana ticks become hiragana', () async {
      final json = widgetPoolJson(
        kind: HomeWidgetKind.pair,
        groups: {g(KanaScript.katakana, KanaTable.basic)},
        l: await l10n('id'),
        words: _words,
      );
      expect(json['groups'], ['hiragana.basic']);
      final first = (json['kana']! as List).first as Map;
      expect(first['k'], 'あ');
      expect(first['o'], 'ア');
      expect(HomeWidgetKind.pair.groupChoices, hasLength(3));
      expect(HomeWidgetKind.kana.groupChoices, hasLength(6));
    });

    test('files: write, read back, list, pending', () async {
      final l = await l10n('id');
      final files = WidgetFiles(tempFolder());
      files.write(
        12,
        kind: HomeWidgetKind.quiz,
        groups: {g(KanaScript.katakana, KanaTable.basic)},
        l: l,
        words: _words,
      );
      files.write(
        3,
        kind: HomeWidgetKind.pair,
        groups: {},
        l: l,
        words: _words,
      );
      File('${files.folder}/notes.json').writeAsStringSync('{}');
      final read = files.read(12)!;
      expect(read.kind, HomeWidgetKind.quiz);
      expect(read.groups, {g(KanaScript.katakana, KanaTable.basic)});
      expect(read.lang, 'id');
      expect(files.read(3)!.groups, {defaultWidgetGroup});
      expect(files.read(99), isNull);
      expect(files.list().map((w) => w.id), [3, 12]);
      expect(File('${files.folder}/12.json.tmp').existsSync(), isFalse);

      final pending = files.writePending(
        kind: HomeWidgetKind.kana,
        groups: {defaultWidgetGroup},
        l: l,
        words: _words,
      );
      expect(pending, startsWith('${files.folder}/pending/kana_'));
      expect(readJson(pending)['kind'], 'kana');
      // Pending files are not widgets yet.
      expect(files.list(), hasLength(2));
    });
  });

  group('setup screen', () {
    testWidgets('Hiragana Dasar first, at least one box stays on', (
      tester,
    ) async {
      Set<KanaGroup>? saved;
      await tester.pumpWidget(
        localized(
          WidgetConfigScreen(
            kind: HomeWidgetKind.quiz,
            onSave: (groups) => saved = groups,
          ),
        ),
      );
      expect(find.text('Widget Kuis'), findsOneWidget);
      expect(find.text('46 kana dalam acakan'), findsOneWidget);
      expect(find.text('KATAKANA'), findsOneWidget);

      final basic = find.byKey(const ValueKey('widget-group-hiragana.basic'));
      await tester.tap(basic);
      await tester.pump();
      expect(find.text('46 kana dalam acakan'), findsOneWidget);
      expect(find.text('Pilih minimal satu kelompok kana.'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('widget-group-katakana.basic')),
      );
      await tester.pump();
      expect(find.text('92 kana dalam acakan'), findsOneWidget);
      await tester.tap(basic);
      await tester.pump();
      expect(find.text('46 kana dalam acakan'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('widget-config-save')));
      await tester.pump();
      expect(saved, {g(KanaScript.katakana, KanaTable.basic)});
    });

    testWidgets('Pasangan: only Dasar, Dakuten, Gabungan', (tester) async {
      await tester.pumpWidget(
        localized(
          WidgetConfigScreen(kind: HomeWidgetKind.pair, onSave: (_) {}),
          locale: 'en',
        ),
      );
      expect(find.text('Pair widget'), findsOneWidget);
      expect(
        find.text(
          'Pick the kana tables. This widget always shows both the hiragana '
          'and the katakana.',
        ),
        findsOneWidget,
      );
      for (final table in ['basic', 'dakuten', 'combined']) {
        expect(
          find.byKey(ValueKey('widget-group-hiragana.$table')),
          findsOneWidget,
        );
        expect(
          find.byKey(ValueKey('widget-group-katakana.$table')),
          findsNothing,
        );
      }
      expect(find.text('KATAKANA'), findsNothing);
      expect(find.text('46 kana in the shuffle'), findsOneWidget);
    });

    testWidgets('from the launcher: saves the file and says done', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({'language': 'id'});
      await preload(tester);
      final folder = tempFolder();
      final channel = FakeWidgetChannel(dir: folder);
      HomeWidgetChannel.instance = channel;
      // Reconfigure: the widget had Dakuten.
      WidgetFiles(folder).write(
        12,
        kind: HomeWidgetKind.pair,
        groups: {g(KanaScript.hiragana, KanaTable.dakuten)},
        l: await l10n('id'),
        words: _words,
      );
      await tester.pumpWidget(
        WidgetConfigApp(
          settings: await AppSettings.load(),
          route: parseWidgetConfigRoute('/widget-config?id=12&kind=pair')!,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Widget Pasangan'), findsOneWidget);
      expect(find.text('25 kana dalam acakan'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('widget-group-hiragana.basic')),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('widget-config-save')));
      await tester.pumpAndSettle();
      expect(channel.done, [12]);
      expect(readJson('$folder/12.json')['groups'], [
        'hiragana.basic',
        'hiragana.dakuten',
      ]);

      await tester.tap(find.byTooltip('Tutup'));
      expect(channel.cancels, 1);
    });

    test('the setup route', () {
      expect(parseWidgetConfigRoute('/widget-config?id=7&kind=quiz'), (
        id: 7,
        kind: HomeWidgetKind.quiz,
      ));
      expect(parseWidgetConfigRoute('/'), isNull);
      expect(parseWidgetConfigRoute('/widget-config?id=0&kind=quiz'), isNull);
      expect(parseWidgetConfigRoute('/widget-config?id=7&kind=x'), isNull);
    });
  });

  group('Pengaturan > Widget di beranda', () {
    Future<FakeWidgetChannel> pumpCard(
      WidgetTester tester, {
      bool canPin = true,
    }) async {
      await preload(tester);
      tester.view.physicalSize = const Size(390, 1400) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final channel = FakeWidgetChannel(
        dir: tempFolder(),
        canPin: canPin,
        installed: {HomeWidgetKind.quiz: 2, HomeWidgetKind.kana: 1},
      );
      HomeWidgetChannel.instance = channel;
      await tester.pumpWidget(
        localized(Scaffold(body: ListView(children: const [WidgetsCard()]))),
      );
      await tester.pumpAndSettle();
      return channel;
    }

    testWidgets('six widgets with how many are placed', (tester) async {
      await pumpCard(tester);
      expect(find.text('Widget di beranda'), findsOneWidget);
      for (final name in [
        'Kana',
        'Kata',
        'Kuis',
        'Pasangan',
        'Huruf mirip',
        'Bedakan',
      ]) {
        expect(find.textContaining(name), findsWidgets);
      }
      expect(find.text('Terpasang: 2'), findsOneWidget);
      expect(find.text('Terpasang: 1'), findsOneWidget);
      expect(find.text('Terpasang: 0'), findsNWidgets(4));
      expect(find.text('Tambah ke beranda'), findsNWidgets(6));
    });

    testWidgets('add: pick the kana, then the pool file goes to the pin', (
      tester,
    ) async {
      final channel = await pumpCard(tester);
      await tester.tap(find.byKey(const ValueKey('widget-add-quiz')));
      await tester.pumpAndSettle();
      expect(find.text('Widget Kuis'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('widget-group-hiragana.dakuten')),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('widget-config-save')));
      await tester.pumpAndSettle();

      expect(channel.pins, hasLength(1));
      final (kind, path) = channel.pins.single;
      expect(kind, HomeWidgetKind.quiz);
      final json = readJson(path);
      expect(json['kind'], 'quiz');
      expect(json['groups'], ['hiragana.basic', 'hiragana.dakuten']);
      expect(json['kana'], hasLength(71));
      expect(
        find.text(
          'Konfirmasi di jendela yang muncul untuk memasang widget di '
          'beranda.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('a launcher that cannot pin gets the steps by hand', (
      tester,
    ) async {
      final channel = await pumpCard(tester, canPin: false);
      await tester.tap(find.byKey(const ValueKey('widget-add-pair')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('widget-config-save')));
      await tester.pumpAndSettle();
      expect(find.text('Tambahkan secara manual'), findsOneWidget);
      expect(find.textContaining('seret widget Pasangan'), findsOneWidget);
      // The prepared file is dropped again.
      expect(File(channel.pins.single.$2).existsSync(), isFalse);
    });
  });

  group('app', () {
    Future<(FakeWidgetChannel, AppSettings)> pumpApp(
      WidgetTester tester, {
      KanaLink? startLink,
      String? folder,
    }) async {
      SharedPreferences.setMockInitialValues({'language': 'id'});
      await preload(tester);
      final channel = FakeWidgetChannel(dir: folder, startLink: startLink);
      HomeWidgetChannel.instance = channel;
      final settings = await AppSettings.load();
      await tester.pumpWidget(MainApp(settings: settings));
      await tester.pump();
      await tester.pump();
      return (channel, settings);
    }

    testWidgets('a widget tap that started the app opens Coba tulis', (
      tester,
    ) async {
      await pumpApp(
        tester,
        startLink: const KanaLink(
          kana: 'か',
          romaji: 'ka',
          katakana: false,
          tab: KanaSheetTab.trace,
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      final sheet = tester.widget<KanaSheet>(find.byType(KanaSheet));
      expect(sheet.kana, 'か');
      expect(sheet.tab, KanaSheetTab.trace);
      expect(find.text('Ikuti bentuk samar dengan jarimu.'), findsOneWidget);
    });

    testWidgets('a widget tap while the app runs opens Cara menulis', (
      tester,
    ) async {
      final (channel, _) = await pumpApp(tester);
      expect(find.byType(KanaSheet), findsNothing);
      channel.linkController.add(
        const KanaLink(kana: 'ネ', romaji: 'ne', katakana: true),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      final sheet = tester.widget<KanaSheet>(find.byType(KanaSheet));
      expect(sheet.kana, 'ネ');
      expect(sheet.katakana, isTrue);
      expect(sheet.tab, KanaSheetTab.write);
      expect(find.text('ne'), findsOneWidget);

      // Another tap replaces the open sheet.
      channel.linkController.add(
        const KanaLink(kana: 'さ', romaji: 'sa', katakana: false),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(KanaSheet), findsOneWidget);
      expect(tester.widget<KanaSheet>(find.byType(KanaSheet)).kana, 'さ');
    });

    testWidgets('a language change rewrites the widget files', (tester) async {
      final folder = tempFolder();
      final files = WidgetFiles(folder);
      files.write(
        7,
        kind: HomeWidgetKind.word,
        groups: {g(KanaScript.hiragana, KanaTable.basic)},
        l: await l10n('id'),
        words: _words,
      );
      // Made in English while the app was closed: rewritten in Indonesian.
      files.write(
        8,
        kind: HomeWidgetKind.kana,
        groups: {g(KanaScript.katakana, KanaTable.basic)},
        l: await l10n('en'),
        words: _words,
      );
      final (channel, settings) = await pumpApp(tester, folder: folder);
      await tester.pump();
      expect(readJson('$folder/8.json')['lang'], 'id');
      expect(channel.refreshed, [
        [8],
      ]);

      settings.language = AppLanguage.en;
      await tester.pump();
      await tester.pump();
      await tester.pump();
      final json = readJson('$folder/7.json');
      expect(json['lang'], 'en');
      expect((json['labels'] as Map)['example'], 'Example word');
      final ka = (json['kana'] as List).cast<Map>().firstWhere(
        (k) => k['k'] == 'か',
      );
      expect(ka['m'], 'umbrella');
      // The groups stay.
      expect(json['groups'], ['hiragana.basic']);
      expect(readJson('$folder/8.json')['groups'], ['katakana.basic']);
      expect(channel.refreshed.last, [7, 8]);
    });
  });
}
