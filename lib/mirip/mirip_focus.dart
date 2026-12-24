import 'package:flutter/foundation.dart';

/// A request to show one group's card in the Mirip tab (a tap on a
/// look-alike home-screen widget). Each tap is a new object, so the same
/// group can be asked for twice.
class MiripFocus {
  MiripFocus(this.id);

  /// The group's id (`miripEntries`): `h11`, `k0`, `h_marks`.
  final String id;
}

/// Set when a widget link asks for a group; the kana page of that script
/// opens its Mirip tab there, scrolls to the card and plays it.
final miripFocus = ValueNotifier<MiripFocus?>(null);
