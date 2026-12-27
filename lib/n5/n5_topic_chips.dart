import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'n5_word.dart';

/// The topic chips with their word counts: Semua + every topic. The first
/// few show; "+ N lagi" opens the rest.
class N5TopicChips extends StatefulWidget {
  const N5TopicChips({
    super.key,
    required this.counts,
    required this.total,
    required this.selected,
    required this.onSelected,
  });

  /// The level's topics in chip order, with their word counts.
  final Map<N5Topic, int> counts;
  final int total;

  /// The chosen topic; null is Semua.
  final N5Topic? selected;
  final ValueChanged<N5Topic?> onSelected;

  /// Topics shown before "+ N lagi".
  static const folded = 6;

  @override
  State<N5TopicChips> createState() => _N5TopicChipsState();
}

class _N5TopicChipsState extends State<N5TopicChips> {
  late bool _open =
      widget.selected != null &&
      widget.counts.keys.toList().indexOf(widget.selected!) >=
          N5TopicChips.folded;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final topics = widget.counts.keys.toList();
    final shown = _open ? topics : topics.take(N5TopicChips.folded);
    Widget chip(
      String id,
      String label,
      int count,
      bool selected,
      void Function() tap,
    ) => ChoiceChip(
      key: ValueKey(id),
      label: Text('$label $count'),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => tap(),
      selectedColor: colors.primaryContainer,
      backgroundColor: colors.surface,
      side: BorderSide(
        color: selected ? colors.primary : colors.outlineVariant,
      ),
      labelStyle: TextStyle(
        color: selected ? colors.onPrimaryContainer : colors.onSurface,
        fontSize: 13,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      visualDensity: VisualDensity.compact,
    );
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        chip(
          'n5-topic-all',
          l.n5TopicAll,
          widget.total,
          widget.selected == null,
          () => widget.onSelected(null),
        ),
        for (final t in shown)
          chip(
            'n5-topic-${t.name}',
            t.label(l),
            widget.counts[t] ?? 0,
            widget.selected == t,
            () => widget.onSelected(t),
          ),
        ActionChip(
          key: const ValueKey('n5-topic-more'),
          label: Text(
            _open
                ? l.n5TopicLess
                : l.n5TopicMore(topics.length - N5TopicChips.folded),
          ),
          onPressed: () => setState(() => _open = !_open),
          backgroundColor: colors.surface,
          side: BorderSide(color: colors.outlineVariant),
          labelStyle: TextStyle(color: colors.primary, fontSize: 13),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
  }
}
