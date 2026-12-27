import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// The deck page's top card: "312 / 690 hafal", a bar, and how many cards
/// wait today.
class N5ProgressCard extends StatelessWidget {
  const N5ProgressCard({
    super.key,
    required this.known,
    required this.total,
    required this.waiting,
    this.action,
  });

  final int known;
  final int total;
  final int waiting;

  /// The "⋯" menu at the top right (`N5ProgressMenu`).
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Card(
      key: const ValueKey('n5-progress'),
      child: Stack(
        children: [
          _body(l, colors),
          // Over the padding, so the card keeps its height.
          if (action case final action?)
            Positioned(top: 6, right: 6, child: action),
        ],
      ),
    );
  }

  Widget _body(AppLocalizations l, ColorScheme colors) => Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: '$known',
                style: TextStyle(
                  color: colors.onSurface,
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                ),
              ),
              TextSpan(
                text: ' ${l.n5ProgressOf(total)}',
                style: TextStyle(color: colors.onSurfaceVariant, fontSize: 15),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: total == 0 ? 0 : known / total,
            minHeight: 6,
            color: colors.primary,
            backgroundColor: colors.primaryContainer,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          waiting == 0 ? l.n5WaitingNone : l.n5Waiting(waiting),
          style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
        ),
      ],
    ),
  );
}
