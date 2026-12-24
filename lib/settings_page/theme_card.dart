import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../settings.dart';
import 'setting_card.dart';

/// Pengaturan > Tema: Terang / Gelap / Sistem.
class ThemeCard extends StatelessWidget {
  const ThemeCard({super.key, required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SettingCard(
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
    );
  }
}

/// The theme's name, for the Tema row.
String themeLabel(ThemeMode mode, AppLocalizations l) => switch (mode) {
  ThemeMode.light => l.themeLight,
  ThemeMode.dark => l.themeDark,
  ThemeMode.system => l.themeSystem,
};
