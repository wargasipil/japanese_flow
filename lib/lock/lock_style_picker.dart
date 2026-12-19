import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'lock_card.dart';
import 'lock_style.dart';

/// The four card styles as small previews; the chosen one has a brand ring.
/// Each preview is the real [LockCard], only smaller.
class LockStylePicker extends StatelessWidget {
  const LockStylePicker({
    super.key,
    required this.sample,
    required this.style,
    required this.onChanged,
  });

  final LockCardData? sample;
  final LockStyle style;
  final ValueChanged<LockStyle> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final sample = this.sample;
    return Row(
      spacing: 8,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final s in LockStyle.values)
          Expanded(
            child: Semantics(
              button: true,
              selected: s == style,
              label: s.label(l),
              child: GestureDetector(
                key: ValueKey('lock-style-${s.name}'),
                onTap: () => onChanged(s),
                child: Column(
                  spacing: 6,
                  children: [
                    AspectRatio(
                      aspectRatio: 9 / 19.5,
                      child: DecoratedBox(
                        position: DecorationPosition.foreground,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: s == style
                                ? colors.primary
                                : colors.outlineVariant,
                            width: s == style ? 2 : 1,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: sample == null
                              ? const SizedBox.expand()
                              : ExcludeSemantics(
                                  child: LockCard(data: sample, style: s),
                                ),
                        ),
                      ),
                    ),
                    Text(
                      s.label(l),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: TextStyle(
                        color: s == style
                            ? colors.primary
                            : colors.onSurfaceVariant,
                        fontSize: 11,
                        fontWeight: s == style
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
