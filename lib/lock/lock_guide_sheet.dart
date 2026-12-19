import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'lock_channel.dart';

/// Shown the first time the lock-screen kana is turned on: what to change on
/// the phone so the kana stays (lock-screen magazines, battery limits).
Future<void> showLockGuideSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => const LockGuideSheet(),
    );

class LockGuideSheet extends StatelessWidget {
  const LockGuideSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final outlined = OutlinedButton.styleFrom(
      minimumSize: const Size.fromHeight(44),
      foregroundColor: colors.onSurface,
      side: BorderSide(color: colors.outlineVariant),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );
    Widget step(IconData icon, String text) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Icon(icon, size: 20, color: colors.primary),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: colors.onSurface, height: 1.4),
          ),
        ),
      ],
    );
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Text(
              l.lockGuideTitle,
              style: TextStyle(
                color: colors.onSurface,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            step(LucideIcons.wallpaper, l.lockGuideMagazine),
            step(LucideIcons.batteryCharging, l.lockGuideBattery),
            step(LucideIcons.bell, l.lockGuideNotification),
            OutlinedButton.icon(
              onPressed: () async {
                if (!await LockChannel.instance.openBatterySettings()) {
                  await LockChannel.instance.openAppSettings();
                }
              },
              style: outlined,
              icon: const Icon(LucideIcons.batteryCharging, size: 18),
              label: Text(l.lockOpenBattery),
            ),
            OutlinedButton.icon(
              onPressed: LockChannel.instance.openAppSettings,
              style: outlined,
              icon: const Icon(LucideIcons.settings, size: 18),
              label: Text(l.lockOpenAppSettings),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(44),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                l.lockGuideDone,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
