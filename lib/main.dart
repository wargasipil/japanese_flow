import 'package:material_ui/material_ui.dart';

import 'app_home.dart';
import 'home_widgets/widget_config_app.dart';
import 'kana_page.dart';
import 'l10n/app_localizations.dart';
import 'n5/n5_controller.dart';
import 'preview/preview_app.dart';
import 'preview/preview_mode.dart';
import 'settings.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = await AppSettings.load();
  // Android's widget setup screen starts the app on its own route.
  final widgetConfig = parseWidgetConfigRoute(
    WidgetsBinding.instance.platformDispatcher.defaultRouteName,
  );
  runApp(
    // The screenshot build opens the screen named in the URL.
    kPreview
        ? previewApp(settings)
        : widgetConfig != null
        ? WidgetConfigApp(settings: settings, route: widgetConfig)
        : MainApp(settings: settings),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({
    super.key,
    required this.settings,
    this.navigatorKey,
    this.startPage,
    this.startSub,
    this.startMenu = false,
    this.startOnAccount = false,
    this.kanaTab = KanaTab.basic,
    this.kanaAtEnd = false,
    this.n5Services,
  });

  final AppSettings settings;
  final GlobalKey<NavigatorState>? navigatorKey;

  /// The N5 deck's store, voice and clock (tests, previews).
  final N5Services? n5Services;

  /// Where the app opens (previews, tests): a menu page id and its sub-page
  /// (`settings` + `lock`), or the Akun page; [startMenu] opens the menu.
  final String? startPage;
  final String? startSub;
  final bool startMenu;
  final bool startOnAccount;

  /// The kana pages' first tab, and whether they start scrolled to the end.
  final KanaTab kanaTab;
  final bool kanaAtEnd;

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
        home: AppHome(
          settings: settings,
          startPage: startPage,
          startSub: startSub,
          startMenu: startMenu,
          startOnAccount: startOnAccount,
          kanaTab: kanaTab,
          kanaAtEnd: kanaAtEnd,
          n5Services: n5Services,
        ),
      ),
    );
  }
}
