import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../section_heading.dart';
import '../strokes/kana_strokes.dart';
import 'mirip_card.dart';
import 'mirip_cross_card.dart';
import 'mirip_groups.dart';
import 'mirip_small_card.dart';
import 'mirip_standalone_grid.dart';

/// The Mirip tab of a kana page (San's pick B): a hint, one card per group
/// of look-alike kana (tap = play), then the kana without a look-alike,
/// dakuten vs handakuten, big vs small kana, and the look-alikes in the
/// other script. Data: `mirip_groups.dart`.
class MiripTab extends StatefulWidget {
  const MiripTab({
    super.key,
    required this.katakana,
    this.strokes,
    this.playAt,
  });

  final bool katakana;

  /// The stroke data when already loaded (off-screen renders); null loads
  /// it from the assets.
  final KanaStrokes? strokes;

  /// Preview hook: every card held this far through its animation.
  final double? playAt;

  @override
  State<MiripTab> createState() => _MiripTabState();
}

class _MiripTabState extends State<MiripTab> {
  late final Future<KanaStrokes>? _load = widget.strokes == null
      ? KanaStrokes.load(DefaultAssetBundle.of(context))
      : null;

  @override
  Widget build(BuildContext context) {
    if (widget.strokes case final strokes?) return _content(context, strokes);
    return FutureBuilder(
      future: _load,
      builder: (context, snapshot) => switch (snapshot.data) {
        final strokes? => _content(context, strokes),
        null => const Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: CircularProgressIndicator()),
        ),
      },
    );
  }

  Widget _content(BuildContext context, KanaStrokes strokes) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final script = miripOf(katakana: widget.katakana);
    const heading = EdgeInsets.fromLTRB(2, 16, 2, 6);
    Widget card(MiripGroup group, {double size = 46}) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: MiripCard(
        group: group,
        strokes: strokes,
        katakana: widget.katakana,
        size: size,
        playAt: widget.playAt,
        ticking: widget.playAt == null,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(2, 2, 2, 10),
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '${l.miripHintIntro} '),
                TextSpan(
                  text: l.miripHintBlue,
                  style: TextStyle(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextSpan(text: ' ${l.miripHintRest}'),
              ],
            ),
            style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
          ),
        ),
        for (final group in script.groups) card(group),
        SectionHeading(
          l.miripStandalone(script.standalone.length),
          padding: heading,
        ),
        MiripStandaloneGrid(kana: script.standalone, katakana: widget.katakana),
        SectionHeading(l.miripMarks, padding: heading),
        card(script.marks, size: 40),
        SectionHeading(l.miripSize, padding: heading),
        MiripSmallCard(script: script),
        SectionHeading(
          widget.katakana ? l.miripLikeHiragana : l.miripLikeKatakana,
          padding: heading,
        ),
        MiripCrossCard(script: script),
      ],
    );
  }
}
