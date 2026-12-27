import '../l10n/app_localizations.dart';

/// A JLPT level with a flashcard deck (Menu > Kosakata). One page widget
/// serves every level (`N5Page`, page id = [name]); the `N5*` classes in
/// `lib/n5/` are the flashcard module of all levels, N5 was only the first.
enum JlptLevel {
  n5,
  n4,
  n3;

  /// The levels in the menu, easiest first: their decks are built into
  /// `assets/<name>/` (`tool/n5/build_n5.py deck --level <name>`).
  static const shipped = [n5, n4, n3];

  /// The deck: `{level, topics, words}`.
  String get deckAsset => 'assets/$name/deck.json';

  /// The KanjiVG strokes of the letters no easier level has.
  String get strokesAsset => 'assets/$name/strokes.json';

  /// The saved progress (N5 keeps its 1.1 name, `n5_progress.json`).
  String get progressFile => '${name}_progress.json';

  /// The menu label: "N5 Flashcard".
  String label(AppLocalizations l) => switch (this) {
    n5 => l.navN5,
    n4 => l.navN4,
    n3 => l.navN3,
  };
}
