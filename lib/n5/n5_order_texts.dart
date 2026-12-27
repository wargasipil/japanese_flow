import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'n5_progress.dart';

/// The order choices as the sheet lists them: Acak semua (the default)
/// first, then Ulangan dulu, kata baru acak, then Urutan daftar.
const n5OrderChoices = [
  N5Order.shuffle,
  N5Order.reviewsFirst,
  N5Order.notYetFirst,
];

/// The order new learners get (marked "Bawaan" in the sheet).
const n5OrderDefault = N5Order.shuffle;

/// The texts and icon of an [N5Order].
extension N5OrderTexts on N5Order {
  String label(AppLocalizations l) => switch (this) {
    N5Order.shuffle => l.n5OrderShuffle,
    N5Order.reviewsFirst => l.n5OrderReviewsFirst,
    N5Order.notYetFirst => l.n5OrderNotYetFirst,
  };

  String hint(AppLocalizations l) => switch (this) {
    N5Order.shuffle => l.n5OrderShuffleHint,
    N5Order.reviewsFirst => l.n5OrderReviewsFirstHint,
    N5Order.notYetFirst => l.n5OrderNotYetFirstHint,
  };

  IconData get icon => switch (this) {
    N5Order.shuffle => LucideIcons.shuffle,
    N5Order.reviewsFirst => LucideIcons.listStart,
    N5Order.notYetFirst => LucideIcons.listOrdered,
  };
}
