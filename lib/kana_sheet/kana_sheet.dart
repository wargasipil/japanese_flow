import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../strokes/kana_strokes.dart';
import '../strokes/stroke_playback.dart';
import 'stroke_player.dart';
import 'trace_controller.dart';
import 'trace_pad.dart';

const _ja = Locale('ja');

/// The two tabs of the kana sheet.
enum KanaSheetTab { write, trace }

/// Opens the sheet of one kana: how to write it, and a pad to try.
Future<void> showKanaSheet(
  BuildContext context, {
  required String kana,
  required String romaji,
  required bool katakana,
  KanaSheetTab tab = KanaSheetTab.write,
  StrokePlayback? playback,
  bool ticking = true,
  TraceController? trace,
  AnimationStyle? animation,
}) => showModalBottomSheet<void>(
  context: context,
  sheetAnimationStyle: animation,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (context) => KanaSheet(
    kana: kana,
    romaji: romaji,
    katakana: katakana,
    tab: tab,
    playback: playback,
    ticking: ticking,
    trace: trace,
  ),
);

class KanaSheet extends StatefulWidget {
  const KanaSheet({
    super.key,
    required this.kana,
    required this.romaji,
    required this.katakana,
    this.tab = KanaSheetTab.write,
    this.playback,
    this.ticking = true,
    this.trace,
  });

  final String kana;
  final String romaji;
  final bool katakana;
  final KanaSheetTab tab;

  /// Preview hooks: the animation's starting state, whether it moves, and
  /// strokes already on the pad.
  final StrokePlayback? playback;
  final bool ticking;
  final TraceController? trace;

  @override
  State<KanaSheet> createState() => _KanaSheetState();
}

class _KanaSheetState extends State<KanaSheet> {
  late KanaSheetTab _tab = widget.tab;
  late final Future<KanaStrokes> _strokes = KanaStrokes.load(
    DefaultAssetBundle.of(context),
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: FutureBuilder(
          future: _strokes,
          builder: (context, snapshot) {
            final drawing = snapshot.data?.drawing(widget.kana);
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  spacing: 12,
                  children: [
                    Text(
                      widget.kana,
                      locale: _ja,
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 34,
                        height: 1.1,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.romaji,
                            style: TextStyle(
                              color: colors.onSurface,
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (drawing != null)
                            Text(
                              l.kanaStrokeInfo(
                                widget.katakana ? l.navKatakana : l.navHiragana,
                                drawing.length,
                              ),
                              style: TextStyle(
                                color: colors.onSurfaceVariant,
                                fontSize: 13,
                              ),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      tooltip: l.closeTooltip,
                      icon: const Icon(LucideIcons.x, size: 20),
                      color: colors.onSurfaceVariant,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SegmentedButton<KanaSheetTab>(
                  expandedInsets: EdgeInsets.zero,
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: KanaSheetTab.write,
                      label: Text(l.kanaTabWrite),
                    ),
                    ButtonSegment(
                      value: KanaSheetTab.trace,
                      label: Text(l.kanaTabTrace),
                    ),
                  ],
                  selected: {_tab},
                  onSelectionChanged: (tabs) =>
                      setState(() => _tab = tabs.single),
                ),
                const SizedBox(height: 12),
                if (drawing == null)
                  const AspectRatio(
                    aspectRatio: 1,
                    child: Center(child: CircularProgressIndicator()),
                  )
                else
                  switch (_tab) {
                    KanaSheetTab.write => StrokePlayer(
                      drawing: drawing,
                      playback: widget.playback,
                      ticking: widget.ticking,
                    ),
                    KanaSheetTab.trace => TracePad(
                      drawing: drawing,
                      controller: widget.trace,
                    ),
                  },
              ],
            );
          },
        ),
      ),
    );
  }
}
