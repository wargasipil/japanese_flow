import 'dart:convert';

import 'package:flutter/services.dart';

import '../strokes/kana_strokes.dart';
import 'jlpt_level.dart';

/// The stroke data of every letter of the flashcard decks: the kana of
/// `assets/kana_strokes.json` plus each shipped level's
/// `assets/<level>/strokes.json` (KanjiVG, CC BY-SA 3.0: the deck's kanji
/// that no easier level has, and N5's small kana).
abstract final class CharStrokes {
  /// N5's file (418 kanji in 1.1, 611 since the JTC merge in 1.2).
  static const asset = 'assets/n5/strokes.json';

  static KanaStrokes? _loaded;

  /// Loads every file once and keeps the merged value.
  static Future<KanaStrokes> load([AssetBundle? bundle]) async {
    if (_loaded case final loaded?) return loaded;
    final b = bundle ?? rootBundle;
    return _loaded = mergeAll([
      await b.loadString(KanaStrokes.asset, cache: false),
      for (final level in JlptLevel.shipped)
        await b.loadString(level.strokesAsset, cache: false),
    ]);
  }

  /// One stroke table out of the kana file and the N5 file.
  static KanaStrokes merge(String kanaJson, String n5Json) =>
      mergeAll([kanaJson, n5Json]);

  /// One stroke table out of several files (later files add letters).
  static KanaStrokes mergeAll(List<String> jsons) => KanaStrokes({
    for (final json in jsons)
      for (final MapEntry(:key, :value)
          in (jsonDecode(json) as Map<String, dynamic>).entries)
        key: [for (final d in value as List) d as String],
  });
}
