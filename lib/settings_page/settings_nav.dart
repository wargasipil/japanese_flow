import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../app_shell.dart';
import '../home_widgets/home_widget_channel.dart';
import '../lock/lock_platform.dart';
import '../sub_pages.dart';

/// The pages inside Pengaturan, in list order. The names are the sub-page ids
/// of [AppShell.open] (`AppShell.open(context, 'settings', sub: 'lock')`).
enum SettingsTopic {
  lock,
  widgets,
  theme,
  language,
  about;

  static SettingsTopic? byName(String? name) => values.asNameMap()[name];

  /// The page's title in the top bar.
  AppText get title => switch (this) {
    lock => (l) => l.settingsLock,
    widgets => (l) => l.widgetsTitle,
    theme => (l) => l.themeTitle,
    language => (l) => l.languageTitle,
    about => (l) => l.aboutTitle,
  };

  IconData get icon => switch (this) {
    lock => LucideIcons.lock,
    widgets => LucideIcons.layoutGrid,
    theme => LucideIcons.sun,
    language => LucideIcons.languages,
    about => LucideIcons.info,
  };

  /// The lock screen and the widgets exist on Android only.
  bool get available => switch (this) {
    lock => lockScreenAvailable,
    widgets => homeWidgetsAvailable,
    theme || language || about => true,
  };
}

/// Which Pengaturan page shows: the list (null) or one topic. Kept by the
/// app's home, so the open page survives a theme or language change.
class SettingsNav extends ChangeNotifier implements SubPages {
  SettingsTopic? _topic;

  SettingsTopic? get topic => _topic;

  @override
  AppText? get title => _topic?.title;

  @override
  void show(String? id) => open(SettingsTopic.byName(id));

  /// Opens [topic]'s page; null (or a topic this platform lacks) the list.
  void open(SettingsTopic? topic) {
    final next = topic != null && topic.available ? topic : null;
    if (next == _topic) return;
    _topic = next;
    notifyListeners();
  }

  @override
  void back() => open(null);
}
