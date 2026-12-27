import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'account_page.dart';
import 'app_shell.dart';
import 'home_page.dart';
import 'home_widgets/kana_link_listener.dart';
import 'home_widgets/widget_language_sync.dart';
import 'kana_page.dart';
import 'n5/n5_controller.dart';
import 'n5/n5_page.dart';
import 'settings.dart';
import 'settings_page/settings_nav.dart';
import 'settings_page/settings_page.dart';

/// The app's home: the shell with the menu pages. A state of its own keeps
/// Pengaturan's open page across a theme or language change (MaterialApp
/// rebuilds then).
class AppHome extends StatefulWidget {
  const AppHome({
    super.key,
    required this.settings,
    this.startPage,
    this.startSub,
    this.startMenu = false,
    this.startOnAccount = false,
    this.kanaTab = KanaTab.basic,
    this.kanaAtEnd = false,
    this.n5Services,
  });

  final AppSettings settings;

  /// The N5 deck's store, voice and clock; null uses the real ones.
  final N5Services? n5Services;
  final String? startPage;
  final String? startSub;
  final bool startMenu;
  final bool startOnAccount;

  /// The kana pages' first tab, and whether they start scrolled to the end
  /// (previews).
  final KanaTab kanaTab;
  final bool kanaAtEnd;

  @override
  State<AppHome> createState() => _AppHomeState();
}

class _AppHomeState extends State<AppHome> {
  final _settingsNav = SettingsNav();
  late final _n5 = N5Controller(
    settings: widget.settings.n5,
    services: widget.n5Services,
  );

  @override
  void dispose() {
    _settingsNav.dispose();
    _n5.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Home-screen widgets: their files follow the app's language, and a
    // widget tap opens that kana's sheet.
    return WidgetLanguageSync(
      child: KanaLinkListener(
        // The menu's "Baru" tag goes after the first N5 session.
        child: ListenableBuilder(
          listenable: widget.settings.n5,
          builder: (context, _) => AppShell(
            startPage: widget.startPage,
            startSub: widget.startSub,
            startMenu: widget.startMenu,
            startOnAccount: widget.startOnAccount,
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
                body: KanaPage(
                  tab: widget.kanaTab,
                  scrollToEnd: widget.kanaAtEnd,
                ),
              ),
              MenuPage(
                id: 'katakana',
                label: (l) => l.navKatakana,
                group: (l) => l.groupKana,
                icon: const KanaIcon('ア'),
                body: KanaPage(
                  katakana: true,
                  tab: widget.kanaTab,
                  scrollToEnd: widget.kanaAtEnd,
                ),
              ),
              MenuPage(
                id: 'n5',
                label: (l) => l.navN5,
                group: (l) => l.groupVocab,
                icon: const Icon(LucideIcons.layers),
                body: N5Page(controller: _n5),
                badge: widget.settings.n5.seen ? null : (l) => l.badgeNew,
              ),
              MenuPage(
                id: 'settings',
                label: (l) => l.navSettings,
                group: (l) => l.groupApp,
                icon: const Icon(LucideIcons.settings),
                body: SettingsPage(
                  settings: widget.settings,
                  nav: _settingsNav,
                ),
                subPages: _settingsNav,
              ),
            ],
            account: const AccountPage(),
          ),
        ),
      ),
    );
  }
}
