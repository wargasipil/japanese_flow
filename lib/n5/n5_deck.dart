import 'dart:convert';

import 'package:flutter/services.dart';

import 'jlpt_level.dart';
import 'n5_word.dart';

/// A level's vocabulary deck, `assets/<level>/deck.json` (built by
/// `tool/n5/build_n5.py deck`; N5 = Tanos' N5 list + the JTC N5 list,
/// JMdict readings and English, our and JTC's Indonesian).
class N5Deck {
  N5Deck(this.words, {List<N5Topic>? topics, this.level = JlptLevel.n5})
    : topics = topics ?? [for (final t in N5Topic.values) t];

  /// The N5 deck asset.
  static const asset = 'assets/n5/deck.json';

  static final _loaded = <JlptLevel, N5Deck>{};

  /// Loads a level's deck once and keeps it. (The value is kept, not the
  /// future: a future belongs to the zone that made it.)
  static Future<N5Deck> load([
    AssetBundle? bundle,
    JlptLevel level = JlptLevel.n5,
  ]) async => _loaded[level] ??= N5Deck.fromJson(
    await (bundle ?? rootBundle).loadString(level.deckAsset, cache: false),
    level: level,
  );

  /// The N5 deck if it is loaded already (no waiting in a build).
  static N5Deck? get loaded => _loaded[JlptLevel.n5];

  /// A level's deck if it is loaded already.
  static N5Deck? loadedOf(JlptLevel level) => _loaded[level];

  factory N5Deck.fromJson(String json, {JlptLevel level = JlptLevel.n5}) {
    final map = jsonDecode(json) as Map<String, dynamic>;
    return N5Deck(
      [
        for (final w in map['words'] as List)
          N5Word.fromJson(w as Map<String, dynamic>),
      ],
      topics: [
        for (final t in map['topics'] as List)
          N5Topic.values.byName(t as String),
      ],
      level: level,
    );
  }

  final JlptLevel level;
  final List<N5Word> words;

  /// This level's topics, in chip order.
  final List<N5Topic> topics;

  /// The words of [topic]; null is every word.
  List<N5Word> of(N5Topic? topic) => topic == null
      ? words
      : [
          for (final w in words)
            if (w.topic == topic) w,
        ];

  /// The words by [N5Word.key] (a saved session's cards).
  late final Map<String, N5Word> byKey = {for (final w in words) w.key: w};

  /// How many words each of this level's topics has, in chip order.
  Map<N5Topic, int> get counts => {
    for (final t in topics) t: words.where((w) => w.topic == t).length,
  };
}
