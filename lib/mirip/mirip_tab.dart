import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../section_heading.dart';
import '../strokes/kana_strokes.dart';
import 'mirip_card.dart';
import 'mirip_cross_card.dart';
import 'mirip_focus.dart';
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
    this.focus,
  });

  final bool katakana;

  /// The stroke data when already loaded (off-screen renders); null loads
  /// it from the assets.
  final KanaStrokes? strokes;

  /// Preview hook: every card held this far through its animation.
  final double? playAt;

  /// A group to scroll to and play (a home-screen widget was tapped).
  final MiripFocus? focus;

  @override
  State<MiripTab> createState() => _MiripTabState();
}

class _MiripTabState extends State<MiripTab> {
  late final Future<KanaStrokes>? _load = widget.strokes == null
      ? KanaStrokes.load(DefaultAssetBundle.of(context))
      : null;

  /// The cards by group id, to scroll to one.
  final _cards = <String, GlobalKey<MiripCardState>>{};
  MiripFocus? _shown;

  @override
  void initState() {
    super.initState();
    _showFocus(20);
  }

  @override
  void didUpdateWidget(MiripTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focus != oldWidget.focus) _showFocus(20);
  }

  /// Scrolls [MiripTab.focus]'s card into view and plays it, once its card
  /// is built (the strokes load first, so try for a while).
  void _showFocus(int tries) {
    final focus = widget.focus;
    if (focus == null || focus == _shown) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || widget.focus != focus) return;
      final card = _cards[focus.id];
      final context = card?.currentContext;
      if (context == null) {
        if (tries > 1) {
          await Future<void>.delayed(const Duration(milliseconds: 100));
          if (mounted) _showFocus(tries - 1);
        }
        return;
      }
      _shown = focus;
      await Scrollable.ensureVisible(
        context,
        alignment: 0.15,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut,
      );
      card?.currentState?.play();
    });
  }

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
    final ids = {
      for (final e in miripEntries(katakana: widget.katakana, marks: true))
        e.group: e.id,
    };
    Widget card(MiripGroup group, {double size = 46}) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: MiripCard(
        key: _cards.putIfAbsent(ids[group]!, GlobalKey<MiripCardState>.new),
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
