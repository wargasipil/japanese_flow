import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'n5_order_option.dart';
import 'n5_order_texts.dart';
import 'n5_progress.dart';
import 'n5_settings.dart';

/// Opens "Urutan kartu": the three orders as radio cards. A tap saves the
/// order (used from the next session) and closes the sheet.
Future<void> showN5OrderSheet(
  BuildContext context, {
  required N5Settings settings,
}) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (_) => N5OrderSheet(settings: settings),
);

class N5OrderSheet extends StatelessWidget {
  const N5OrderSheet({super.key, required this.settings});

  final N5Settings settings;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    void pick(N5Order? order) {
      if (order != null) settings.order = order;
      Navigator.of(context).pop();
    }

    return SafeArea(
      child: SingleChildScrollView(
        key: const ValueKey('n5-order-sheet'),
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: RadioGroup<N5Order>(
          groupValue: settings.order,
          onChanged: pick,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l.n5OrderSheetTitle,
                style: TextStyle(
                  color: colors.onSurface,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l.n5OrderSheetSubtitle,
                style: TextStyle(color: colors.onSurfaceVariant, fontSize: 14),
              ),
              const SizedBox(height: 6),
              for (final order in n5OrderChoices)
                N5OrderOption(
                  order: order,
                  selected: order == settings.order,
                  isDefault: order == n5OrderDefault,
                  onTap: () => pick(order),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
