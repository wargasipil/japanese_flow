import '../l10n/app_localizations.dart';

/// The looks of a lock-screen card (San picked these five from the mockups).
enum LockStyle {
  /// Big kana, romaji and script on brand indigo, with a small 火 mark.
  classic,

  /// The kana's strokes with numbered starts, on brand indigo.
  strokes,

  /// Hiragana | katakana of the same sound, on pure black.
  pair,

  /// A huge faint kana behind, plus one example word and its meaning.
  poster,

  /// One group of look-alike kana drawn like the Mirip tab (one card per
  /// group, not per kana), on brand indigo.
  mirip;

  String label(AppLocalizations l) => switch (this) {
    classic => l.lockStyleClassic,
    strokes => l.lockStyleStrokes,
    pair => l.lockStylePair,
    poster => l.lockStylePoster,
    mirip => l.lockStyleMirip,
  };
}
