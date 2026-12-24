import 'dart:async';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../strokes/kana_strokes.dart';
import 'kana_words.dart';
import 'lock_card.dart';
import 'lock_cards_job.dart';
import 'lock_channel.dart';
import 'lock_groups_section.dart';
import 'lock_guide_sheet.dart';
import 'lock_settings.dart';
import 'lock_style_picker.dart';
import 'lock_style.dart';
import 'lock_target_section.dart';
import 'mirip_card_text.dart';

/// Pengaturan > Layar kunci (Android): on/off, which kana, which card
/// style. When on, every change redraws the cards to PNGs for the Kotlin
/// service, which shows a random one each time the screen turns off.
class LockScreenCard extends StatefulWidget {
  const LockScreenCard({super.key, required this.settings});

  final LockSettings settings;

  @override
  State<LockScreenCard> createState() => _LockScreenCardState();
}

class _LockScreenCardState extends State<LockScreenCard> {
  final _job = LockCardsJob();
  late final Future<(KanaStrokes, KanaWords)> _data = (
    KanaStrokes.load(DefaultAssetBundle.of(context)),
    KanaWords.load(DefaultAssetBundle.of(context)),
  ).wait;
  (KanaStrokes, KanaWords)? _loaded;
  Timer? _debounce;
  String? _locale;
  bool _failed = false;

  LockSettings get _settings => widget.settings;

  @override
  void initState() {
    super.initState();
    _settings.addListener(_settingsChanged);
    _job.addListener(_redraw);
    _data.then((data) {
      if (mounted) setState(() => _loaded = data);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = AppLocalizations.of(context).localeName;
    if (locale != _locale) {
      _locale = locale;
      // The cards carry texts (romaji labels, meanings): redraw on a new
      // language, and check the cards once at start.
      _later();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _settings.removeListener(_settingsChanged);
    _job
      ..cancel()
      ..removeListener(_redraw)
      ..dispose();
    super.dispose();
  }

  void _redraw() => setState(() {});

  void _settingsChanged() {
    setState(() {});
    _later();
  }

  void _later() {
    _debounce?.cancel();
    if (!_settings.enabled) return;
    _debounce = Timer(const Duration(milliseconds: 600), _sync);
  }

  /// Makes the cards on disk match the settings, then keeps the service on.
  Future<void> _sync() async {
    if (!mounted || !_settings.enabled) return;
    final l = AppLocalizations.of(context);
    final view = View.of(context);
    final (strokes, words) = await _data;
    final folder = await LockChannel.instance.cardsFolder();
    if (folder == null || !mounted || !_settings.enabled) return;
    final screen = view.physicalSize;
    final key =
        '${_settings.renderKey}|${l.localeName}|'
        '${screen.shortestSide.round()}x${screen.longestSide.round()}';
    try {
      if (key != _settings.renderedKey || !LockCardsJob.hasCards(folder)) {
        final done = await _job.run(
          folder: folder,
          cards: _settings.style == LockStyle.mirip
              ? [
                  for (final entry in _settings.miripPool)
                    (
                      'm_${entry.id}',
                      LockCardData.ofMirip(
                        MiripCardText.of(entry, l, strokes: strokes),
                        l,
                      ),
                    ),
                ]
              : [
                  for (final kana in _settings.pool)
                    (
                      kana.id,
                      LockCardData.of(kana, l, strokes: strokes, words: words),
                    ),
                ],
          style: _settings.style,
          view: view,
        );
        if (!done) return;
        _settings.renderedKey = key;
      }
      await LockChannel.instance.setTarget(_settings.target.name);
      if (!await LockChannel.instance.isRunning()) {
        await LockChannel.instance.start();
      }
      if (mounted && _failed) setState(() => _failed = false);
    } catch (e, stack) {
      FlutterError.reportError(FlutterErrorDetails(exception: e, stack: stack));
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _toggle(bool on) async {
    if (!on) {
      _job.cancel();
      _settings.enabled = false;
      await LockChannel.instance.stop();
      return;
    }
    if (!_settings.guideSeen) {
      await showLockGuideSheet(context);
      _settings.guideSeen = true;
    }
    // No notification permission on purpose: the service runs silently.
    _settings.enabled = true;
  }

  /// The sample of the style previews: か, or カ when only katakana is on;
  /// the Mirip preview shows ね れ わ (or the first katakana group).
  LockCardData? _sample(AppLocalizations l) {
    final loaded = _loaded;
    if (loaded == null) return null;
    final pool = _settings.pool;
    final kana = pool.firstWhere(
      (k) => k.romaji == 'ka',
      orElse: () => pool.first,
    );
    final groups = _settings.miripPool;
    final group = groups.firstWhere(
      (g) => g.id == 'h11',
      orElse: () => groups.first,
    );
    return LockCardData.of(
      kana,
      l,
      strokes: loaded.$1,
      words: loaded.$2,
    ).withMirip(MiripCardText.of(group, l, strokes: loaded.$1));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final s = _settings;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(
                        l.lockTitle,
                        style: TextStyle(
                          color: colors.onSurface,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        l.lockSubtitle,
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  key: const ValueKey('lock-switch'),
                  value: s.enabled,
                  onChanged: _toggle,
                ),
              ],
            ),
            LockGroupsSection(settings: s),
            const SizedBox(height: 16),
            LockTargetSection(
              target: s.target,
              onChanged: (target) => s.target = target,
            ),
            const SizedBox(height: 16),
            Text(
              l.lockStyleTitle,
              style: TextStyle(
                color: colors.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            LockStylePicker(
              sample: _sample(l),
              style: s.style,
              onChanged: (style) => s.style = style,
            ),
            if (_job.running) ...[
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: _job.total == 0 ? null : _job.done / _job.total,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 6),
              Text(
                l.lockPreparing(_job.done, _job.total),
                style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
              ),
            ],
            if (_failed) ...[
              const SizedBox(height: 12),
              Text(
                l.lockFailed,
                style: TextStyle(color: colors.error, fontSize: 13),
              ),
            ],
            const SizedBox(height: 4),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => showLockGuideSheet(context),
                icon: const Icon(LucideIcons.circleHelp, size: 18),
                label: Text(l.lockGuideOpen),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
