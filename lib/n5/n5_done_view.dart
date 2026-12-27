import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// The end of a session: how many words were Hafal / Belum, back to the
/// deck (the solid button) or another session.
class N5DoneView extends StatelessWidget {
  const N5DoneView({
    super.key,
    required this.known,
    required this.notYet,
    required this.onBack,
    required this.onAgain,
  });

  final int known;
  final int notYet;
  final VoidCallback onBack;

  /// Null when nothing is left to study today.
  final VoidCallback? onAgain;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
    );
    return Padding(
      key: const ValueKey('n5-done'),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(LucideIcons.partyPopper, size: 48, color: colors.primary),
          const SizedBox(height: 16),
          Text(
            l.n5DoneTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l.n5DoneSummary(known, notYet),
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.onSurfaceVariant, fontSize: 15),
          ),
          const SizedBox(height: 28),
          FilledButton(
            key: const ValueKey('n5-done-back'),
            onPressed: onBack,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              shape: shape,
            ),
            child: Text(l.n5DoneBack),
          ),
          if (onAgain != null) ...[
            const SizedBox(height: 10),
            OutlinedButton(
              key: const ValueKey('n5-done-again'),
              onPressed: onAgain,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                foregroundColor: colors.onSurface,
                side: BorderSide(color: colors.outlineVariant),
                shape: shape,
              ),
              child: Text(l.n5DoneAgain),
            ),
          ],
        ],
      ),
    );
  }
}
