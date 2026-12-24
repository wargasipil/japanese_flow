import '../app_shell.dart';
import '../kana.dart';
import '../lock/kana_pool.dart';

/// The four Android home-screen widgets. The names match the Kotlin side
/// (`KanaWidgets.KANA` ...) and the `kind` in each widget's pool file.
enum HomeWidgetKind {
  /// A: one kana, romaji hidden until tapped (2x2).
  kana,

  /// B: a kana with an example word (4x2).
  word,

  /// C: which romaji is this kana? (4x2).
  quiz,

  /// D: hiragana + katakana + romaji of one sound (4x1 or 2x2).
  pair;

  static HomeWidgetKind? byName(String? name) => values.asNameMap()[name];

  /// Pasangan shows both scripts, so it picks tables only.
  bool get pairs => this == pair;

  AppText get title => switch (this) {
    kana => (l) => l.widgetKanaName,
    word => (l) => l.widgetWordName,
    quiz => (l) => l.widgetQuizName,
    pair => (l) => l.widgetPairName,
  };

  AppText get description => switch (this) {
    kana => (l) => l.widgetKanaDesc,
    word => (l) => l.widgetWordDesc,
    quiz => (l) => l.widgetQuizDesc,
    pair => (l) => l.widgetPairDesc,
  };

  AppText get size => switch (this) {
    kana => (l) => l.widgetSizeSmall,
    word || quiz => (l) => l.widgetSizeWide,
    pair => (l) => l.widgetSizePair,
  };

  /// A sample for the widget row (Japanese only).
  String get sample => switch (this) {
    kana => 'か',
    word => 'かさ',
    quiz => 'ね',
    pair => 'さサ',
  };

  /// The groups this kind can tick: for [pair] the hiragana groups stand for
  /// the tables.
  List<KanaGroup> get groupChoices => pairs
      ? [
          for (final g in allKanaGroups)
            if (g.script == KanaScript.hiragana) g,
        ]
      : allKanaGroups;

  /// [groups] made valid for this kind: a katakana group of Pasangan becomes
  /// its table's hiragana group; none left gives the default, Hiragana Dasar.
  Set<KanaGroup> fitGroups(Iterable<KanaGroup> groups) {
    final fitted = {
      for (final g in groups)
        pairs ? (script: KanaScript.hiragana, table: g.table) : g,
    };
    return fitted.isEmpty ? {defaultWidgetGroup} : fitted;
  }
}

/// A new widget shows Hiragana Dasar until its groups are picked.
const KanaGroup defaultWidgetGroup = (
  script: KanaScript.hiragana,
  table: KanaTable.basic,
);
