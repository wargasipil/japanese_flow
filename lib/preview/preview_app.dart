import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../kana_sheet/kana_sheet.dart';
import '../kana_sheet/trace_controller.dart';
import '../home_widgets/home_widget_channel.dart';
import '../home_widgets/home_widget_kind.dart';
import '../home_widgets/widget_config_screen.dart';
import '../home_widgets/widgets_card.dart';
import '../l10n/app_localizations.dart';
import '../lock/kana_pool.dart';
import '../lock/kana_words.dart';
import '../lock/lock_card.dart';
import '../lock/lock_channel.dart';
import '../lock/lock_style.dart';
import '../lock/mirip_card_text.dart';
import '../mirip/mirip_groups.dart';
import '../main.dart';
import '../settings.dart';
import '../strokes/kana_strokes.dart';
import '../strokes/stroke_playback.dart';
import '../theme.dart';
import 'mirip_preview.dart';

/// The preview build's app: the screen comes from the URL, for headless
/// screenshots. `?shot=write|trace|akun|menu|settings|widgets|widget-config`,
/// `settings-TOPIC` (TOPIC: lock, widgets, theme, language, about),
/// `lock-STYLE` (`&group=h11` for lock-mirip), `mirip|mirip-end|mirip-play`
/// (see [miripPreview]);
/// `&theme=light|dark` (`&lang=id|en`; without it the language follows the
/// browser; `&kind=kana|word|quiz|pair|mirip|tellApart` for
/// widget-config; `&page=home|
/// hiragana|katakana` for the app without a shot, default hiragana).
Widget previewApp(AppSettings settings) {
  final query = Uri.base.queryParameters;
  final shot = query['shot'] ?? '';
  settings.themeMode =
      ThemeMode.values.asNameMap()[query['theme']] ?? ThemeMode.light;
  settings.language =
      AppLanguage.values.asNameMap()[query['lang']] ?? AppLanguage.system;
  LockChannel.instance = const _PreviewLockChannel();
  HomeWidgetChannel.instance = _PreviewWidgetChannel();

  if (shot == 'widgets' || shot == 'widget-config') {
    final kind = HomeWidgetKind.byName(query['kind']) ?? HomeWidgetKind.kana;
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => MaterialApp(
        theme: lightTheme,
        darkTheme: darkTheme,
        themeMode: settings.themeMode,
        locale: settings.locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        localeListResolutionCallback: (preferred, _) =>
            resolveLocale(preferred),
        home: shot == 'widgets'
            ? Scaffold(
                body: ListView(
                  padding: const EdgeInsets.all(16),
                  children: const [WidgetsCard()],
                ),
              )
            : WidgetConfigScreen(kind: kind, onSave: (_) {}, onClose: () {}),
      ),
    );
  }

  if (shot.startsWith('lock-')) {
    final style =
        LockStyle.values.asNameMap()[shot.substring(5)] ?? LockStyle.classic;
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => MaterialApp(
        theme: lightTheme,
        locale: settings.locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        localeListResolutionCallback: (preferred, _) =>
            resolveLocale(preferred),
        home: _LockPreview(
          style: style,
          kana: query['kana'] ?? 'ka',
          group: query['group'] ?? 'h11',
        ),
      ),
    );
  }

  if (shot == 'akun') {
    settings.lock.enabled = true;
    return MainApp(settings: settings, startOnAccount: true);
  }

  // Pengaturan: the list (`settings`), a topic page (`settings-lock|widgets|
  // theme|language|about`), or the menu open on it (`menu`).
  if (shot == 'settings' || shot == 'menu' || shot.startsWith('settings-')) {
    settings.lock.enabled = true;
    return MainApp(
      settings: settings,
      startPage: 'settings',
      startSub: shot.startsWith('settings-') ? shot.substring(9) : null,
      startMenu: shot == 'menu',
    );
  }

  if (miripPreview(shot, query, settings) case final app?) return app;

  final navigator = GlobalKey<NavigatorState>();
  if (shot == 'write' || shot == 'trace') {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final strokes = await KanaStrokes.load();
      final context = navigator.currentContext;
      if (context == null || !context.mounted) return;
      showKanaSheet(
        context,
        kana: 'か',
        romaji: 'ka',
        katakana: false,
        tab: shot == 'write' ? KanaSheetTab.write : KanaSheetTab.trace,
        // Stroke 3 of か half drawn, still playing.
        playback: StrokePlayback(strokeCount: 3, index: 2, progress: 0.55),
        ticking: false,
        trace: TraceController(strokes: _fingerStrokes(strokes, 'か', 2)),
        animation: AnimationStyle.noAnimation,
      );
    });
  }
  return MainApp(
    settings: settings,
    navigatorKey: navigator,
    startPage: query['page'] ?? 'hiragana',
  );
}

/// The first [count] strokes of [kana] as a learner's finger might trace
/// them: the KanjiVG line, a little off, in pad fractions.
List<List<Offset>> _fingerStrokes(KanaStrokes data, String kana, int count) {
  final drawing = data.drawing(kana);
  // The pad paints the drawing with 10 units around a 109 box.
  const box = kanjiVgBox + 20;
  return [
    for (final (i, stroke) in drawing.strokes.take(count).indexed)
      for (final metric in stroke.path.computeMetrics())
        [
          for (var t = 0.0; t <= 1.0001; t += 1 / 40)
            () {
              final p = metric.getTangentForOffset(metric.length * t)!.position;
              final wobble = math.sin(t * 9 + i) * 1.6;
              return Offset(
                (p.dx + 10 + wobble) / box,
                (p.dy + 10 - wobble) / box,
              );
            }(),
        ],
  ];
}

class _LockPreview extends StatelessWidget {
  const _LockPreview({
    required this.style,
    required this.kana,
    required this.group,
  });

  final LockStyle style;
  final String kana;

  /// The Mirip style's group.
  final String group;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return FutureBuilder(
      future: (KanaStrokes.load(), KanaWords.load()).wait,
      builder: (context, snapshot) {
        final data = snapshot.data;
        if (data == null) return const SizedBox();
        final pool = kanaPool(allKanaGroups.toSet());
        final pick = pool.firstWhere((k) => k.romaji == kana);
        return Stack(
          fit: StackFit.expand,
          children: [
            // Web only: Flutter web fetches its Japanese fallback font on
            // first use; a hidden line of kana (normal and bold) makes it
            // load for the card.
            for (final weight in const [FontWeight.w400, FontWeight.w700])
              Text(
                '${pick.hiragana}${pick.katakana}火${data.$2[pick.kana]?.word}',
                locale: const Locale('ja'),
                style: TextStyle(
                  color: const Color(0x00000000),
                  fontSize: 4,
                  fontWeight: weight,
                ),
              ),
            LockCard(
              style: style,
              data: LockCardData.of(pick, l, strokes: data.$1, words: data.$2)
                  .withMirip(
                    MiripCardText.of(
                      miripById(group) ?? miripById('h11')!,
                      l,
                      strokes: data.$1,
                    ),
                  ),
            ),
          ],
        );
      },
    );
  }
}

/// The widgets' Android side, faked: one Kana and two Kuis widgets placed,
/// no files, pinning works.
class _PreviewWidgetChannel extends HomeWidgetChannel {
  @override
  Future<String?> folder() async => null;

  @override
  Future<void> refresh([List<int>? ids]) async {}

  @override
  Future<Map<HomeWidgetKind, int>> counts() async => {
    HomeWidgetKind.kana: 1,
    HomeWidgetKind.quiz: 2,
  };

  @override
  Future<bool> pin(HomeWidgetKind kind, String pendingPath) async => true;

  @override
  Future<KanaLink?> initialLink() async => null;

  @override
  Stream<KanaLink> get links => const Stream.empty();

  @override
  Future<void> configDone(int id) async {}

  @override
  Future<void> configCancel() async {}
}

/// Android's side, faked: the feature looks on, nothing is written.
class _PreviewLockChannel extends LockChannel {
  const _PreviewLockChannel();

  @override
  Future<String?> cardsFolder() async => null;

  @override
  Future<bool> start() async => true;

  @override
  Future<void> stop() async {}

  @override
  Future<bool> isRunning() async => true;

  @override
  Future<void> setTarget(String target) async {}

  @override
  Future<bool> openBatterySettings() async => false;

  @override
  Future<bool> openAppSettings() async => false;
}
