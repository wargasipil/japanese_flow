import 'package:flutter/scheduler.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../kana.dart';
import '../kana_sheet/kana_sheet.dart';
import '../l10n/app_localizations.dart';
import '../strokes/kana_strokes.dart';
import '../strokes/stroke_playback.dart';
import 'mirip_groups.dart';
import 'mirip_kana_view.dart';
import 'mirip_link_view.dart';
import 'mirip_timeline.dart';
import 'mirip_tip.dart';

/// One card of the Mirip tab: the group's label, its kana drawn to show how
/// they look alike (accent = the added or different part), and its tips.
/// Tapping the card plays it with the stroke animator ([StrokePlayback]):
/// the bodies first, then the accent parts and turns ([MiripTimeline]).
/// Tapping one kana opens its sheet (how to write it).
class MiripCard extends StatefulWidget {
  const MiripCard({
    super.key,
    required this.group,
    required this.strokes,
    required this.katakana,
    this.size = 46,
    this.playAt,
    this.ticking = true,
    this.label,
    this.current,
    this.caption,
    this.onKana,
  });

  final MiripGroup group;
  final KanaStrokes strokes;

  /// Whose sheet a kana opens.
  final bool katakana;

  /// The side of each drawing, in logical pixels.
  final double size;

  /// Preview hooks: start the animation this far through (0 to 1), and
  /// whether it moves.
  final double? playAt;
  final bool ticking;

  /// The card's label instead of its kinds ("Dakuten dan handakuten").
  final String? label;

  /// The letter the writing sheet is about: marked "ini" on the card.
  final String? current;

  /// The line under each letter instead of its romaji (kanji meanings).
  final String Function(String kana)? caption;

  /// What a tap on another letter does; null opens its kana sheet. A tap
  /// on [current] plays the card.
  final ValueChanged<String>? onKana;

  @override
  State<MiripCard> createState() => MiripCardState();
}

class MiripCardState extends State<MiripCard>
    with SingleTickerProviderStateMixin {
  late MiripTimeline _timeline = MiripTimeline(widget.group, widget.strokes);
  // Made on the first play: most cards never play.
  Ticker? _ticker;
  StrokePlayback? _playback;
  Duration _last = Duration.zero;

  /// Whether the animation is running.
  bool get playing => _playback?.playing ?? false;

  @override
  void initState() {
    super.initState();
    if (widget.playAt case final at?) {
      final steps = at * _timeline.length;
      final index = steps.floor().clamp(0, _timeline.length - 1);
      _start(index: index, progress: (steps - index).clamp(0.0, 1.0));
    }
  }

  @override
  void didUpdateWidget(MiripCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.group != widget.group ||
        oldWidget.strokes != widget.strokes) {
      _timeline = MiripTimeline(widget.group, widget.strokes);
      _stop();
    }
  }

  /// Plays the card from the start.
  void play() => setState(() => _start());

  void _start({int index = 0, double progress = 0}) {
    _stop();
    if (_timeline.length == 0) return;
    _playback = StrokePlayback(
      strokeCount: _timeline.length,
      index: index,
      progress: progress,
    )..addListener(_changed);
    _syncTicker();
  }

  void _stop() {
    _playback
      ?..removeListener(_changed)
      ..dispose();
    _playback = null;
    _ticker?.stop();
  }

  void _tick(Duration elapsed) {
    _playback?.advance(elapsed - _last);
    _last = elapsed;
  }

  void _changed() {
    _syncTicker();
    setState(() {});
  }

  void _syncTicker() {
    final run = playing && widget.ticking;
    final ticker = _ticker;
    if (run && !(ticker?.isActive ?? false)) {
      _last = Duration.zero;
      (_ticker ??= createTicker(_tick)).start();
    } else if (!run && (ticker?.isActive ?? false)) {
      ticker!.stop();
    }
  }

  @override
  void dispose() {
    _stop();
    _ticker?.dispose();
    super.dispose();
  }

  MiripFrame _frame(int cell) => switch (_playback) {
    final p? => _timeline.frame(cell, p.index, p.progress),
    null => _timeline.done(cell),
  };

  void _openSheet(String kana) => switch (widget.onKana) {
    // The sheet's own letter: play the card instead.
    _ when kana == widget.current => play(),
    final onKana? => onKana(kana),
    null => showKanaSheet(
      context,
      kana: kana,
      romaji: romajiOf(kana) ?? '',
      katakana: widget.katakana,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final kinds =
        widget.label ?? widget.group.kinds.map(l.miripKind).join(' · ');
    var cell = 0;
    final cells = widget.group.kana.toList();
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        hint: l.miripPlayHint,
        child: InkWell(
          onTap: play,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        kinds.toUpperCase(),
                        semanticsLabel: kinds,
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    Icon(
                      LucideIcons.play,
                      size: 14,
                      color: playing ? colors.primary : colors.onSurfaceVariant,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                for (final row in widget.group.rows)
                  Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final item in row)
                            switch (item) {
                              MiripLink() => MiripLinkView(
                                link: item,
                                height: widget.size + 4,
                              ),
                              MiripKana() => _kana(item, cell++, cells),
                            },
                        ],
                      ),
                    ),
                  ),
                Divider(height: 17, color: colors.outlineVariant),
                for (final (i, tip) in widget.group.tips.indexed)
                  Padding(
                    padding: EdgeInsets.only(top: i == 0 ? 0 : 4),
                    child: MiripTip(tip(l), first: i == 0),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _kana(MiripKana kana, int cell, List<MiripKana> cells) {
    final turn = _timeline.turnOf(cell);
    return MiripKanaView(
      key: ValueKey('mirip-${kana.kana}'),
      kana: kana,
      drawing: widget.strokes.drawing(kana.kana),
      frame: _frame(cell),
      size: widget.size,
      turnFrom: turn == null
          ? null
          : widget.strokes.drawing(cells[turn.$1].kana),
      link: turn?.$2,
      onTap: () => _openSheet(kana.kana),
      caption: widget.caption?.call(kana.kana),
      current: kana.kana == widget.current
          ? AppLocalizations.of(context).miripThis
          : null,
    );
  }
}
