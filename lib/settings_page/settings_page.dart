import 'package:material_ui/material_ui.dart';

import '../about/about_card.dart';
import '../home_widgets/widgets_card.dart';
import '../lock/lock_screen_card.dart';
import '../settings.dart';
import 'language_card.dart';
import 'settings_list.dart';
import 'settings_nav.dart';
import 'theme_card.dart';

/// The menu page Pengaturan: the list, or one topic's page ([nav]). Every
/// page stays alive while another shows, like the menu pages: the lock-screen
/// card keeps its cards in sync with the language and settings, and a
/// redraw that is running goes on after Back.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.settings, required this.nav});

  final AppSettings settings;
  final SettingsNav nav;

  Widget _topicPage(SettingsTopic topic) {
    if (!topic.available) return const SizedBox.shrink();
    return ListView(
      key: PageStorageKey('settings-${topic.name}'),
      padding: const EdgeInsets.all(16),
      children: [
        switch (topic) {
          SettingsTopic.lock => LockScreenCard(settings: settings.lock),
          SettingsTopic.widgets => const WidgetsCard(showTitle: false),
          SettingsTopic.theme => ThemeCard(settings: settings),
          SettingsTopic.language => LanguageCard(settings: settings),
          SettingsTopic.about => const AboutCard(),
        },
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: nav,
      builder: (context, _) => IndexedStack(
        index: switch (nav.topic) {
          null => 0,
          final topic => topic.index + 1,
        },
        children: [
          SettingsList(settings: settings, nav: nav),
          for (final topic in SettingsTopic.values) _topicPage(topic),
        ],
      ),
    );
  }
}
