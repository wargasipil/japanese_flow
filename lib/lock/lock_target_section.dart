import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'lock_settings.dart';

/// "Pasang di": the lock screen only, or lock and home screen.
class LockTargetSection extends StatelessWidget {
  const LockTargetSection({
    super.key,
    required this.target,
    required this.onChanged,
  });

  final LockTarget target;
  final ValueChanged<LockTarget> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(
          l.lockTargetTitle,
          style: TextStyle(
            color: colors.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
        SegmentedButton<LockTarget>(
          key: const ValueKey('lock-target'),
          showSelectedIcon: false,
          expandedInsets: EdgeInsets.zero,
          segments: [
            ButtonSegment(
              value: LockTarget.lock,
              icon: const Icon(LucideIcons.lock),
              label: Text(l.lockTargetLock),
            ),
            ButtonSegment(
              value: LockTarget.both,
              icon: const Icon(LucideIcons.smartphone),
              label: Text(l.lockTargetBoth),
            ),
          ],
          selected: {target},
          onSelectionChanged: (targets) => onChanged(targets.single),
        ),
        if (target == LockTarget.both)
          Text(
            l.lockTargetBothHint,
            style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
          ),
      ],
    );
  }
}
