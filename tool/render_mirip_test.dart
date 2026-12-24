// Renders the Mirip tab to PNG (off screen, like the lock cards) with the
// host's Noto Sans CJK, so the kana text is exact. Not part of `flutter
// test`: it needs those fonts.
//
//   flutter test tool/render_mirip_test.dart --dart-define=OUT=$HOME/jf_mirip
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_flow/l10n/app_localizations.dart';
import 'package:japanese_flow/lock/widget_png.dart';
import 'package:japanese_flow/mirip/mirip_tab.dart';
import 'package:japanese_flow/strokes/kana_strokes.dart';
import 'package:japanese_flow/theme.dart';
import 'package:material_ui/material_ui.dart';

const _fonts = [
  '/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc',
  '/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc',
];

void main() {
  testWidgets('render the Mirip tab', (tester) async {
    const out = String.fromEnvironment('OUT', defaultValue: '/tmp');
    await tester.runAsync(() async {
      for (final family in ['FlutterTest', 'Roboto', 'Noto Sans CJK JP']) {
        final loader = FontLoader(family);
        for (final path in _fonts) {
          final bytes = File(path).readAsBytesSync();
          loader.addFont(Future.value(ByteData.sublistView(bytes)));
        }
        await loader.load();
      }
      // The Lucide icons (flutter test draws unknown fonts as boxes).
      await (FontLoader('packages/lucide_icons_flutter/Lucide')..addFont(
            rootBundle.load('packages/lucide_icons_flutter/assets/lucide.ttf'),
          ))
          .load();
    });
    final strokes = KanaStrokes.fromJson(
      File('assets/kana_strokes.json').readAsStringSync(),
    );
    final shots = [
      for (final katakana in [false, true])
        for (final dark in [false, true])
          for (final lang in ['id', 'en']) (katakana, dark, lang, null),
      // Mid-animation frames.
      (false, false, 'id', 0.5),
      (false, false, 'id', 0.85),
      (true, true, 'id', 0.6),
    ];
    for (final (katakana, dark, lang, playAt) in shots) {
      final theme = dark ? darkTheme : lightTheme;
      const size = Size(390, 3300);
      final png = await tester.runAsync(
        () => renderWidgetPng(
          Localizations(
            locale: Locale(lang),
            delegates: AppLocalizations.localizationsDelegates,
            child: MediaQuery(
              data: const MediaQueryData(size: size),
              child: Theme(
                data: theme,
                child: Material(
                  color: theme.scaffoldBackgroundColor,
                  child: SizedBox.fromSize(
                    size: size,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: MiripTab(
                        katakana: katakana,
                        strokes: strokes,
                        playAt: playAt,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          view: tester.view,
          size: size,
          pixelRatio: 2,
        ),
      );
      final name =
          '$out/mirip_${katakana ? 'kata' : 'hira'}_'
          '${dark ? 'dark' : 'light'}_$lang'
          '${playAt == null ? '' : '_play${(playAt * 100).round()}'}.png';
      File(name).writeAsBytesSync(png!);
      // ignore: avoid_print
      print('$name ${png.length}');
    }
  });
}
