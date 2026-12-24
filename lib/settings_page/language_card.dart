import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../settings.dart';
import 'setting_card.dart';

/// Pengaturan > Bahasa: Indonesia / English / Sistem.
class LanguageCard extends StatelessWidget {
  const LanguageCard({super.key, required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SettingCard(
      title: l.languageTitle,
      child: SegmentedButton<AppLanguage>(
        showSelectedIcon: false,
        segments: [
          // Language names stay in their own language, so anyone can find
          // theirs.
          const ButtonSegment(value: AppLanguage.id, label: Text('Indonesia')),
          const ButtonSegment(value: AppLanguage.en, label: Text('English')),
          ButtonSegment(
            value: AppLanguage.system,
            icon: const Icon(LucideIcons.smartphone),
            label: Text(l.languageSystem),
          ),
        ],
        selected: {settings.language},
        onSelectionChanged: (languages) => settings.language = languages.single,
      ),
    );
  }
}

/// The language's name (in its own language), for the Bahasa row.
String languageLabel(AppLanguage language, AppLocalizations l) =>
    switch (language) {
      AppLanguage.id => 'Indonesia',
      AppLanguage.en => 'English',
      AppLanguage.system => l.languageSystem,
    };
