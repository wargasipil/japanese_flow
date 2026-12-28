import 'dart:convert';
import 'dart:math';

import 'n5_word.dart';

/// Days until the next review after each Hafal in a row: the 1st Hafal
/// brings a card back after 1 day, the 2nd after 3, ... then every 60 days.
const n5Intervals = [1, 3, 7, 14, 30, 60];

/// The most cards in one session.
const n5SessionSize = 20;

/// How many cards later a Belum card comes back in the session.
const n5RequeueGap = 3;

/// The day number of [time] in its own time zone (local midnight to
/// midnight), so "today" changes at the learner's midnight.
int n5Day(DateTime time) =>
    DateTime.utc(time.year, time.month, time.day).millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;

/// What the learner answered last for one word.
class N5CardState {
  const N5CardState({required this.step, required this.due});

  /// Hafal answers in a row (0 = the last answer was Belum).
  final int step;

  /// The day it should be seen again ([n5Day]).
  final int due;

  /// Whether the last answer was Hafal.
  bool get known => step > 0;
}

/// The order of a session (the deck page's Urutan row). The names are the
/// stored values (`n5_order`): keep them stable.
/// - [shuffle] Acak semua (the default): due, Belum and random new words,
///   the whole session shuffled.
/// - [reviewsFirst] Ulangan dulu, kata baru acak: due (oldest first) and
///   Belum cards in their order, then new words at random.
/// - [notYetFirst] Urutan daftar: due and Belum cards, then new words in
///   list (kana) order.
enum N5Order { notYetFirst, shuffle, reviewsFirst }

/// Spaced repetition for the N5 deck: Hafal pushes a card to 1, 3, 7, 14,
/// 30, 60 days later; Belum resets it, and it waits for today. Saved as one
/// JSON object (`toJson`).
class N5Progress {
  N5Progress([Map<String, N5CardState>? cards]) : _cards = {...?cards};

  factory N5Progress.fromJson(String json) {
    final map = jsonDecode(json) as Map<String, dynamic>;
    final cards = map['cards'] as Map<String, dynamic>? ?? const {};
    return N5Progress({
      for (final MapEntry(:key, :value) in cards.entries)
        key: N5CardState(step: (value as List)[0] as int, due: value[1] as int),
    })..savedSession = map['session'] as Map<String, dynamic>?;
  }

  final Map<String, N5CardState> _cards;

  /// The level's unfinished session ([N5Session.toJson]), saved in the same
  /// file as the answers so both are written together (1.4.1, resume).
  /// Older versions ignore the key.
  Map<String, dynamic>? savedSession;

  String toJson() => jsonEncode({
    'v': 1,
    'cards': {
      for (final MapEntry(:key, :value) in _cards.entries)
        key: [value.step, value.due],
    },
    'session': ?savedSession,
  });

  N5CardState? of(N5Word word) => _cards[word.key];

  /// The days until [word] comes back after a Hafal now.
  int nextInterval(N5Word word) =>
      n5Intervals[min(of(word)?.step ?? 0, n5Intervals.length - 1)];

  /// Records an answer on [today] ([n5Day]).
  void answer(N5Word word, {required bool known, required int today}) {
    if (known) {
      final step = min((of(word)?.step ?? 0) + 1, n5Intervals.length);
      _cards[word.key] = N5CardState(
        step: step,
        due: today + n5Intervals[step - 1],
      );
    } else {
      _cards[word.key] = N5CardState(step: 0, due: today);
    }
  }

  /// Forgets [words]: they are new again (Belum, no review day, step 0).
  void reset(Iterable<N5Word> words) {
    for (final w in words) {
      _cards.remove(w.key);
    }
  }

  /// Forgets every saved card, also keys of words no longer in the deck.
  void resetAll() => _cards.clear();

  /// Whether nothing is saved.
  bool get isEmpty => _cards.isEmpty;

  /// Words whose last answer was Hafal.
  int knownCount(Iterable<N5Word> words) =>
      words.where((w) => of(w)?.known ?? false).length;

  /// Hafal words whose review day has come.
  List<N5Word> due(Iterable<N5Word> words, int today) {
    final list = [
      for (final w in words)
        if (of(w) case final s? when s.known && s.due <= today) w,
    ];
    list.sort((a, b) => of(a)!.due.compareTo(of(b)!.due));
    return list;
  }

  /// Words whose last answer was Belum.
  List<N5Word> notYet(Iterable<N5Word> words) => [
    for (final w in words)
      if (of(w) case final s? when !s.known) w,
  ];

  /// Words never answered, in list order.
  List<N5Word> fresh(Iterable<N5Word> words) => [
    for (final w in words)
      if (of(w) == null) w,
  ];

  /// The cards waiting today: due reviews and Belum cards.
  int waiting(Iterable<N5Word> words, int today) =>
      due(words, today).length + notYet(words).length;

  /// A session of up to [n5SessionSize] cards: due reviews first (oldest
  /// first), then Belum cards, then new words. [N5Order.notYetFirst] keeps
  /// the new words in list order, [N5Order.reviewsFirst] takes them at
  /// random, [N5Order.shuffle] takes them at random and shuffles the whole
  /// session.
  List<N5Word> session(
    List<N5Word> words, {
    required int today,
    N5Order order = N5Order.notYetFirst,
    Random? random,
  }) {
    final rnd = random ?? Random();
    final fresh = this.fresh(words);
    if (order != N5Order.notYetFirst) fresh.shuffle(rnd);
    final picked = [
      ...due(words, today),
      ...notYet(words),
      ...fresh,
    ].take(n5SessionSize).toList();
    if (order == N5Order.shuffle) picked.shuffle(rnd);
    return picked;
  }
}

/// One study session: the queue of cards, Belum cards come back
/// [n5RequeueGap] cards later. [topic] and [order] are what it was built
/// for: a session left open is dropped when either changes.
class N5Session {
  N5Session(List<N5Word> cards, {this.topic, this.order}) : _queue = [...cards];

  /// A session left open, as [toJson] saved it. Words no longer in the deck
  /// ([byKey]) are dropped silently; the result may be [done].
  factory N5Session.fromJson(
    Map<String, dynamic> json,
    Map<String, N5Word> byKey,
  ) {
    final topic = json['topic'] as String?;
    final session = N5Session(
      [for (final key in json['queue'] as List) ?byKey[key]],
      topic: topic == null ? null : N5Topic.values.asNameMap()[topic],
      order: N5Order.values.asNameMap()[json['order']],
    );
    session._answered = json['answered'] as int? ?? 0;
    session._known.addAll([for (final k in json['known'] as List) k as String]);
    session._notYet.addAll([
      for (final k in json['notYet'] as List) k as String,
    ]);
    // A saved topic name the app no longer has: the session can't match.
    if (topic != null && session.topic == null) session._queue.clear();
    return session;
  }

  final N5Topic? topic;
  final N5Order? order;

  final List<N5Word> _queue;
  int _answered = 0;
  final Set<String> _known = {};
  final Set<String> _notYet = {};

  /// The open session for the level's file: the queue in order (the
  /// current card first), the answers given and which words were Hafal /
  /// Belum.
  Map<String, Object?> toJson() => {
    'topic': topic?.name,
    'order': order?.name,
    'queue': [for (final w in _queue) w.key],
    'answered': _answered,
    'known': [..._known],
    'notYet': [..._notYet],
  };

  N5Word? get current => _queue.isEmpty ? null : _queue.first;
  bool get done => _queue.isEmpty;

  /// Answers given so far, and the answers still to give (a Belum card
  /// counts again).
  int get answered => _answered;
  int get total => _answered + _queue.length;

  /// Different words answered Hafal / Belum (at least once) this session.
  int get knownCount => _known.length;
  int get notYetCount => _notYet.length;

  void answer({required bool known}) {
    final word = _queue.removeAt(0);
    _answered++;
    if (known) {
      _known.add(word.key);
    } else {
      _notYet.add(word.key);
      _queue.insert(min(n5RequeueGap - 1, _queue.length), word);
    }
  }
}
