import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'account_page.dart';
import 'app_shell.dart';
import 'home_page.dart';
import 'kana_page.dart';
import 'l10n/app_localizations.dart';
import 'preview/preview_app.dart';
import 'preview/preview_mode.dart';
import 'settings.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = await AppSettings.load();
  // The screenshot build opens the screen named in the URL.
  runApp(kPreview ? previewApp(settings) : MainApp(settings: settings));
}

class MainApp extends StatelessWidget {
  const MainApp({
    super.key,
    required this.settings,
    this.navigatorKey,
    this.startPage,
    this.startOnAccount = false,
  });

  final AppSettings settings;
  final GlobalKey<NavigatorState>? navigatorKey;

  /// Where the app opens (previews): a menu page id, or the Akun page.
  final String? startPage;
  final bool startOnAccount;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => MaterialApp(
        navigatorKey: navigatorKey,
        onGenerateTitle: (context) => AppLocalizations.of(context).appName,
        theme: lightTheme,
        darkTheme: darkTheme,
        themeMode: settings.themeMode,
        locale: settings.locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        localeListResolutionCallback: (preferred, _) =>
            resolveLocale(preferred),
        home: AppShell(
          startPage: startPage,
          startOnAccount: startOnAccount,
          pages: [
            MenuPage(
              id: 'home',
              label: (l) => l.navHome,
              title: (l) => l.appName,
              icon: const Icon(LucideIcons.house),
              body: const HomePage(),
            ),
            MenuPage(
              id: 'hiragana',
              label: (l) => l.navHiragana,
              group: (l) => l.groupKana,
              icon: const KanaIcon('あ'),
              body: const KanaPage(),
            ),
            MenuPage(
              id: 'katakana',
              label: (l) => l.navKatakana,
              group: (l) => l.groupKana,
              icon: const KanaIcon('ア'),
              body: const KanaPage(katakana: true),
            ),
          ],
          account: AccountPage(settings: settings),
        ),
      ),
    );
  }
}
