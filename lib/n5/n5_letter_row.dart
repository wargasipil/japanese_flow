import 'package:material_ui/material_ui.dart';

const _ja = Locale('ja');

/// The word's letters at the top of the writing sheet (が っ こ う): the open
/// one is highlighted, a tap switches to another.
class N5LetterRow extends StatelessWidget {
  const N5LetterRow({
    super.key,
    required this.letters,
    required this.selected,
    required this.onSelected,
  });

  final List<String> letters;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: 8,
        children: [
          for (final (i, c) in letters.indexed)
            Semantics(
              button: true,
              selected: c == selected,
              label: c,
              excludeSemantics: true,
              child: Material(
                color: c == selected ? colors.primaryContainer : colors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(
                    color: c == selected
                        ? colors.primary
                        : colors.outlineVariant,
                    width: c == selected ? 1.5 : 1,
                  ),
                ),
                child: InkWell(
                  key: ValueKey('letter-row-$i'),
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => onSelected(c),
                  child: SizedBox.square(
                    dimension: 44,
                    child: Center(
                      child: Text(
                        c,
                        locale: _ja,
                        style: TextStyle(
                          color: c == selected
                              ? colors.onPrimaryContainer
                              : colors.onSurface,
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
