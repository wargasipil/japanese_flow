import 'dart:convert';

import 'package:flutter/services.dart';

import '../strokes/kana_strokes.dart';

/// The stroke data of every letter of the N5 deck: the kana of
/// `assets/kana_strokes.json` plus `assets/n5/strokes.json` (the deck's
/// kanji and the small kana, from KanjiVG, CC BY-SA 3.0).
abstract final class CharStrokes {
  static const asset = 'assets/n5/strokes.json';

  static KanaStrokes? _loaded;

  /// Loads both files once and keeps the merged value.
  static Future<KanaStrokes> load([AssetBundle? bundle]) async {
    if (_loaded case final loaded?) return loaded;
    final b = bundle ?? rootBundle;
    return _loaded = merge(
      await b.loadString(KanaStrokes.asset, cache: false),
      await b.loadString(asset, cache: false),
    );
  }

  /// One stroke table out of the kana file and the N5 file.
  static KanaStrokes merge(String kanaJson, String n5Json) => KanaStrokes({
    for (final json in [kanaJson, n5Json])
      for (final MapEntry(:key, :value)
          in (jsonDecode(json) as Map<String, dynamic>).entries)
        key: [for (final d in value as List) d as String],
  });
}
