import '../app_shell.dart';

/// How the kana of a group look alike: the label on its card.
enum MiripKind {
  /// One kana is another plus a stroke ("Tambah goresan"), drawn as a chain.
  added,

  /// The same body, a different part ("Badan sama, beda di sini").
  sameBody,

  /// One kana turned or mirrored is the other ("Diputar / dicermin").
  turned,

  /// Only the long stroke's direction differs ("Arah goresan").
  direction,
}

/// A part of one stroke drawn in the accent color: stroke [stroke] (from 0,
/// in KanjiVG writing order) from [from] (a fraction of its length; 0 = the
/// whole stroke) to its end. [arrow] puts an arrow head at the end.
class MiripMark {
  const MiripMark(this.stroke, {this.from = 0, this.arrow = false});

  final int stroke;
  final double from;
  final bool arrow;
}

/// An item in a row of a card: a kana or the link between two kana.
sealed class MiripItem {
  const MiripItem();
}

/// One kana of a card, with its accent parts.
class MiripKana extends MiripItem {
  const MiripKana(this.kana, [this.marks = const []]);

  final String kana;
  final List<MiripMark> marks;
}

/// The word under a link.
enum MiripPart {
  stroke,
  loop,
  line,
  post,
  dot,
  top,
  middle,
  flat,
  mirror,
  turn,

  /// A whole part (a radical) is added: kanji cards.
  part,
}

/// The arrow between two kana. An added part points from the base to the
/// kana that has it ([left]: the base is on the right). A turn ([angle]
/// degrees clockwise, then [flip] left-right) always goes from the kana on
/// the left to the one on the right.
class MiripLink extends MiripItem {
  const MiripLink(
    this.part, {
    this.left = false,
    this.angle = 0,
    this.flip = false,
  });

  final MiripPart part;
  final bool left;
  final double angle;
  final bool flip;

  /// Whether the right kana is the left one turned or mirrored.
  bool get turns => angle != 0 || flip;
}

/// One card of the Mirip tab: kana that look alike, drawn to show how.
class MiripGroup {
  const MiripGroup({
    required this.kinds,
    required this.rows,
    required this.tips,
  });

  final List<MiripKind> kinds;

  /// The card's lines of kana and links, top to bottom.
  final List<List<MiripItem>> rows;

  /// The lines under the drawing (a light bulb before the first).
  final List<AppText> tips;

  /// Every kana of the card, in reading order.
  Iterable<MiripKana> get kana =>
      rows.expand((row) => row).whereType<MiripKana>();
}

/// Everything the Mirip tab shows for one script.
class MiripScript {
  const MiripScript({
    required this.katakana,
    required this.groups,
    required this.standalone,
    required this.marks,
    required this.small,
    required this.smallExample,
    required this.cross,
  });

  final bool katakana;
  final List<MiripGroup> groups;

  /// The kana without a look-alike.
  final List<String> standalone;

  /// Dakuten vs handakuten (ば / ぱ), drawn like a "same body" group.
  final MiripGroup marks;

  /// Big and small kana: (big, small).
  final List<(String, String)> small;

  /// The small-kana tip's examples: a combined kana and a word with a small
  /// tsu and its romaji, letters joined by U+2060 WORD JOINER.
  final ({String pair, String word, String romaji}) smallExample;

  /// Kana of this script and the look-alike of the other: (this, other).
  final List<(String, String)> cross;
}
