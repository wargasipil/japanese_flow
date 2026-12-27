import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'jlpt_level.dart';
import 'n5_progress.dart';
import 'n5_word.dart';

/// What the front of a card shows in "Jepang -> Arti": the kana (San's
/// default) or the word with its kanji. A word normally written in kana
/// shows kana either way.
enum N5Front { kana, kanji }

/// Which side asks: the Japanese (default) or the meaning.
enum N5Direction { toMeaning, toJapanese }

/// The flashcard pages' choices, kept across restarts in the app's
/// shared_preferences (`n5_*` keys; one object for every level).
class N5Settings extends ChangeNotifier {
  N5Settings(this._prefs);

  static const frontKey = 'n5_front';
  static const directionKey = 'n5_direction';
  static const orderKey = 'n5_order';
  static const topicKey = 'n5_topic';
  static const seenKey = 'n5_seen';

  final SharedPreferences _prefs;

  N5Front get front =>
      N5Front.values.asNameMap()[_prefs.getString(frontKey)] ?? N5Front.kana;
  N5Direction get direction =>
      N5Direction.values.asNameMap()[_prefs.getString(directionKey)] ??
      N5Direction.toMeaning;

  /// Acak semua for anyone who never chose. A saved "notYetFirst" (the
  /// old Belum dulu) is Urutan daftar, a saved "shuffle" (Acak) stays
  /// Acak semua: the stored names never change.
  N5Order get order =>
      N5Order.values.asNameMap()[_prefs.getString(orderKey)] ?? N5Order.shuffle;

  /// The chosen N5 topic; null is Semua (all).
  N5Topic? get topic => topicOf(JlptLevel.n5);

  /// Whether an N5 session was ever started: the menu's "Baru" badge goes
  /// then.
  bool get seen => seenOf(JlptLevel.n5);

  /// A level's chosen topic (each level has its own; N5 keeps `n5_topic`).
  /// A topic that is not one of today's names (1.1's "kegiatan") is Semua.
  N5Topic? topicOf(JlptLevel level) =>
      N5Topic.values.asNameMap()[_prefs.getString(_topicKey(level))];

  /// Whether a session of [level] was ever started.
  bool seenOf(JlptLevel level) => _prefs.getBool(_seenKey(level)) ?? false;

  set front(N5Front value) => _set(frontKey, value.name);
  set direction(N5Direction value) => _set(directionKey, value.name);
  set order(N5Order value) => _set(orderKey, value.name);
  set topic(N5Topic? value) => setTopic(JlptLevel.n5, value);

  void setTopic(JlptLevel level, N5Topic? value) => value == null
      ? _remove(_topicKey(level))
      : _set(_topicKey(level), value.name);

  void markSeen() => markSeenOf(JlptLevel.n5);

  void markSeenOf(JlptLevel level) {
    if (seenOf(level)) return;
    _prefs.setBool(_seenKey(level), true);
    notifyListeners();
  }

  // Tulisan, Arah and Urutan are shared by every level; the topic and the
  // "Baru" badge are per level (`n4_topic`, `n4_seen`...).
  static String _topicKey(JlptLevel level) =>
      level == JlptLevel.n5 ? topicKey : '${level.name}_topic';
  static String _seenKey(JlptLevel level) =>
      level == JlptLevel.n5 ? seenKey : '${level.name}_seen';

  void _set(String key, String value) {
    _prefs.setString(key, value);
    notifyListeners();
  }

  void _remove(String key) {
    _prefs.remove(key);
    notifyListeners();
  }
}
