import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_flow/about/app_version.dart';
import 'package:japanese_flow/about/web_link.dart';
import 'package:japanese_flow/app_bottom_bar.dart';
import 'package:japanese_flow/home_widgets/home_widget_channel.dart';
import 'package:japanese_flow/home_widgets/home_widget_kind.dart';
import 'package:japanese_flow/lock/kana_words.dart';
import 'package:japanese_flow/lock/lock_style.dart';
import 'package:japanese_flow/main.dart';
import 'package:japanese_flow/settings.dart';
import 'package:japanese_flow/strokes/kana_strokes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The widgets' Android side, faked: one Kana and two Kuis widgets placed.
class _Widgets extends HomeWidgetChannel {
  @override
  Future<String?> folder() async => null;

  @override
  Future<void> refresh([List<int>? ids]) async {}

  @override
  Future<Map<HomeWidgetKind, int>> counts() async => {
    HomeWidgetKind.kana: 1,
    HomeWidgetKind.quiz: 2,
  };

  @override
  Future<KanaLink?> initialLink() async => null;

  @override
  Stream<KanaLink> get links => const Stream.empty();
}

Future<AppSettings> _pump(
  WidgetTester tester, {
  String language = 'id',
  String? startPage,
  String? startSub,
}) async {
  SharedPreferences.setMockInitialValues({'language': language});
  HomeWidgetChannel.instance = _Widgets();
  await tester.runAsync(() => (KanaStrokes.load(), KanaWords.load()).wait);
  tester.view.physicalSize = const Size(390, 1600) * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final settings = await AppSettings.load();
  await tester.pumpWidget(
    MainApp(settings: settings, startPage: startPage, startSub: startSub),
  );
  await tester.pumpAndSettle();
  return settings;
}

Finder _title(String text) => find.widgetWithText(AppBar, text);

Finder _row(String topic) => find.byKey(ValueKey('settings-row-$topic'));

/// The text under a Pengaturan row (its current value).
String _value(WidgetTester tester, String topic) => tester
    .widgetList<Text>(
      find.descendant(of: _row(topic), matching: find.byType(Text)),
    )
    .last
    .data!;

Future<void> _openSettingsFromMenu(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Menu'));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('menu-settings')));
  await tester.pumpAndSettle();
}

void main() {
  test('the shown version is the pubspec version', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final version = RegExp(
      r'^version:\s*([^+\s]+)',
      multiLine: true,
    ).firstMatch(pubspec)!.group(1);
    expect(appVersion, version);
  });

  testWidgets('the menu has Pengaturan under Aplikasi; it opens the list', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    final heading = find.text('APLIKASI');
    final item = find.byKey(const ValueKey('menu-settings'));
    expect(heading, findsOneWidget);
    expect(item, findsOneWidget);
    expect(
      find.descendant(of: item, matching: find.text('Pengaturan')),
      findsOneWidget,
    );
    // Below the Kana group, the heading right above the item.
    expect(
      tester.getTopLeft(find.text('KANA')).dy,
      lessThan(tester.getTopLeft(heading).dy),
    );
    expect(tester.getTopLeft(heading).dy, lessThan(tester.getTopLeft(item).dy));

    await tester.tap(item);
    await tester.pumpAndSettle();
    expect(_title('Pengaturan'), findsOneWidget);
    // The bottom bar: Pengaturan is the current page, still three items.
    final bar = find.byType(AppBottomBar);
    expect(
      find.descendant(of: bar, matching: find.text('Pengaturan')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: bar, matching: find.text('Akun')),
      findsOneWidget,
    );
    for (final heading in ['BELAJAR DI LUAR APLIKASI', 'TAMPILAN', 'TENTANG']) {
      expect(find.text(heading), findsOneWidget);
    }
    expect(_value(tester, 'lock'), 'Mati');
    expect(_value(tester, 'widgets'), '6 jenis · terpasang 3');
    expect(_value(tester, 'theme'), 'Sistem');
    expect(_value(tester, 'language'), 'Indonesia');
    expect(_value(tester, 'about'), 'Versi $appVersion · data goresan KanjiVG');
  });

  testWidgets('each row opens its page; Back returns to the list', (
    tester,
  ) async {
    await _pump(tester, startPage: 'settings');
    final pages = {
      'lock': ('Layar kunci', 'Kana di layar kunci'),
      'widgets': ('Widget di beranda', 'Tambah ke beranda'),
      'theme': ('Tema', 'Terang'),
      'language': ('Bahasa', 'English'),
      'about': ('Tentang', 'Kebijakan privasi'),
    };
    for (final MapEntry(key: topic, value: (title, content)) in pages.entries) {
      // The arrow in the top bar.
      await tester.tap(_row(topic));
      await tester.pumpAndSettle();
      expect(_title(title), findsOneWidget, reason: topic);
      expect(find.text(content), findsWidgets, reason: topic);
      expect(
        find.descendant(
          of: find.byType(AppBottomBar),
          matching: find.text('Pengaturan'),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('sub-page-back')));
      await tester.pumpAndSettle();
      expect(_title('Pengaturan'), findsOneWidget, reason: topic);
      expect(_row(topic), findsOneWidget);

      // The system Back.
      await tester.tap(_row(topic));
      await tester.pumpAndSettle();
      expect(_title(title), findsOneWidget, reason: topic);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(_title('Pengaturan'), findsOneWidget, reason: topic);
    }
  });

  testWidgets('the bar item and the menu take a sub-page back to the list', (
    tester,
  ) async {
    await _pump(tester, startPage: 'settings', startSub: 'theme');
    expect(_title('Tema'), findsOneWidget);
    // Akun and back: the sub-page is still open.
    await tester.tap(find.text('Akun'));
    await tester.pumpAndSettle();
    expect(_title('Akun'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(_title('Tema'), findsOneWidget);
    // The current page's item: back to the list.
    await tester.tap(
      find.descendant(
        of: find.byType(AppBottomBar),
        matching: find.text('Pengaturan'),
      ),
    );
    await tester.pumpAndSettle();
    expect(_title('Pengaturan'), findsOneWidget);
    // Picked in the menu: the list too.
    await tester.tap(_row('language'));
    await tester.pumpAndSettle();
    await _openSettingsFromMenu(tester);
    expect(_title('Pengaturan'), findsOneWidget);
  });

  testWidgets('a theme change on Tema updates the row value', (tester) async {
    final settings = await _pump(tester, startPage: 'settings');
    await tester.tap(_row('theme'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gelap'));
    await tester.pumpAndSettle();
    expect(settings.themeMode, ThemeMode.dark);
    // The page stays open across the theme change.
    expect(_title('Tema'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('sub-page-back')));
    await tester.pumpAndSettle();
    expect(_value(tester, 'theme'), 'Gelap');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('theme_mode'), 'dark');
  });

  testWidgets('the lock row follows the lock settings', (tester) async {
    final settings = await _pump(tester, startPage: 'settings');
    settings.lock.style = LockStyle.poster;
    settings.lock.enabled = true;
    await tester.pump();
    expect(_value(tester, 'lock'), 'Aktif · gaya Poster + kata');
    settings.lock.enabled = false;
    await tester.pump(const Duration(seconds: 1));
    expect(_value(tester, 'lock'), 'Mati');
  });

  testWidgets('a language switch changes the row titles', (tester) async {
    final settings = await _pump(tester, startPage: 'settings');
    for (final title in [
      'Layar kunci',
      'Widget di beranda',
      'Tema',
      'Bahasa',
      'Tentang Japanese Flow',
    ]) {
      expect(find.text(title), findsOneWidget);
    }
    await tester.tap(_row('language'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(settings.language, AppLanguage.en);
    expect(_title('Language'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('sub-page-back')));
    await tester.pumpAndSettle();
    expect(_title('Settings'), findsOneWidget);
    for (final title in [
      'Lock screen',
      'Home-screen widgets',
      'Theme',
      'Language',
      'About Japanese Flow',
      'LEARNING OUTSIDE THE APP',
      'APPEARANCE',
      'ABOUT',
    ]) {
      expect(find.text(title), findsOneWidget, reason: title);
    }
    expect(_value(tester, 'lock'), 'Off');
    expect(_value(tester, 'widgets'), '6 kinds · 3 placed');
    expect(_value(tester, 'language'), 'English');
  });

  testWidgets('Akun: version, credit, privacy link, Pengaturan shortcut', (
    tester,
  ) async {
    final opened = <Uri>[];
    final open = WebLink.open;
    WebLink.open = (url) async {
      opened.add(url);
      return true;
    };
    addTearDown(() => WebLink.open = open);
    await _pump(tester);
    await tester.tap(find.text('Akun'));
    await tester.pumpAndSettle();
    expect(_title('Akun'), findsOneWidget);
    expect(find.text('Japanese Flow'), findsOneWidget);
    expect(find.text('Versi $appVersion'), findsOneWidget);
    expect(find.text('Data goresan: KanjiVG (CC BY-SA 3.0)'), findsOneWidget);
    // The settings are gone from Akun.
    expect(find.text('Kana di layar kunci'), findsNothing);
    expect(find.text('Terang'), findsNothing);

    await tester.tap(find.text('Kebijakan privasi'));
    await tester.pump();
    expect(opened, [
      Uri.parse('https://wargasipil.github.io/japanese_flow/privacy.html'),
    ]);

    await tester.tap(find.byKey(const ValueKey('account-settings')));
    await tester.pumpAndSettle();
    expect(_title('Pengaturan'), findsOneWidget);
    expect(_row('lock'), findsOneWidget);
  });

  testWidgets('Pengaturan > Tentang shows the credit too', (tester) async {
    await _pump(tester, startPage: 'settings', startSub: 'about');
    expect(_title('Tentang'), findsOneWidget);
    expect(find.text('Data goresan: KanjiVG (CC BY-SA 3.0)'), findsOneWidget);
    expect(find.text('Versi $appVersion'), findsOneWidget);
  });
}
