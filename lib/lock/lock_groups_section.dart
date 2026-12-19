import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../kana.dart';
import '../l10n/app_localizations.dart';
import 'kana_pool.dart';
import 'lock_group_tile.dart';
import 'lock_settings.dart';

/// The tick boxes of the lock-screen card, Hiragana then Katakana, and the
/// line with how many kana are in the shuffle.
class LockGroupsSection extends StatelessWidget {
  const LockGroupsSection({super.key, required this.settings});

  final LockSettings settings;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final s = settings;
    final heading = TextStyle(
      color: colors.onSurfaceVariant,
      fontSize: 12,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.3,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final script in KanaScript.values) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 12, 0, 2),
            child: Text(
              (script == KanaScript.hiragana ? l.navHiragana : l.navKatakana)
                  .toUpperCase(),
              style: heading,
            ),
          ),
          for (final g in allKanaGroups.where((g) => g.script == script))
            LockGroupTile(
              key: ValueKey('lock-group-${groupKey(g)}'),
              label: switch (g.table) {
                KanaTable.basic => l.kanaBasic,
                KanaTable.dakuten => l.kanaDakuten,
                KanaTable.combined => l.kanaCombined,
              },
              sample: switch ((g.table, script)) {
                (KanaTable.basic, _) => null,
                (KanaTable.dakuten, KanaScript.hiragana) => 'が ぱ',
                (KanaTable.dakuten, KanaScript.katakana) => 'ガ パ',
                (KanaTable.combined, KanaScript.hiragana) => 'きゃ',
                (KanaTable.combined, KanaScript.katakana) => 'キャ',
              },
              count: kanaOfGroup(g).length,
              value: s.groups.contains(g),
              // The last ticked box stays on; say why instead of greying it.
              onChanged: (on) {
                if (!s.setGroup(g, on)) {
                  ScaffoldMessenger.maybeOf(context)
                    ?..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(content: Text(l.lockKeepOne)));
                }
              },
            ),
        ],
        const SizedBox(height: 12),
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              spacing: 8,
              children: [
                Icon(
                  LucideIcons.shuffle,
                  size: 18,
                  color: colors.onPrimaryContainer,
                ),
                Expanded(
                  child: Text(
                    l.lockPool(s.poolCount),
                    style: TextStyle(
                      color: colors.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
