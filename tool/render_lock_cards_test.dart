// Renders the lock cards to PNG with the same off-screen code the phone
// uses (renderWidgetPng), at the phone's size, with a real Japanese font.
// Not part of `flutter test`: it needs the host's Noto Sans CJK fonts.
//
//   flutter test tool/render_lock_cards_test.dart \
//     --dart-define=OUT=$HOME/japanese_flow_shots
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:japanese_flow/l10n/app_localizations.dart';
import 'package:japanese_flow/lock/kana_pool.dart';
import 'package:japanese_flow/lock/kana_words.dart';
import 'package:japanese_flow/lock/lock_card.dart';
import 'package:japanese_flow/lock/lock_style.dart';
import 'package:japanese_flow/lock/widget_png.dart';
import 'package:japanese_flow/strokes/kana_strokes.dart';

const _fonts = [
  '/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc',
  '/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc',
];

void main() {
  testWidgets('render lock cards', (tester) async {
    const out = String.fromEnvironment('OUT', defaultValue: '/tmp');
    await tester.runAsync(() async {
      // The test engine's default family; the cards set no family, like
      // the app (system font).
      for (final family in ['FlutterTest', 'Roboto', 'Noto Sans CJK JP']) {
        final loader = FontLoader(family);
        for (final path in _fonts) {
          final bytes = File(path).readAsBytesSync();
          loader.addFont(Future.value(ByteData.sublistView(bytes)));
        }
        await loader.load();
      }
    });
    final strokes = KanaStrokes.fromJson(
      File('assets/kana_strokes.json').readAsStringSync(),
    );
    final words = KanaWords.fromJson(
      File('assets/kana_words.json').readAsStringSync(),
    );
    final pool = kanaPool(allKanaGroups.toSet());
    // Oppo CPH2505: 1080 x 2412 px at 2.7 -> 400 x 893 dp.
    const size = Size(400, 893.33);
    const ratio = 2.7;
    final shots = [
      for (final style in LockStyle.values) ('id', style, 'ka'),
      ('id', LockStyle.poster, 'wo'),
      ('en', LockStyle.poster, 'kya'),
      ('id', LockStyle.strokes, 'kya'),
      ('id', LockStyle.pair, 'ryo'),
    ];
    for (final (lang, style, romaji) in shots) {
      final l = await AppLocalizations.delegate.load(Locale(lang));
      final kana = pool.firstWhere((k) => k.romaji == romaji);
      final png = await tester.runAsync(
        () => renderWidgetPng(
          LockCard(
            style: style,
            fontFamily: 'Noto Sans CJK JP',
            data: LockCardData.of(kana, l, strokes: strokes, words: words),
          ),
          view: tester.view,
          size: size,
          pixelRatio: ratio,
        ),
      );
      final name = '$out/jf1_card_${style.name}_${romaji}_$lang.png';
      File(name).writeAsBytesSync(png!);
      // ignore: avoid_print
      print('$name ${png.length}');
    }
  });
}
