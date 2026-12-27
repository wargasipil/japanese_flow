import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'n5_progress.dart';
import 'n5_word.dart';

/// What the front of a card shows in "Jepang -> Arti": the kana (San's
/// default) or the word with its kanji. A word normally written in kana
/// shows kana either way.
enum N5Front { kana, kanji }

/// Which side asks: the Japanese (default) or the meaning.
enum N5Direction { toMeaning, toJapanese }

/// The N5 deck page's choices, kept across restarts in the app's
/// shared_preferences (`n5_*` keys).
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

  /// The chosen topic; null is Semua (all).
  N5Topic? get topic => N5Topic.values.asNameMap()[_prefs.getString(topicKey)];

  /// Whether a session was ever started: the menu's "Baru" badge goes then.
  bool get seen => _prefs.getBool(seenKey) ?? false;

  set front(N5Front value) => _set(frontKey, value.name);
  set direction(N5Direction value) => _set(directionKey, value.name);
  set order(N5Order value) => _set(orderKey, value.name);
  set topic(N5Topic? value) =>
      value == null ? _remove(topicKey) : _set(topicKey, value.name);

  void markSeen() {
    if (seen) return;
    _prefs.setBool(seenKey, true);
    notifyListeners();
  }

  void _set(String key, String value) {
    _prefs.setString(key, value);
    notifyListeners();
  }

  void _remove(String key) {
    _prefs.remove(key);
    notifyListeners();
  }
}
