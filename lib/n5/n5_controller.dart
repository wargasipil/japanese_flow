import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'jlpt_level.dart';
import 'n5_deck.dart';
import 'n5_progress.dart';
import 'n5_settings.dart';
import 'n5_store.dart';
import 'n5_voice.dart';
import 'n5_word.dart';

/// What the flashcard decks need from outside; tests and previews pass
/// their own. [store] is N5's progress; [stores] can set another level's
/// (each level has its own file, `JlptLevel.progressFile`).
class N5Services {
  N5Services({
    N5Store? store,
    Map<JlptLevel, N5Store>? stores,
    N5Voice? voice,
    this.clock,
    this.random,
  }) : store = store ?? stores?[JlptLevel.n5] ?? defaultN5Store(),
       _stores = {...?stores},
       voice = voice ?? TtsVoice();

  final N5Store store;
  final Map<JlptLevel, N5Store> _stores;
  final N5Voice voice;

  /// "Now"; null is the real clock.
  final DateTime Function()? clock;
  final Random? random;

  /// The progress store of [level].
  N5Store storeFor(JlptLevel level) =>
      level == JlptLevel.n5 ? store : _stores[level] ??= defaultN5Store(level);
}

/// One level's deck state: the words, the saved progress and the page's
/// choices. Kept by the app's home (one per level in the menu), so it
/// lives as long as the app.
class N5Controller extends ChangeNotifier {
  N5Controller({
    required this.settings,
    N5Services? services,
    this.level = JlptLevel.n5,
  }) : services = services ?? N5Services() {
    settings.addListener(_settingsChanged);
  }

  final N5Settings settings;
  final N5Services services;
  final JlptLevel level;

  N5Deck? _deck;
  N5Progress? _progress;
  N5Session? _open;
  Future<void>? _loading;
  Future<void> _saving = Future.value();

  N5Deck? get deck => _deck;
  N5Progress? get progress => _progress;
  bool get ready => _deck != null && _progress != null;
  N5Voice get voice => services.voice;

  /// This level's unfinished session (Lanjutkan), or null. It is saved
  /// with the progress, so it survives closing the app.
  N5Session? get openSession => _open;
  N5Store get _store => services.storeFor(level);

  int get today => n5Day((services.clock ?? DateTime.now)());

  /// Loads the deck and the saved progress once. A broken or missing
  /// progress file starts empty rather than failing.
  Future<void> load(AssetBundle bundle) => _loading ??= () async {
    _deck = await N5Deck.load(bundle, level);
    try {
      final json = await _store.load();
      _progress = json == null ? N5Progress() : N5Progress.fromJson(json);
    } catch (error) {
      debugPrint('${level.name} progress not loaded: $error');
      _progress = N5Progress();
    }
    _open = _restore();
    notifyListeners();
  }();

  /// The saved open session, unless it is finished, empty after a deck
  /// update, or was built for another topic or Urutan.
  N5Session? _restore() {
    final json = _progress!.savedSession;
    if (json == null) return null;
    N5Session? session;
    try {
      session = N5Session.fromJson(json, _deck!.byKey);
    } catch (error) {
      debugPrint('${level.name} session not restored: $error');
    }
    if (session == null || session.done || !_fits(session)) {
      _progress!.savedSession = null;
      return null;
    }
    return session;
  }

  /// Whether [session] was built for the current topic and Urutan.
  bool _fits(N5Session session) =>
      session.topic == topic && session.order == settings.order;

  /// A topic or Urutan change ends the open session.
  void _settingsChanged() {
    if (_open case final open? when !_fits(open)) {
      _open = null;
      _progress?.savedSession = null;
      _save();
    }
    notifyListeners();
  }

  /// Mulai sesi baru: forgets the open session (its answers stay saved).
  void dropSession() {
    if (_open == null) return;
    _open = null;
    _progress!.savedSession = null;
    _save();
    notifyListeners();
  }

  /// This level's chosen topic; null is Semua. A saved topic the deck no
  /// longer has (1.1's "kegiatan") counts as Semua.
  N5Topic? get topic {
    final t = settings.topicOf(level);
    return t != null && (_deck?.topics.contains(t) ?? true) ? t : null;
  }

  set topic(N5Topic? value) => settings.setTopic(level, value);

  /// Whether a session of this level was ever started (the "Baru" badge).
  bool get seen => settings.seenOf(level);
  void markSeen() => settings.markSeenOf(level);

  /// The words of the chosen topic.
  List<N5Word> get topicWords => _deck?.of(topic) ?? const [];

  /// A new session for the chosen topic and order. It becomes the level's
  /// open session (saved) until it is finished or dropped.
  N5Session newSession() {
    final session = N5Session(
      _progress!.session(
        topicWords,
        today: today,
        order: settings.order,
        random: services.random,
      ),
      topic: topic,
      order: settings.order,
    );
    _open = session.done ? null : session;
    _progress!.savedSession = _open?.toJson();
    _save();
    notifyListeners();
    return session;
  }

  /// Records an answer and saves (one write after another). With
  /// [session], the session moves on too and is saved with the answer; a
  /// finished open session is cleared.
  void answer(N5Word word, {required bool known, N5Session? session}) {
    _progress!.answer(word, known: known, today: today);
    if (session != null) {
      session.answer(known: known);
      if (identical(session, _open) && session.done) _open = null;
      _progress!.savedSession = _open?.toJson();
    }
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
    // A reset starts the level's session afresh too.
    _open = null;
    _progress!.savedSession = null;
    final saved = _save();
    notifyListeners();
    return saved.then((_) => words.length);
  }

  /// Queues a save of the current progress (the store writes atomically).
  Future<void> _save() {
    final json = _progress!.toJson();
    return _saving = _saving.then((_) => _store.save(json)).catchError((
      Object error,
    ) {
      debugPrint('${level.name} progress not saved: $error');
    });
  }

  @override
  void dispose() {
    settings.removeListener(_settingsChanged);
    super.dispose();
  }
}
