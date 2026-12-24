import 'package:material_ui/material_ui.dart';

import 'app_shell.dart';
import 'kana.dart';
import 'kana_sheet/kana_sheet.dart';
import 'l10n/app_localizations.dart';
import 'mirip/mirip_focus.dart';
import 'mirip/mirip_groups.dart';
import 'mirip/mirip_tab.dart';

const _ja = Locale('ja');

/// The tabs of a kana page: the three tables, then Mirip (look-alikes).
enum KanaTab {
  basic,
  dakuten,
  combined,
  mirip;

  /// The tab's table; null for Mirip.
  KanaTable? get table => switch (this) {
    basic => KanaTable.basic,
    dakuten => KanaTable.dakuten,
    combined => KanaTable.combined,
    mirip => null,
  };
}

/// The hiragana or katakana tables, one at a time, or the look-alikes.
class KanaPage extends StatefulWidget {
  const KanaPage({
    super.key,
    this.katakana = false,
    this.tab = KanaTab.basic,
    this.scrollToEnd = false,
  });

  final bool katakana;

  /// The tab shown first.
  final KanaTab tab;

  /// Preview hook: scroll to the bottom once the content is there.
  final bool scrollToEnd;

  @override
  State<KanaPage> createState() => _KanaPageState();
}

class _KanaPageState extends State<KanaPage> {
  late KanaTab _tab = widget.tab;
  final _scroll = ScrollController();

  /// A widget asked for a group of this script's Mirip tab.
  MiripFocus? _focus;

  @override
  void initState() {
    super.initState();
    if (widget.scrollToEnd) _scrollToEnd(20);
    miripFocus.addListener(_focusChanged);
    // A link that came before this page was built.
    WidgetsBinding.instance.addPostFrameCallback((_) => _focusChanged());
  }

  void _focusChanged() {
    final focus = miripFocus.value;
    if (!mounted) return;
    if (focus == null || focus == _focus) return;
    if (miripById(focus.id)?.katakana != widget.katakana) return;
    setState(() {
      _tab = KanaTab.mirip;
      _focus = focus;
    });
    AppShell.open(context, widget.katakana ? 'katakana' : 'hiragana');
  }

  /// The Mirip tab loads its stroke data first, so try for a while.
  void _scrollToEnd(int tries) {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 150));
      if (!mounted) return;
      if (_scroll.hasClients) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
      if (tries > 1) _scrollToEnd(tries - 1);
    });
  }

  @override
  void dispose() {
    miripFocus.removeListener(_focusChanged);
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final headStyle = TextStyle(
      color: colors.onSurfaceVariant,
      fontSize: 12,
      fontWeight: FontWeight.w600,
    );
    final table = _tab.table;
    return ListView(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        SegmentedButton<KanaTab>(
          expandedInsets: EdgeInsets.zero,
          showSelectedIcon: false,
          segments: [
            for (final tab in KanaTab.values)
              ButtonSegment(value: tab, label: Text(_tabLabel(l, tab))),
          ],
          selected: {_tab},
          onSelectionChanged: (tabs) => setState(() => _tab = tabs.single),
        ),
        const SizedBox(height: 8),
        if (table == null)
          MiripTab(katakana: widget.katakana, focus: _focus)
        else
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Table(
                columnWidths: const {0: FixedColumnWidth(30)},
                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                border: TableBorder(
                  horizontalInside: BorderSide(color: colors.outlineVariant),
                ),
                children: [
                  TableRow(
                    children: [
                      const SizedBox(height: 28),
                      for (final column in table.columns)
                        Text(
                          column,
                          textAlign: TextAlign.center,
                          style: headStyle,
                        ),
                    ],
                  ),
                  for (final row in table.rows)
                    TableRow(
                      children: [
                        Text(
                          row.label,
                          textAlign: TextAlign.center,
                          style: headStyle,
                        ),
                        for (final cell in row.cells)
                          if (cell == null)
                            const SizedBox()
                          else
                            _KanaCell(
                              kana: widget.katakana
                                  ? toKatakana(cell.kana)
                                  : cell.kana,
                              romaji: cell.romaji,
                              katakana: widget.katakana,
                            ),
                      ],
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

String _tabLabel(AppLocalizations l, KanaTab tab) => switch (tab) {
  KanaTab.basic => l.kanaBasic,
  KanaTab.dakuten => l.kanaDakuten,
  KanaTab.combined => l.kanaCombined,
  KanaTab.mirip => l.kanaMirip,
};

/// One kana of the table; a tap opens its sheet (how to write it).
class _KanaCell extends StatelessWidget {
  const _KanaCell({
    required this.kana,
    required this.romaji,
    required this.katakana,
  });

  final String kana;
  final String romaji;
  final bool katakana;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      onTap: () => showKanaSheet(
        context,
        kana: kana,
        romaji: romaji,
        katakana: katakana,
      ),
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Column(
          children: [
            Text(
              kana,
              locale: _ja,
              style: TextStyle(
                color: colors.onSurface,
                fontSize: 22,
                height: 26 / 22,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              romaji,
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 12,
                height: 14 / 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A kana drawn as a menu icon, in the size and color of the icons around it.
class KanaIcon extends StatelessWidget {
  const KanaIcon(this.kana, {super.key});

  final String kana;

  @override
  Widget build(BuildContext context) {
    final icons = IconTheme.of(context);
    final size = icons.size ?? 24;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: Center(
          child: Text(
            kana,
            locale: _ja,
            textScaler: TextScaler.noScaling,
            style: TextStyle(
              color: icons.color,
              fontSize: size * 0.9,
              height: 1,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
