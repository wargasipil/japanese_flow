import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../mirip/mirip_sheet.dart';

/// The writing sheet's Mirip tab label: "Mirip" with a small count of the
/// other letters its cards show (hidden at 0).
class N5LetterMiripLabel extends StatelessWidget {
  const N5LetterMiripLabel({super.key, required this.letter});

  final String letter;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final count = miripSheetOthers(letter, miripSheetEntries(letter)).length;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        Flexible(child: Text(l.kanaMirip, overflow: TextOverflow.ellipsis)),
        if (count > 0)
          Semantics(
            label: l.miripSheetCount(count),
            excludeSemantics: true,
            child: Container(
              key: const ValueKey('letter-mirip-count'),
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                // Seen on the selected (brand-subtle) segment too.
                color: colors.primary.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  color: colors.primary,
                  fontSize: 11,
                  height: 16 / 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
