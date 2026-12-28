import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../section_heading.dart';
import 'n5_controller.dart';
import 'n5_deck_footer.dart';
import 'n5_options_card.dart';
import 'n5_progress_card.dart';
import 'n5_progress_menu.dart';
import 'n5_reset_dialog.dart';
import 'n5_reset_snack_bar.dart';
import 'n5_study_page.dart';
import 'n5_topic_chips.dart';
import 'n5_word.dart';

/// Menu > Kosakata > N5 (N4, N3) Flashcard, one page per level: progress,
/// the card choices (Tulisan, Arah, Urutan), the level's topics, and Mulai
/// belajar (after the approved mockup jf_n5_flashcard_1), or Lanjutkan when
/// the level has an unfinished session (jf_resume_1).
class N5Page extends StatefulWidget {
  const N5Page({super.key, required this.controller});

  final N5Controller controller;

  @override
  State<N5Page> createState() => _N5PageState();
}

class _N5PageState extends State<N5Page> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    widget.controller.load(DefaultAssetBundle.of(context));
  }

  /// Mulai belajar, or Lanjutkan: the open session on the exact card it
  /// was left at, front side up.
  Future<void> _start() async {
    final c = widget.controller;
    c.markSeen();
    // Made before the route: its builder may run again.
    final session = c.openSession ?? c.newSession();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => N5StudyPage(controller: c, session: session),
      ),
    );
  }

  /// Mulai sesi baru: drops the open session and starts a new set.
  Future<void> _startNew() async {
    final c = widget.controller;
    c.dropSession();
    if (c.progress!.session(c.topicWords, today: c.today).isEmpty) return;
    await _start();
  }

  /// ⋯ > Atur ulang progres…: asks topic or all, resets, says so.
  Future<void> _reset() async {
    final c = widget.controller;
    final l = AppLocalizations.of(context);
    final topic = c.topic;
    final progress = c.progress!;
    N5ResetCounts counts(List<N5Word> words) =>
        (cards: words.length, known: progress.knownCount(words));
    final scope = await showN5ResetDialog(
      context,
      topicLabel: topic?.label(l),
      topicCounts: topic == null ? null : counts(c.deck!.of(topic)),
      allCounts: counts(c.deck!.words),
    );
    if (scope == null || !mounted) return;
    final resetTopic = scope == N5ResetScope.topic ? topic : null;
    final cards = await c.resetProgress(resetTopic);
    if (!mounted) return;
    final l2 = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    messenger.showSnackBar(
      n5ResetSnackBar(
        context,
        l2.n5ResetDone(resetTopic?.label(l2) ?? l2.n5ResetScopeAll, cards),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final c = widget.controller;
        // No spinner: the page sits in the shell's stack from the start.
        if (!c.ready) return const SizedBox.expand();
        final words = c.topicWords;
        final progress = c.progress!;
        final open = c.openSession;
        final canStudy =
            open != null || progress.session(words, today: c.today).isNotEmpty;
        return Column(
          children: [
            Expanded(
              // Not lazy: the page is short, and every part stays built.
              child: SingleChildScrollView(
                key: const ValueKey('n5-page'),
                // Room under the last chip row, so it never ends at the bar.
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    N5ProgressCard(
                      known: progress.knownCount(c.deck!.words),
                      total: c.deck!.words.length,
                      waiting: progress.waiting(c.deck!.words, c.today),
                      action: N5ProgressMenu(onReset: _reset),
                    ),
                    const SizedBox(height: 8),
                    SectionHeading(
                      l.n5SectionCards,
                      padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
                    ),
                    N5OptionsCard(settings: c.settings),
                    SectionHeading(
                      l.n5Topics,
                      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
                    ),
                    N5TopicChips(
                      counts: c.deck!.counts,
                      total: c.deck!.words.length,
                      selected: c.topic,
                      onSelected: (topic) => c.topic = topic,
                    ),
                    if (!canStudy) ...[
                      const SizedBox(height: 16),
                      Text(
                        l.n5NothingToday,
                        key: const ValueKey('n5-nothing-today'),
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            // A fixed footer: Mulai belajar, or Lanjutkan + Mulai sesi baru.
            N5DeckFooter(
              open: open,
              settings: c.settings,
              onStart: canStudy ? _start : null,
              onNew: _startNew,
            ),
          ],
        );
      },
    );
  }
}
