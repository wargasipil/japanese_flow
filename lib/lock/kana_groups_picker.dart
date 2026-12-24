import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../kana.dart';
import '../l10n/app_localizations.dart';
import '../mirip/mirip_groups.dart';
import 'kana_pool.dart';
import 'lock_group_tile.dart';

/// Tick boxes for kana groups, Hiragana then Katakana, and the line with how
/// many kana are in the shuffle. Used by the lock-screen card and by the
/// home-screen widgets' setup. [pairs]: only the three tables (Dasar /
/// Dakuten / Gabungan) as hiragana groups, for a widget that always shows
/// both scripts.
class KanaGroupsPicker extends StatelessWidget {
  const KanaGroupsPicker({
    super.key,
    required this.groups,
    required this.onToggle,
    this.pairs = false,
    this.scripts = false,
    this.keyPrefix = 'group-',
    this.poolText,
  });

  final Set<KanaGroup> groups;

  /// Ticks or unticks a group; false when it refused (the last ticked one).
  final bool Function(KanaGroup group, bool on) onToggle;
  final bool pairs;

  /// Only Hiragana and Katakana (their Dasar groups stand for the script),
  /// for the look-alike widgets.
  final bool scripts;

  /// The text of the shuffle line; null = "N kana dalam acakan".
  final String Function(AppLocalizations l, Set<KanaGroup> groups)? poolText;

  /// Each tile's key is `<keyPrefix><groupKey>`, for tests.
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final heading = TextStyle(
      color: colors.onSurfaceVariant,
      fontSize: 12,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.3,
    );
    Widget tile(KanaGroup g) => LockGroupTile(
      key: ValueKey('$keyPrefix${groupKey(g)}'),
      label: scripts
          ? (g.script == KanaScript.hiragana ? l.navHiragana : l.navKatakana)
          : switch (g.table) {
              KanaTable.basic => l.kanaBasic,
              KanaTable.dakuten => l.kanaDakuten,
              KanaTable.combined => l.kanaCombined,
            },
      sample: switch ((g.table, g.script, pairs)) {
        _ when scripts => g.script == KanaScript.hiragana ? 'ね れ わ' : 'シ ツ',
        (KanaTable.basic, _, false) => null,
        (KanaTable.basic, _, true) => 'あ ア',
        (KanaTable.dakuten, _, true) => 'が ガ',
        (KanaTable.combined, _, true) => 'きゃ キャ',
        (KanaTable.dakuten, KanaScript.hiragana, _) => 'が ぱ',
        (KanaTable.dakuten, KanaScript.katakana, _) => 'ガ パ',
        (KanaTable.combined, KanaScript.hiragana, _) => 'きゃ',
        (KanaTable.combined, KanaScript.katakana, _) => 'キャ',
      },
      count: scripts
          ? miripEntries(katakana: g.script == KanaScript.katakana).length
          : kanaOfGroup(g).length,
      value: groups.contains(g),
      // The last ticked box stays on; say why instead of greying it.
      onChanged: (on) {
        if (!onToggle(g, on)) {
          ScaffoldMessenger.maybeOf(context)
            ?..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(l.lockKeepOne)));
        }
      },
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (scripts) ...[
          const SizedBox(height: 8),
          for (final g in allKanaGroups.where(
            (g) => g.table == KanaTable.basic,
          ))
            tile(g),
        ] else if (pairs) ...[
          const SizedBox(height: 8),
          for (final g in allKanaGroups.where(
            (g) => g.script == KanaScript.hiragana,
          ))
            tile(g),
        ] else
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
              tile(g),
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
                    poolText?.call(l, groups) ??
                        l.lockPool(kanaPool(groups).length),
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
