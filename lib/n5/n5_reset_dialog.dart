import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// Which cards a reset clears.
enum N5ResetScope { topic, all }

/// The card counts an option shows: `<n> kartu · <h> hafal`.
typedef N5ResetCounts = ({int cards, int known});

/// "Atur ulang progres?": the chosen topic (picked by default) or every
/// card, each with its counts, then Batal / a red Atur ulang. With Semua
/// chosen on the page only "Semua kartu" is offered. Returns the scope, or
/// null when cancelled.
Future<N5ResetScope?> showN5ResetDialog(
  BuildContext context, {
  required String? topicLabel,
  required N5ResetCounts? topicCounts,
  required N5ResetCounts allCounts,
}) => showDialog<N5ResetScope>(
  context: context,
  builder: (_) => N5ResetDialog(
    topicLabel: topicLabel,
    topicCounts: topicCounts,
    allCounts: allCounts,
  ),
);

class N5ResetDialog extends StatefulWidget {
  const N5ResetDialog({
    super.key,
    required this.topicLabel,
    required this.topicCounts,
    required this.allCounts,
  });

  /// The chosen topic's name; null when Semua is chosen.
  final String? topicLabel;
  final N5ResetCounts? topicCounts;
  final N5ResetCounts allCounts;

  @override
  State<N5ResetDialog> createState() => _N5ResetDialogState();
}

class _N5ResetDialogState extends State<N5ResetDialog> {
  late N5ResetScope _scope = widget.topicLabel == null
      ? N5ResetScope.all
      : N5ResetScope.topic;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    Widget option(N5ResetScope scope, String title, N5ResetCounts counts) {
      final selected = _scope == scope;
      return Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Material(
          color: selected ? colors.primaryContainer : colors.surface,
          shape: RoundedRectangleBorder(
            side: BorderSide(
              color: selected ? colors.primary : colors.outlineVariant,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: ValueKey('n5-reset-${scope.name}'),
            onTap: () => setState(() => _scope = scope),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 12, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Radio<N5ResetScope>(
                    value: scope,
                    activeColor: colors.primary,
                    visualDensity: VisualDensity.compact,
                  ),
                  const SizedBox(width: 2),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              color: colors.onSurface,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l.n5ResetCounts(counts.cards, counts.known),
                            key: ValueKey('n5-reset-${scope.name}-counts'),
                            style: TextStyle(
                              color: colors.onSurfaceVariant,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return AlertDialog(
      key: const ValueKey('n5-reset-dialog'),
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      contentPadding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
      actionsPadding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      title: Text(
        l.n5ResetTitle,
        style: TextStyle(
          color: colors.onSurface,
          fontSize: 19,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: SingleChildScrollView(
        child: RadioGroup<N5ResetScope>(
          groupValue: _scope,
          onChanged: (s) => setState(() => _scope = s ?? _scope),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l.n5ResetBody,
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 4),
              if (widget.topicLabel case final topic?)
                option(
                  N5ResetScope.topic,
                  l.n5ResetTopic(topic),
                  widget.topicCounts!,
                ),
              option(N5ResetScope.all, l.n5ResetAll, widget.allCounts),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          key: const ValueKey('n5-reset-cancel'),
          onPressed: () => Navigator.of(context).pop(),
          style: TextButton.styleFrom(foregroundColor: colors.primary),
          child: Text(
            l.n5ResetCancel,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        FilledButton.icon(
          key: const ValueKey('n5-reset-confirm'),
          onPressed: () => Navigator.of(context).pop(_scope),
          style: FilledButton.styleFrom(
            backgroundColor: colors.error,
            foregroundColor: colors.onError,
            minimumSize: const Size(0, 44),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          icon: const Icon(LucideIcons.rotateCcw, size: 18),
          label: Text(
            l.n5ResetConfirm,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
