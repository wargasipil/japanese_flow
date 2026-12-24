import '../l10n/app_localizations.dart';
import 'mirip_group.dart';
import 'mirip_hiragana.dart';
import 'mirip_katakana.dart';

export 'mirip_group.dart';
export 'mirip_hiragana.dart';
export 'mirip_katakana.dart';

// The look-alike kana of the Mirip tab (San's list). Stroke indices count
// from 0 in KanjiVG writing order (assets/kana_strokes.json); a test checks
// that every one exists and that each script's groups + standalone kana are
// its 46 basic kana exactly once.

/// The Mirip data of one script.
MiripScript miripOf({required bool katakana}) =>
    katakana ? miripKatakana : miripHiragana;

/// Hiragana that look like their katakana (the "Mirip katakana" section).
const miripCross = ['か', 'き', 'へ', 'も', 'や', 'り', 'せ', 'こ', 'に', 'う'];

/// The texts of [MiripKind] and [MiripPart].
extension MiripTexts on AppLocalizations {
  String miripKind(MiripKind kind) => switch (kind) {
    MiripKind.added => miripKindAdded,
    MiripKind.sameBody => miripKindSameBody,
    MiripKind.turned => miripKindTurned,
    MiripKind.direction => miripKindDirection,
  };

  String miripPart(MiripPart part) => switch (part) {
    MiripPart.stroke => miripPartStroke,
    MiripPart.loop => miripPartLoop,
    MiripPart.line => miripPartLine,
    MiripPart.post => miripPartPost,
    MiripPart.dot => miripPartDot,
    MiripPart.top => miripPartTop,
    MiripPart.middle => miripPartMiddle,
    MiripPart.flat => miripPartFlat,
    MiripPart.mirror => miripPartMirror,
    MiripPart.turn => miripPartTurn,
  };
}
