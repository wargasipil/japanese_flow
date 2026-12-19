import 'dart:convert';

import 'package:flutter/services.dart';

/// An example word for a kana, from `assets/kana_words.json`.
class KanaWord {
  const KanaWord({
    required this.word,
    required this.reading,
    required this.meaningId,
    required this.meaningEn,
    this.noteId,
    this.noteEn,
  });

  factory KanaWord.fromJson(Map<String, dynamic> json) => KanaWord(
    word: json['w'] as String,
    reading: json['r'] as String,
    meaningId: json['id'] as String,
    meaningEn: json['en'] as String,
    noteId: json['note_id'] as String?,
    noteEn: json['note_en'] as String?,
  );

  final String word;

  /// Hepburn romaji, long vowels with a macron (gakkō).
  final String reading;
  final String meaningId;
  final String meaningEn;
  final String? noteId;
  final String? noteEn;

  /// The meaning in the app's language: Indonesian unless it is English.
  String meaning(String languageCode) =>
      languageCode == 'en' ? meaningEn : meaningId;

  String? note(String languageCode) => languageCode == 'en' ? noteEn : noteId;
}

/// One simple word per kana (all 148 characters with strokes, plus every
/// combined kana of the tables), for the Poster + kata lock card.
class KanaWords {
  KanaWords(this.words);

  static const asset = 'assets/kana_words.json';

  static KanaWords? _loaded;

  /// Loads the list once and keeps it (the value, not the future).
  static Future<KanaWords> load([AssetBundle? bundle]) async =>
      _loaded ??= KanaWords.fromJson(
        await (bundle ?? rootBundle).loadString(asset, cache: false),
      );

  factory KanaWords.fromJson(String json) {
    final map = jsonDecode(json) as Map<String, dynamic>;
    return KanaWords({
      for (final MapEntry(:key, :value) in map.entries)
        key: KanaWord.fromJson(value as Map<String, dynamic>),
    });
  }

  final Map<String, KanaWord> words;

  KanaWord? operator [](String kana) => words[kana];
}
