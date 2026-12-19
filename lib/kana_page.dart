import 'package:material_ui/material_ui.dart';

import 'kana.dart';
import 'kana_sheet/kana_sheet.dart';
import 'l10n/app_localizations.dart';

const _ja = Locale('ja');

/// The hiragana or katakana tables, one at a time.
class KanaPage extends StatefulWidget {
  const KanaPage({super.key, this.katakana = false});

  final bool katakana;

  @override
  State<KanaPage> createState() => _KanaPageState();
}

class _KanaPageState extends State<KanaPage> {
  KanaTable _table = KanaTable.basic;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final headStyle = TextStyle(
      color: colors.onSurfaceVariant,
      fontSize: 12,
      fontWeight: FontWeight.w600,
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        SegmentedButton<KanaTable>(
          expandedInsets: EdgeInsets.zero,
          showSelectedIcon: false,
          segments: [
            for (final table in KanaTable.values)
              ButtonSegment(value: table, label: Text(_tableLabel(l, table))),
          ],
          selected: {_table},
          onSelectionChanged: (tables) =>
              setState(() => _table = tables.single),
        ),
        const SizedBox(height: 8),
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
                    for (final column in _table.columns)
                      Text(
                        column,
                        textAlign: TextAlign.center,
                        style: headStyle,
                      ),
                  ],
                ),
                for (final row in _table.rows)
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

String _tableLabel(AppLocalizations l, KanaTable table) => switch (table) {
  KanaTable.basic => l.kanaBasic,
  KanaTable.dakuten => l.kanaDakuten,
  KanaTable.combined => l.kanaCombined,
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
