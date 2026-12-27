import 'dart:convert';

import 'package:flutter/services.dart';

import 'n5_word.dart';

/// The N5 vocabulary deck, `assets/n5/deck.json` (built by
/// `tool/n5/build_n5.py`: Tanos' N5 list, JMdict readings and English, our
/// Indonesian).
class N5Deck {
  N5Deck(this.words);

  static const asset = 'assets/n5/deck.json';

  static N5Deck? _loaded;

  /// Loads the deck once and keeps it. (The value is kept, not the future: a
  /// future belongs to the zone that made it.)
  static Future<N5Deck> load([AssetBundle? bundle]) async =>
      _loaded ??= N5Deck.fromJson(
        await (bundle ?? rootBundle).loadString(asset, cache: false),
      );

  /// The deck if it is loaded already (no waiting in a build).
  static N5Deck? get loaded => _loaded;

  factory N5Deck.fromJson(String json) {
    final map = jsonDecode(json) as Map<String, dynamic>;
    return N5Deck([
      for (final w in map['words'] as List)
        N5Word.fromJson(w as Map<String, dynamic>),
    ]);
  }

  final List<N5Word> words;

  /// The words of [topic]; null is every word.
  List<N5Word> of(N5Topic? topic) => topic == null
      ? words
      : [
          for (final w in words)
            if (w.topic == topic) w,
        ];

  /// How many words each topic has.
  Map<N5Topic, int> get counts => {
    for (final t in N5Topic.values) t: words.where((w) => w.topic == t).length,
  };
}
