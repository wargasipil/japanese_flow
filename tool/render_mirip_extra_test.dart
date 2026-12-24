// Renders the JFM3 pictures with the host's Noto Sans CJK (exact kana):
// the Mirip lock cards at the phone's size, and the look-alike widgets'
// pictures exactly as the app draws them (MiripWidgetArt). Not part of
// `flutter test`: it needs those fonts.
//
//   flutter test tool/render_mirip_extra_test.dart --dart-define=OUT=$HOME/jf_m3
//
// `$OUT/art/mirip/<light|dark>/h10.png` is also the widget picker's sample
// (android res drawable-nodpi / drawable-night-nodpi widget_mirip_sample.png).
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_flow/home_widgets/mirip_widget_art.dart';
import 'package:japanese_flow/l10n/app_localizations.dart';
import 'package:japanese_flow/lock/lock_card.dart';
import 'package:japanese_flow/lock/lock_style.dart';
import 'package:japanese_flow/lock/mirip_card_text.dart';
import 'package:japanese_flow/lock/widget_png.dart';
import 'package:japanese_flow/mirip/mirip_groups.dart';
import 'package:japanese_flow/strokes/kana_strokes.dart';
import 'package:material_ui/material_ui.dart';

const _fonts = [
  '/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc',
  '/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc',
];

void main() {
  testWidgets('render the Mirip lock cards and widget pictures', (
    tester,
  ) async {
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
      await (FontLoader('packages/lucide_icons_flutter/Lucide')..addFont(
            rootBundle.load('packages/lucide_icons_flutter/assets/lucide.ttf'),
          ))
          .load();
    });
    final strokes = KanaStrokes.fromJson(
      File('assets/kana_strokes.json').readAsStringSync(),
    );
    Directory('$out/lock').createSync(recursive: true);
    // Oppo CPH2505: 1080 x 2412 px at 2.7 -> 400 x 893 dp.
    const size = Size(400, 893.33);
    const ratio = 2.7;
    final shots = [
      for (final id in ['h10', 'h11', 'h4', 'h5', 'h7', 'k0', 'k5', 'h_marks'])
        ('id', id),
      ('en', 'h11'),
      ('en', 'k0'),
    ];
    for (final (lang, id) in shots) {
      final l = await AppLocalizations.delegate.load(Locale(lang));
      final png = await tester.runAsync(
        () => renderWidgetPng(
          LockCard(
            style: LockStyle.mirip,
            fontFamily: 'Noto Sans CJK JP',
            data: LockCardData.ofMirip(
              MiripCardText.of(miripById(id)!, l, strokes: strokes),
              l,
            ),
          ),
          view: tester.view,
          size: size,
          pixelRatio: ratio,
        ),
      );
      final name = '$out/lock/lock_mirip_${id}_$lang.png';
      File(name).writeAsBytesSync(png!);
      // ignore: avoid_print
      print('$name ${png.length}');
    }

    for (final lang in ['id', 'en']) {
      final l = await AppLocalizations.delegate.load(Locale(lang));
      final watch = Stopwatch()..start();
      await tester.runAsync(
        () => MiripWidgetArt.ensure(
          folder: '$out/art_$lang',
          l: l,
          view: tester.view,
          strokes: strokes,
          fontFamily: 'Noto Sans CJK JP',
        ),
      );
      // ignore: avoid_print
      print(
        'art $lang: ${MiripWidgetArt.count} pictures in '
        '${watch.elapsedMilliseconds} ms',
      );
    }
  });
}
