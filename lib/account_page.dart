import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'home_widgets/home_widget_channel.dart';
import 'home_widgets/widgets_card.dart';
import 'l10n/app_localizations.dart';
import 'lock/lock_platform.dart';
import 'lock/lock_screen_card.dart';
import 'settings.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key, required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // The mockup puts the lock-screen card first (Android only).
        if (lockScreenAvailable) ...[
          LockScreenCard(settings: settings.lock),
          const SizedBox(height: 12),
        ],
        // Home-screen widgets (Android only).
        if (homeWidgetsAvailable) ...[
          const WidgetsCard(),
          const SizedBox(height: 12),
        ],
        _SettingCard(
          title: l.themeTitle,
          child: SegmentedButton<ThemeMode>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: ThemeMode.light,
                icon: const Icon(LucideIcons.sun),
                label: Text(l.themeLight),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                icon: const Icon(LucideIcons.moon),
                label: Text(l.themeDark),
              ),
              ButtonSegment(
                value: ThemeMode.system,
                icon: const Icon(LucideIcons.monitor),
                label: Text(l.themeSystem),
              ),
            ],
            selected: {settings.themeMode},
            onSelectionChanged: (modes) => settings.themeMode = modes.single,
          ),
        ),
        const SizedBox(height: 12),
        _SettingCard(
          title: l.languageTitle,
          child: SegmentedButton<AppLanguage>(
            showSelectedIcon: false,
            segments: [
              // Language names stay in their own language, so anyone can
              // find theirs.
              const ButtonSegment(
                value: AppLanguage.id,
                label: Text('Indonesia'),
              ),
              const ButtonSegment(
                value: AppLanguage.en,
                label: Text('English'),
              ),
              ButtonSegment(
                value: AppLanguage.system,
                icon: const Icon(LucideIcons.smartphone),
                label: Text(l.languageSystem),
              ),
            ],
            selected: {settings.language},
            onSelectionChanged: (languages) =>
                settings.language = languages.single,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          l.creditKanjiVG,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class _SettingCard extends StatelessWidget {
  const _SettingCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [Text(title), child],
        ),
      ),
    );
  }
}
