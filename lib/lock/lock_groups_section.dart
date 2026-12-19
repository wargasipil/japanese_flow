import 'package:material_ui/material_ui.dart';

import 'kana_groups_picker.dart';
import 'lock_settings.dart';

/// The tick boxes of the lock-screen card, Hiragana then Katakana, and the
/// line with how many kana are in the shuffle.
class LockGroupsSection extends StatelessWidget {
  const LockGroupsSection({super.key, required this.settings});

  final LockSettings settings;

  @override
  Widget build(BuildContext context) {
    return KanaGroupsPicker(
      groups: settings.groups,
      onToggle: settings.setGroup,
      keyPrefix: 'lock-group-',
    );
  }
}
