import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The short message after a reset: a check and the text ("Progres
/// Makanan & minuman diatur ulang (31 kartu)"), floating above the page's
/// Mulai belajar footer.
SnackBar n5ResetSnackBar(BuildContext context, String text) {
  final colors = Theme.of(context).colorScheme;
  return SnackBar(
    key: const ValueKey('n5-reset-done'),
    behavior: SnackBarBehavior.floating,
    // Clear of the fixed footer (48 dp button + 2 x 12 dp padding).
    margin: const EdgeInsets.fromLTRB(16, 0, 16, 84),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    content: Row(
      children: [
        Icon(LucideIcons.check, size: 18, color: colors.onInverseSurface),
        const SizedBox(width: 10),
        Expanded(child: Text(text)),
      ],
    ),
  );
}
