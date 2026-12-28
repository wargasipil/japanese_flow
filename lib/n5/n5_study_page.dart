import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'n5_answer_bar.dart';
import 'n5_card_back.dart';
import 'n5_card_front.dart';
import 'n5_controller.dart';
import 'n5_done_view.dart';
import 'n5_letter_sheet.dart';
import 'n5_progress.dart';
import 'n5_voice_sheet.dart';
import 'n5_word.dart';

/// A study session (mockup jf_n5_flashcard_1, screens 3-5): the topic and
/// "8 / 24" on top, a progress bar, the card, and Balik kartu or Belum /
/// Hafal below.
class N5StudyPage extends StatefulWidget {
  const N5StudyPage({
    super.key,
    required this.controller,
    required this.session,
    this.flipped = false,
  });

  final N5Controller controller;
  final N5Session session;

  /// Starts on the back (previews).
  final bool flipped;

  @override
  State<N5StudyPage> createState() => _N5StudyPageState();
}

class _N5StudyPageState extends State<N5StudyPage> {
  late N5Session _session = widget.session;
  late bool _flipped = widget.flipped;

  N5Controller get _c => widget.controller;

  void _answer({required bool known}) {
    final word = _session.current!;
    _c.answer(word, known: known, session: _session);
    setState(() => _flipped = false);
  }

  Future<void> _speak(N5Word word) => _say(word.kana);

  /// The example sentence, read in one go (①② parts too).
  Future<void> _speakExample(N5Word word) =>
      _say(word.example!.replaceAll('\n', ' '));

  Future<void> _say(String text) async {
    if (!await _c.voice.speak(text) && mounted) {
      await showVoiceSheet(context);
    }
  }

  void _again() {
    final session = _c.newSession();
    setState(() {
      _session = session;
      _flipped = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final s = _session;
    final word = s.current;
    final settings = _c.settings;
    final title = _c.topic?.label(l) ?? l.n5TopicAll;
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          if (word != null)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text(
                '${s.answered + 1} / ${s.total}',
                key: const ValueKey('n5-count'),
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(
            value: s.total == 0 ? 1 : s.answered / s.total,
            minHeight: 4,
            color: colors.primary,
            backgroundColor: colors.primaryContainer,
          ),
        ),
      ),
      body: SafeArea(
        child: word == null
            ? N5DoneView(
                known: s.knownCount,
                notYet: s.notYetCount,
                onBack: () => Navigator.pop(context),
                onAgain:
                    _c.progress!.session(_c.topicWords, today: _c.today).isEmpty
                    ? null
                    : _again,
              )
            : Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Column(
                  children: [
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: _flipped
                            ? N5CardBack(
                                key: ValueKey('back-${word.key}'),
                                word: word,
                                onSpeak: () => _speak(word),
                                onSpeakExample: () => _speakExample(word),
                                onLetter: (letter) => showLetterSheet(
                                  context,
                                  word: word,
                                  letter: letter,
                                ),
                              )
                            : N5CardFront(
                                key: ValueKey(
                                  'front-${word.key}-${s.answered}',
                                ),
                                word: word,
                                front: settings.front,
                                direction: settings.direction,
                                onSpeak: () => _speak(word),
                                onFlip: () => setState(() => _flipped = true),
                              ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (_flipped)
                      N5AnswerBar(
                        days: _c.progress!.nextInterval(word),
                        onAnswer: _answer,
                      )
                    else
                      FilledButton(
                        key: const ValueKey('n5-flip'),
                        onPressed: () => setState(() => _flipped = true),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          l.n5Flip,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}
