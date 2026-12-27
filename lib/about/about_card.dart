import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'app_version.dart';
import 'web_link.dart';

/// Tentang: the app's name and version, the KanjiVG credit and the privacy
/// policy link. On Akun and on Pengaturan > Tentang.
class AboutCard extends StatelessWidget {
  const AboutCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Card(
      key: const ValueKey('about-card'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.appName,
              style: TextStyle(
                color: colors.onSurface,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              l.aboutVersion(appVersion),
              style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
            ),
            const SizedBox(height: 12),
            for (final credit in [
              l.creditKanjiVG,
              l.creditTanos,
              l.creditJtc,
              l.creditJmdict,
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  credit,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 13,
                  ),
                ),
              ),
            TextButton.icon(
              key: const ValueKey('privacy-link'),
              onPressed: () => WebLink.open(privacyPolicyUrl),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 0),
                foregroundColor: colors.primary,
              ),
              icon: const Icon(LucideIcons.externalLink, size: 16),
              label: Text(l.privacyPolicy),
            ),
          ],
        ),
      ),
    );
  }
}
