import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'n5_deck.dart';
import 'n5_progress.dart';
import 'n5_settings.dart';
import 'n5_store.dart';
import 'n5_voice.dart';
import 'n5_word.dart';

/// What the N5 deck needs from outside; tests and previews pass their own.
class N5Services {
  N5Services({N5Store? store, N5Voice? voice, this.clock, this.random})
    : store = store ?? defaultN5Store(),
      voice = voice ?? TtsVoice();

  final N5Store store;
  final N5Voice voice;

  /// "Now"; null is the real clock.
  final DateTime Function()? clock;
  final Random? random;
}

/// The N5 deck's state: the words, the saved progress and the page's
/// choices. Kept by the app's home, so it lives as long as the app.
class N5Controller extends ChangeNotifier {
  N5Controller({required this.settings, N5Services? services})
    : services = services ?? N5Services() {
    settings.addListener(notifyListeners);
  }

  final N5Settings settings;
  final N5Services services;

  N5Deck? _deck;
  N5Progress? _progress;
  Future<void>? _loading;
  Future<void> _saving = Future.value();

  N5Deck? get deck => _deck;
  N5Progress? get progress => _progress;
  bool get ready => _deck != null && _progress != null;
  N5Voice get voice => services.voice;

  int get today => n5Day((services.clock ?? DateTime.now)());

  /// Loads the deck and the saved progress once. A broken or missing
  /// progress file starts empty rather than failing.
  Future<void> load(AssetBundle bundle) => _loading ??= () async {
    _deck = await N5Deck.load(bundle);
    try {
      final json = await services.store.load();
      _progress = json == null ? N5Progress() : N5Progress.fromJson(json);
    } catch (error) {
      debugPrint('N5 progress not loaded: $error');
      _progress = N5Progress();
    }
    notifyListeners();
  }();

  /// The words of the chosen topic.
  List<N5Word> get topicWords => _deck?.of(settings.topic) ?? const [];

  /// A new session for the chosen topic and order.
  N5Session newSession() => N5Session(
    _progress!.session(
      topicWords,
      today: today,
      order: settings.order,
      random: services.random,
    ),
  );

  /// Records an answer and saves (one write after another).
  void answer(N5Word word, {required bool known}) {
    _progress!.answer(word, known: known, today: today);
    _save();
    notifyListeners();
  }

  /// Atur ulang progres: the words of [topic] (null = every card) lose
  /// their saved state and are new again; the page's choices stay. The
  /// change is made in the one progress object every page and session
  /// writes through, and its save is queued after any earlier answer, so
  /// an open session can't bring the old state back. Returns how many
  /// cards the reset covered.
  Future<int> resetProgress(N5Topic? topic) {
    final words = _deck!.of(topic);
    if (topic == null) {
      _progress!.resetAll();
    } else {
      _progress!.reset(words);
    }
    final saved = _save();
    notifyListeners();
    return saved.then((_) => words.length);
  }

  /// Queues a save of the current progress (the store writes atomically).
  Future<void> _save() {
    final json = _progress!.toJson();
    return _saving = _saving.then((_) => services.store.save(json)).catchError((
      Object error,
    ) {
      debugPrint('N5 progress not saved: $error');
    });
  }

  @override
  void dispose() {
    settings.removeListener(notifyListeners);
    super.dispose();
  }
}
