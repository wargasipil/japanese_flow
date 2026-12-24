import 'package:material_ui/material_ui.dart';

import '../about/app_version.dart';
import '../home_widgets/home_widget_channel.dart';
import '../home_widgets/home_widget_kind.dart';
import '../l10n/app_localizations.dart';
import '../section_heading.dart';
import '../settings.dart';
import 'language_card.dart';
import 'settings_nav.dart';
import 'settings_row.dart';
import 'theme_card.dart';

/// Pengaturan's list (San's pick B): sections of rows, each with its current
/// value; a row opens its own page.
class SettingsList extends StatefulWidget {
  const SettingsList({super.key, required this.settings, required this.nav});

  final AppSettings settings;
  final SettingsNav nav;

  @override
  State<SettingsList> createState() => _SettingsListState();
}

class _SettingsListState extends State<SettingsList> {
  int _placed = 0;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Widgets get placed on the home screen and in the Widget page: count
    // again on resume and when the list shows again.
    _lifecycle = AppLifecycleListener(onResume: _count);
    widget.nav.addListener(_navChanged);
    _count();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    widget.nav.removeListener(_navChanged);
    super.dispose();
  }

  void _navChanged() {
    if (widget.nav.topic == null) _count();
  }

  Future<void> _count() async {
    if (!homeWidgetsAvailable) return;
    final counts = await HomeWidgetChannel.instance.counts();
    final placed = counts.values.fold(0, (a, b) => a + b);
    if (mounted && placed != _placed) setState(() => _placed = placed);
  }

  String _value(SettingsTopic topic, AppLocalizations l) {
    final s = widget.settings;
    return switch (topic) {
      SettingsTopic.lock =>
        s.lock.enabled
            ? l.settingsLockOn(s.lock.style.label(l))
            : l.settingsLockOff,
      SettingsTopic.widgets => l.settingsWidgetsValue(
        HomeWidgetKind.values.length,
        _placed,
      ),
      SettingsTopic.theme => themeLabel(s.themeMode, l),
      SettingsTopic.language => languageLabel(s.language, l),
      SettingsTopic.about => l.settingsAboutValue(appVersion),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final sections = [
      (l.settingsOutside, [SettingsTopic.lock, SettingsTopic.widgets]),
      (l.settingsLook, [SettingsTopic.theme, SettingsTopic.language]),
      (l.aboutTitle, [SettingsTopic.about]),
    ];
    return ListenableBuilder(
      // The values follow the settings live.
      listenable: Listenable.merge([widget.settings, widget.settings.lock]),
      builder: (context, _) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: [
          for (final (heading, topics) in sections)
            if (topics.where((t) => t.available).toList() case final shown
                when shown.isNotEmpty) ...[
              SectionHeading(
                heading,
                padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
              ),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (final (i, topic) in shown.indexed) ...[
                      if (i > 0) const Divider(height: 1),
                      SettingsRow(
                        key: ValueKey('settings-row-${topic.name}'),
                        icon: topic.icon,
                        title: topic == SettingsTopic.about
                            ? l.settingsAboutRow
                            : topic.title(l),
                        value: _value(topic, l),
                        onTap: () => widget.nav.open(topic),
                      ),
                    ],
                  ],
                ),
              ),
            ],
        ],
      ),
    );
  }
}
