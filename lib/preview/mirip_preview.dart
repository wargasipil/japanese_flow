import 'package:material_ui/material_ui.dart';

import '../kana_page.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import '../mirip/mirip_tab.dart';
import '../settings.dart';
import '../theme.dart';

/// The Mirip tab's preview shots (`&page=hiragana|katakana`):
/// `mirip` (the tab's top), `mirip-end` (scrolled to the end), `mirip-play`
/// (every card held mid-animation, `&at=0.75` of the way). Null for other
/// shots.
Widget? miripPreview(
  String shot,
  Map<String, String> query,
  AppSettings settings,
) {
  final page = query['page'] == 'katakana' ? 'katakana' : 'hiragana';
  if (shot == 'mirip' || shot == 'mirip-end') {
    return MainApp(
      settings: settings,
      startPage: page,
      kanaTab: KanaTab.mirip,
      kanaAtEnd: shot == 'mirip-end',
    );
  }
  if (shot != 'mirip-play') return null;
  final at = double.tryParse(query['at'] ?? '') ?? 0.75;
  final katakana = page == 'katakana';
  return ListenableBuilder(
    listenable: settings,
    builder: (context, _) => MaterialApp(
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: settings.themeMode,
      locale: settings.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      localeListResolutionCallback: (preferred, _) => resolveLocale(preferred),
      home: Builder(
        builder: (context) {
          final l = AppLocalizations.of(context);
          return Scaffold(
            appBar: AppBar(
              title: Text(katakana ? l.navKatakana : l.navHiragana),
            ),
            body: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Web only: Flutter web fetches its Japanese fallback font
                // on first use; a hidden line of kana makes it load before
                // the tips (else they can show tofu boxes).
                Text(
                  _allKana,
                  locale: const Locale('ja'),
                  style: const TextStyle(
                    color: Colors.transparent,
                    fontSize: 4,
                  ),
                ),
                MiripTab(katakana: katakana, playAt: at),
              ],
            ),
          );
        },
      ),
    ),
  );
}

/// Every hiragana and katakana from ぁ to ゖ and ァ to ヶ.
final _allKana = String.fromCharCodes([
  for (var c = 0x3041; c <= 0x3096; c++) c,
  for (var c = 0x30A1; c <= 0x30F6; c++) c,
]);
