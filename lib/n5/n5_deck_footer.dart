import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'n5_progress.dart';
import 'n5_settings.dart';

const _ja = Locale('ja');

/// The deck page's fixed footer (mockup jf_resume_1): Mulai belajar, or,
/// when the level has an unfinished session, a muted line "Sesi belum
/// selesai: kartu 7 dari 20 · ことば", the solid "Lanjutkan · 7/20" and the
/// link "Mulai sesi baru" under it.
class N5DeckFooter extends StatelessWidget {
  const N5DeckFooter({
    super.key,
    required this.open,
    required this.settings,
    required this.onStart,
    required this.onNew,
  });

  /// The level's unfinished session, or null.
  final N5Session? open;
  final N5Settings settings;

  /// Mulai belajar / Lanjutkan; null when there is nothing to study.
  final VoidCallback? onStart;

  /// Mulai sesi baru.
  final VoidCallback onNew;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final open = this.open;
    final at = open == null ? 0 : open.answered + 1;
    final total = open?.total ?? 0;
    return DecoratedBox(
      // A top border: the chips scroll under it and read as scrolled
      // away, not hidden behind the button.
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border(top: BorderSide(color: colors.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, open == null ? 12 : 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (open != null) ...[
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: l.n5ResumeLine(at, total)),
                      const TextSpan(text: ' · '),
                      TextSpan(text: _word(context, open), locale: _ja),
                    ],
                  ),
                  key: const ValueKey('n5-resume-line'),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 10),
              ],
              FilledButton.icon(
                key: const ValueKey('n5-start'),
                onPressed: onStart,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                icon: const Icon(LucideIcons.play, size: 18),
                label: Text(
                  open == null ? l.n5Start : l.n5Resume(at, total),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              if (open != null)
                Center(
                  child: TextButton.icon(
                    key: const ValueKey('n5-new-session'),
                    onPressed: onNew,
                    style: TextButton.styleFrom(
                      foregroundColor: colors.onSurfaceVariant,
                    ),
                    icon: const Icon(LucideIcons.rotateCcw, size: 16),
                    label: Text(
                      l.n5NewSession,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// The current card as its front asks it: the kana or the word in
  /// Jepang -> Arti, the meaning in Arti -> Jepang.
  String _word(BuildContext context, N5Session open) {
    final word = open.current!;
    if (settings.direction == N5Direction.toJapanese) {
      return word.meaning(Localizations.localeOf(context).languageCode);
    }
    return settings.front == N5Front.kanji ? word.word : word.kana;
  }
}
