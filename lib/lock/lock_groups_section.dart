import 'package:material_ui/material_ui.dart';

import 'kana_groups_picker.dart';
import 'lock_settings.dart';
import 'lock_style.dart';
import 'mirip_lock_pool.dart';

/// The tick boxes of the lock-screen card, Hiragana then Katakana, and the
/// line with how many kana (Mirip style: groups) are in the shuffle.
class LockGroupsSection extends StatelessWidget {
  const LockGroupsSection({super.key, required this.settings});

  final LockSettings settings;

  @override
  Widget build(BuildContext context) {
    return KanaGroupsPicker(
      groups: settings.groups,
      onToggle: settings.setGroup,
      keyPrefix: 'lock-group-',
      poolText: settings.style == LockStyle.mirip
          ? (l, groups) => l.lockPoolGroups(miripLockPool(groups).length)
          : null,
    );
  }
}
