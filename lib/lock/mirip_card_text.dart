import '../l10n/app_localizations.dart';
import '../mirip/mirip_groups.dart';
import '../strokes/kana_strokes.dart';

/// What a Mirip lock card shows, texts already in the app's language (the
/// card is drawn off screen, without [AppLocalizations]).
class MiripCardText {
  const MiripCardText({
    required this.group,
    required this.strokes,
    required this.kinds,
    required this.tips,
    required this.parts,
    required this.footer,
  });

  factory MiripCardText.of(
    MiripEntry entry,
    AppLocalizations l, {
    required KanaStrokes strokes,
  }) => MiripCardText(
    group: entry.group,
    strokes: strokes,
    kinds: entry.group.kinds.map(l.miripKind).join(' · '),
    tips: [for (final tip in entry.group.tips) tip(l)],
    parts: {for (final part in MiripPart.values) part: l.miripPart(part)},
    footer: l.lockMiripFooter(entry.katakana ? l.navKatakana : l.navHiragana),
  );

  final MiripGroup group;
  final KanaStrokes strokes;

  /// The label above the drawing ("Tambah goresan").
  final String kinds;
  final List<String> tips;
  final Map<MiripPart, String> parts;

  /// The small line at the bottom ("Huruf mirip · Hiragana").
  final String footer;
}
