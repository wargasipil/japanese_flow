import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../kana.dart';
import '../mirip/mirip_groups.dart';
import 'kana_pool.dart';
import 'lock_style.dart';
import 'mirip_lock_pool.dart';

/// Where the kana card goes: the lock screen only, or lock and home.
enum LockTarget { lock, both }

/// The lock-screen kana settings, kept across restarts: on/off, the ticked
/// groups (at least one), the card style and where it goes.
class LockSettings extends ChangeNotifier {
  LockSettings(this._prefs)
    : _enabled = _prefs.getBool(_enabledKey) ?? false,
      _style =
          LockStyle.values.asNameMap()[_prefs.getString(_styleKey)] ??
          LockStyle.classic,
      _target =
          LockTarget.values.asNameMap()[_prefs.getString(_targetKey)] ??
          LockTarget.lock,
      _groups = {
        for (final key in _prefs.getStringList(_groupsKey) ?? const [])
          ?groupFromKey(key),
      } {
    if (_groups.isEmpty) _groups.add(defaultGroup);
  }

  static const _enabledKey = 'lock_enabled';
  static const _groupsKey = 'lock_groups';
  static const _styleKey = 'lock_style';
  static const _targetKey = 'lock_target';
  static const _guideKey = 'lock_guide_seen';
  static const _renderedKey = 'lock_rendered';

  /// Only Hiragana Dasar is ticked at first.
  static const KanaGroup defaultGroup = (
    script: KanaScript.hiragana,
    table: KanaTable.basic,
  );

  final SharedPreferences _prefs;
  bool _enabled;
  LockStyle _style;
  LockTarget _target;
  final Set<KanaGroup> _groups;

  bool get enabled => _enabled;
  LockStyle get style => _style;
  LockTarget get target => _target;
  Set<KanaGroup> get groups => Set.unmodifiable(_groups);
  List<PoolKana> get pool => kanaPool(_groups);
  int get poolCount => pool.length;

  /// The look-alike groups of the Mirip style (one card each).
  List<MiripEntry> get miripPool => miripLockPool(_groups);

  /// Whether the first-time guide was shown.
  bool get guideSeen => _prefs.getBool(_guideKey) ?? false;
  set guideSeen(bool seen) => _prefs.setBool(_guideKey, seen);

  /// What the cards on disk were made from (see [renderKey]).
  String? get renderedKey => _prefs.getString(_renderedKey);
  set renderedKey(String? key) => key == null
      ? _prefs.remove(_renderedKey)
      : _prefs.setString(_renderedKey, key);

  /// Everything the cards depend on, besides the screen and the language.
  String get renderKey =>
      '${_style.name}|${[for (final g in allKanaGroups)
        if (_groups.contains(g)) groupKey(g)].join(',')}';

  set enabled(bool on) {
    _enabled = on;
    _prefs.setBool(_enabledKey, on);
    notifyListeners();
  }

  /// Not part of [renderKey]: the same cards serve both targets.
  set target(LockTarget target) {
    _target = target;
    _prefs.setString(_targetKey, target.name);
    notifyListeners();
  }

  set style(LockStyle style) {
    _style = style;
    _prefs.setString(_styleKey, style.name);
    notifyListeners();
  }

  /// Ticks or unticks a group. The last ticked group cannot be unticked.
  bool setGroup(KanaGroup group, bool on) {
    if (!on && _groups.length == 1 && _groups.contains(group)) return false;
    final changed = on ? _groups.add(group) : _groups.remove(group);
    if (changed) {
      _prefs.setStringList(_groupsKey, [
        for (final g in allKanaGroups)
          if (_groups.contains(g)) groupKey(g),
      ]);
      notifyListeners();
    }
    return true;
  }

  /// Whether [group] is the only one ticked (its box is locked on).
  bool isLastGroup(KanaGroup group) =>
      _groups.length == 1 && _groups.contains(group);
}
