import 'dart:io';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../lock/widget_png.dart';
import '../mirip/mirip_groups.dart';
import '../mirip/mirip_painter.dart';
import '../mirip/mirip_still.dart';
import '../mirip/mirip_timeline.dart';
import '../strokes/kana_strokes.dart';
import '../theme.dart';

/// The pictures of the look-alike widgets (E Huruf mirip, F Bedakan). A
/// widget's RemoteViews can't draw strokes, so Flutter draws them ahead into
/// `<widgets>/mirip/<light|dark>/`: `<id>.png` is the group drawn as in the
/// tab, on one line (E); `<id>_<n>.png` its n-th kana alone with the
/// difference in the accent color (F, after an answer). Both themes, since
/// widgets follow the phone's dark mode; transparent, on the widget's
/// surface. Kotlin (`MiripArt.kt`) only loads them.
///
/// Every group of both scripts is drawn (24 groups, 62 kana, x2 themes), so
/// any widget's pool is covered. They carry the link words (\"+ coret\"), so
/// they are drawn again for another language or a new [version].
abstract final class MiripWidgetArt {
  /// Raise when the pictures change.
  static const version = 1;

  /// E's picture, logical pixels (a 4x2 widget's middle line).
  static const groupSize = Size(300, 84);

  /// F's picture: one kana in the left block.
  static const kanaSize = Size(120, 120);
  static const pixelRatio = 3.0;

  static String keyOf(String lang) => 'v$version|$lang';

  static File _keyFile(String folder) => File('$folder/mirip/key');

  /// Whether the pictures in [folder] are made for [lang].
  static bool isCurrent(String folder, String lang) {
    final key = _keyFile(folder);
    return key.existsSync() && key.readAsStringSync() == keyOf(lang);
  }

  /// How many pictures one set has (both themes).
  static int get count => [
    for (final katakana in [false, true])
      for (final entry in miripEntries(katakana: katakana))
        1 + entry.group.kana.length,
  ].fold(0, (a, b) => a + b * 2);

  /// Draws the pictures into [folder] unless they are current. Returns
  /// whether it drew. Written to a fresh folder first and swapped in, so a
  /// widget never loads half a set.
  static Future<bool> ensure({
    required String folder,
    required AppLocalizations l,
    required ui.FlutterView view,
    required KanaStrokes strokes,
    String? fontFamily,
  }) async {
    if (isCurrent(folder, l.localeName)) return false;
    final parts = {for (final p in MiripPart.values) p: l.miripPart(p)};
    final fresh = Directory(
      '$folder/mirip.new${DateTime.now().microsecondsSinceEpoch}',
    );
    try {
      for (final (theme, colors) in [
        ('light', lightTheme.colorScheme),
        ('dark', darkTheme.colorScheme),
      ]) {
        final dir = Directory('${fresh.path}/$theme')
          ..createSync(recursive: true);
        for (final katakana in [false, true]) {
          for (final entry in miripEntries(katakana: katakana)) {
            final group = await renderWidgetPng(
              picture(
                fontFamily: fontFamily,
                child: MiripStill(
                  group: entry.group,
                  strokes: strokes,
                  parts: parts,
                  ink: colors.onSurface,
                  accent: colors.primary,
                  muted: colors.onSurfaceVariant,
                  kanaSize: 54,
                  oneRow: true,
                ),
              ),
              view: view,
              size: groupSize,
              pixelRatio: pixelRatio,
            );
            File('${dir.path}/${entry.id}.png').writeAsBytesSync(group);
            for (final (n, kana) in entry.group.kana.indexed) {
              final drawing = strokes.drawing(kana.kana);
              final png = await renderWidgetPng(
                CustomPaint(
                  size: kanaSize,
                  painter: MiripPainter(
                    drawing: drawing,
                    marks: kana.marks,
                    frame: MiripFrame.full(drawing.length, kana.marks.length),
                    ink: colors.onSurface,
                    accent: colors.primary,
                  ),
                ),
                view: view,
                size: kanaSize,
                pixelRatio: pixelRatio,
              );
              File('${dir.path}/${entry.id}_$n.png').writeAsBytesSync(png);
            }
          }
        }
      }
      File('${fresh.path}/key').writeAsStringSync(keyOf(l.localeName));
      final dest = Directory('$folder/mirip');
      final old = Directory('$folder/mirip.old');
      if (old.existsSync()) old.deleteSync(recursive: true);
      if (dest.existsSync()) dest.renameSync(old.path);
      fresh.renameSync(dest.path);
      if (old.existsSync()) old.deleteSync(recursive: true);
      return true;
    } finally {
      if (fresh.existsSync()) fresh.deleteSync(recursive: true);
    }
  }

  /// [ensure] in [context]'s language and view (read before any await).
  static Future<bool> ensureFor(BuildContext context, String folder) async {
    final l = AppLocalizations.of(context);
    final view = View.of(context);
    final bundle = DefaultAssetBundle.of(context);
    if (isCurrent(folder, l.localeName)) return false;
    final strokes = await KanaStrokes.load(bundle);
    return ensure(folder: folder, l: l, view: view, strokes: strokes);
  }

  /// [child] centred and shrunk to fit, with no text scaling (a picture).
  static Widget picture({required Widget child, String? fontFamily}) =>
      MediaQuery(
        data: const MediaQueryData(),
        child: DefaultTextStyle(
          style: TextStyle(
            decoration: TextDecoration.none,
            height: 1.2,
            fontFamily: fontFamily,
          ),
          child: Center(
            child: FittedBox(fit: BoxFit.scaleDown, child: child),
          ),
        ),
      );
}
