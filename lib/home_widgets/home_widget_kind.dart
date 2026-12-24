import '../app_shell.dart';
import '../kana.dart';
import '../lock/kana_pool.dart';

/// The Android home-screen widgets. The names match the Kotlin side
/// (`KanaWidgets.KANA` ...) and the `kind` in each widget's pool file.
enum HomeWidgetKind {
  /// A: one kana, romaji hidden until tapped (2x2).
  kana,

  /// B: a kana with an example word (4x2).
  word,

  /// C: which romaji is this kana? (4x2).
  quiz,

  /// D: hiragana + katakana + romaji of one sound (4x1 or 2x2).
  pair,

  /// E Huruf mirip: one look-alike group drawn with its difference (4x2).
  mirip,

  /// F Bedakan: which of the look-alikes is this romaji? (4x2).
  tellApart;

  static HomeWidgetKind? byName(String? name) => values.asNameMap()[name];

  /// Pasangan shows both scripts, so it picks tables only.
  bool get pairs => this == pair;

  /// The look-alike widgets pick scripts only (Hiragana / Katakana / both):
  /// their cards are the Mirip groups. The Dasar group stands for a script.
  bool get scripts => this == mirip || this == tellApart;

  AppText get title => switch (this) {
    kana => (l) => l.widgetKanaName,
    word => (l) => l.widgetWordName,
    quiz => (l) => l.widgetQuizName,
    pair => (l) => l.widgetPairName,
    mirip => (l) => l.widgetMiripName,
    tellApart => (l) => l.widgetTellApartName,
  };

  AppText get description => switch (this) {
    kana => (l) => l.widgetKanaDesc,
    word => (l) => l.widgetWordDesc,
    quiz => (l) => l.widgetQuizDesc,
    pair => (l) => l.widgetPairDesc,
    mirip => (l) => l.widgetMiripDesc,
    tellApart => (l) => l.widgetTellApartDesc,
  };

  AppText get size => switch (this) {
    kana => (l) => l.widgetSizeSmall,
    word || quiz || mirip || tellApart => (l) => l.widgetSizeWide,
    pair => (l) => l.widgetSizePair,
  };

  /// A sample for the widget row (Japanese only).
  String get sample => switch (this) {
    kana => 'か',
    word => 'かさ',
    quiz => 'ね',
    pair => 'さサ',
    mirip => 'のめ',
    tellApart => 'ねれ',
  };

  /// The groups this kind can tick: for [pair] the hiragana groups stand for
  /// the tables, for [scripts] the Dasar groups for the scripts.
  List<KanaGroup> get groupChoices => [
    for (final g in allKanaGroups)
      if (pairs
          ? g.script == KanaScript.hiragana
          : !scripts || g.table == KanaTable.basic)
        g,
  ];

  /// [groups] made valid for this kind: a katakana group of Pasangan becomes
  /// its table's hiragana group, any group of a look-alike widget its
  /// script's Dasar group; none left gives the default, Hiragana Dasar.
  Set<KanaGroup> fitGroups(Iterable<KanaGroup> groups) {
    final fitted = {
      for (final g in groups)
        if (pairs)
          (script: KanaScript.hiragana, table: g.table)
        else if (scripts)
          (script: g.script, table: KanaTable.basic)
        else
          g,
    };
    return fitted.isEmpty ? {defaultWidgetGroup} : fitted;
  }
}

/// A new widget shows Hiragana Dasar until its groups are picked.
const KanaGroup defaultWidgetGroup = (
  script: KanaScript.hiragana,
  table: KanaTable.basic,
);
