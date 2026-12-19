import 'dart:convert';

import 'package:flutter/services.dart';

import 'svg_path.dart';

/// KanjiVG draws every character in a 109 x 109 box.
const kanjiVgBox = 109.0;

/// How far the next character of a combined kana (きゃ) starts, in KanjiVG
/// units. A bit less than a box, so the pair reads as one sound.
const _advance = 100.0;

/// The strokes of one kana, in writing order, in KanjiVG units.
class KanaDrawing {
  const KanaDrawing(this.strokes, this.size);

  final List<SvgStroke> strokes;

  /// The drawing's box: one KanjiVG box, wider for combined kana.
  final Size size;

  int get length => strokes.length;
}

/// The stroke-order data of every kana (KanjiVG, CC BY-SA 3.0), from
/// `assets/kana_strokes.json`: `{kana: [svg path data, ...]}`.
class KanaStrokes {
  KanaStrokes(Map<String, List<String>> data) : _data = data, _cache = {};

  static const asset = 'assets/kana_strokes.json';

  static KanaStrokes? _loaded;

  /// Loads the data once and keeps it. (The value is kept, not the future:
  /// a future belongs to the zone that made it.)
  static Future<KanaStrokes> load([AssetBundle? bundle]) async =>
      _loaded ??= KanaStrokes.fromJson(
        await (bundle ?? rootBundle).loadString(asset, cache: false),
      );

  factory KanaStrokes.fromJson(String json) {
    final map = jsonDecode(json) as Map<String, dynamic>;
    return KanaStrokes({
      for (final MapEntry(:key, :value) in map.entries)
        key: [for (final d in value as List) d as String],
    });
  }

  final Map<String, List<String>> _data;
  final Map<String, KanaDrawing> _cache;

  /// Whether every character of [kana] has strokes.
  bool has(String kana) => kana.characters.every(_data.containsKey);

  /// The strokes of [kana]. A combined kana (きゃ) is its characters drawn one
  /// after the other, side by side.
  KanaDrawing drawing(String kana) => _cache[kana] ??= () {
    final strokes = <SvgStroke>[];
    final chars = kana.characters.toList();
    for (final (i, char) in chars.indexed) {
      final shift = Offset(i * _advance, 0);
      for (final d in _data[char] ?? const <String>[]) {
        final stroke = parseSvgStroke(d);
        strokes.add(
          i == 0
              ? stroke
              : SvgStroke(stroke.path.shift(shift), stroke.start + shift),
        );
      }
    }
    final width = kanjiVgBox + (chars.length - 1) * _advance;
    return KanaDrawing(strokes, Size(width, kanjiVgBox));
  }();
}

extension on String {
  // Kana are all in the Basic Multilingual Plane, so code units are
  // characters.
  Iterable<String> get characters => codeUnits.map(String.fromCharCode);
}
