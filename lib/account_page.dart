import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'about/about_card.dart';
import 'app_shell.dart';
import 'l10n/app_localizations.dart';
import 'section_heading.dart';
import 'settings_page/settings_row.dart';

/// Akun (San's pick a): Tentang and a shortcut to Pengaturan. The settings
/// themselves live in the menu (Aplikasi > Pengaturan).
class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    const heading = EdgeInsets.fromLTRB(4, 12, 4, 8);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        SectionHeading(l.aboutTitle, padding: heading),
        const AboutCard(),
        const SizedBox(height: 12),
        Card(
          clipBehavior: Clip.antiAlias,
          child: SettingsRow(
            key: const ValueKey('account-settings'),
            icon: LucideIcons.settings,
            title: l.navSettings,
            value: l.accountSettingsHint,
            onTap: () => AppShell.open(context, 'settings'),
          ),
        ),
      ],
    );
  }
}
