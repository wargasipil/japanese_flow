import 'package:flutter/scheduler.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../strokes/kana_strokes.dart';
import '../strokes/stroke_painter.dart';
import '../strokes/stroke_playback.dart';
import '../theme.dart';
import 'kana_pad.dart';

/// "Cara menulis": the kana's strokes drawn one by one in writing order,
/// with numbers, step buttons, play/pause and a speed chip. Plays on open.
class StrokePlayer extends StatefulWidget {
  const StrokePlayer({
    super.key,
    required this.drawing,
    this.playback,
    this.ticking = true,
  });

  final KanaDrawing drawing;

  /// Starts from this state instead of the first stroke, playing.
  final StrokePlayback? playback;

  /// False holds the animation still (previews of a frame mid-stroke).
  final bool ticking;

  @override
  State<StrokePlayer> createState() => _StrokePlayerState();
}

class _StrokePlayerState extends State<StrokePlayer>
    with SingleTickerProviderStateMixin {
  late final StrokePlayback _playback =
      widget.playback ?? StrokePlayback(strokeCount: widget.drawing.length);
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;

  @override
  void initState() {
    super.initState();
    _playback.addListener(_changed);
    _syncTicker();
  }

  void _tick(Duration elapsed) {
    _playback.advance(elapsed - _last);
    _last = elapsed;
  }

  void _changed() {
    _syncTicker();
    setState(() {});
  }

  void _syncTicker() {
    final run = _playback.playing && widget.ticking;
    if (run && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    } else if (!run && _ticker.isActive) {
      _ticker.stop();
    }
  }

  @override
  void dispose() {
    _playback.removeListener(_changed);
    _ticker.dispose();
    if (widget.playback == null) _playback.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final p = _playback;
    final speed = p.speed == p.speed.roundToDouble()
        ? '${p.speed.round()}x'
        : '${p.speed}x';
    final square = OutlinedButton.styleFrom(
      fixedSize: const Size.square(44),
      minimumSize: const Size.square(44),
      padding: EdgeInsets.zero,
      foregroundColor: colors.onSurface,
      side: BorderSide(color: colors.outlineVariant),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KanaPad(
          child: CustomPaint(
            painter: StrokePainter(
              drawing: widget.drawing,
              current: p.index,
              progress: p.progress,
              doneColor: colors.onSurface,
              currentColor: colors.primary,
              pendingColor: colors.outlineVariant,
              strokeWidth: 6,
              numbers: StrokeNumbers.drawn,
              numberColor: colors.onSurfaceVariant,
              padding: 10,
              // The page's font (an off-screen render has no default one).
              fontFamily: DefaultTextStyle.of(context).style.fontFamily,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          l.strokeProgress(p.index + 1, widget.drawing.length),
          textAlign: TextAlign.center,
          style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
        ),
        const SizedBox(height: 12),
        Row(
          spacing: 8,
          children: [
            OutlinedButton(
              onPressed: p.previous,
              style: square,
              child: Tooltip(
                message: l.playerPrevious,
                child: const Icon(LucideIcons.skipBack, size: 20),
              ),
            ),
            Expanded(
              child: FilledButton.icon(
                onPressed: p.toggle,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(44),
                  backgroundColor: colors.brandSolid,
                  foregroundColor: colors.onBrandSolid,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                icon: Icon(
                  p.playing ? LucideIcons.pause : LucideIcons.play,
                  size: 18,
                ),
                label: Text(
                  p.playing ? l.playerPause : l.playerPlay,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
            OutlinedButton(
              onPressed: p.next,
              style: square,
              child: Tooltip(
                message: l.playerNext,
                child: const Icon(LucideIcons.skipForward, size: 20),
              ),
            ),
            Tooltip(
              message: l.playerSpeed,
              child: ActionChip(
                key: const ValueKey('speed'),
                label: Text(speed),
                onPressed: p.cycleSpeed,
                shape: const StadiumBorder(),
                side: BorderSide(color: colors.outlineVariant),
                labelStyle: TextStyle(
                  color: colors.onSurface,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
