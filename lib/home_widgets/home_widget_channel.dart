import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../kana_sheet/kana_sheet.dart';
import '../lock/lock_platform.dart';
import 'home_widget_kind.dart';

/// Home-screen widgets exist on Android only (and in the preview build).
bool get homeWidgetsAvailable => lockScreenAvailable;

/// A widget tap that opens the app on a kana's sheet, or (look-alike
/// widgets) on a group's card in the Mirip tab.
@immutable
class KanaLink {
  const KanaLink({
    required this.kana,
    required this.romaji,
    required this.katakana,
    this.tab = KanaSheetTab.write,
    this.mirip,
  });

  static KanaLink? fromMap(Object? map) {
    if (map is! Map) return null;
    final kana = map['kana'];
    if (kana is! String || kana.isEmpty) return null;
    return KanaLink(
      kana: kana,
      romaji: map['romaji'] as String? ?? '',
      katakana: map['katakana'] == true,
      tab: map['tab'] == 'trace' ? KanaSheetTab.trace : KanaSheetTab.write,
      mirip: switch (map['mirip']) {
        final String id when id.isNotEmpty => id,
        _ => null,
      },
    );
  }

  final String kana;
  final String romaji;
  final bool katakana;
  final KanaSheetTab tab;

  /// The Mirip group to show instead of the sheet (`h11`).
  final String? mirip;
}

/// The Android side of the home-screen widgets (Kotlin `WidgetChannel`).
/// Every call is safe where no Android side exists (tests, web).
class HomeWidgetChannel {
  HomeWidgetChannel();

  static const _channel = MethodChannel('com.wargasipil.japanese_flow/widgets');

  /// Swapped for a fake in previews and tests.
  static HomeWidgetChannel instance = HomeWidgetChannel();

  StreamController<KanaLink>? _links;

  Future<T?> _call<T>(String method, [Object? arguments]) async {
    try {
      return await _channel.invokeMethod<T>(method, arguments);
    } on MissingPluginException {
      return null;
    }
  }

  /// The folder of the widgets' pool files (`<filesDir>/widgets`).
  Future<String?> folder() => _call<String>('folder');

  /// Redraws widgets from their files; all when [ids] is null.
  Future<void> refresh([List<int>? ids]) => _call<void>('refresh', ids);

  /// How many widgets of each kind are on the home screen.
  Future<Map<HomeWidgetKind, int>> counts() async {
    final map = await _call<Map<Object?, Object?>>('counts') ?? const {};
    return {
      for (final MapEntry(:key, :value) in map.entries)
        ?HomeWidgetKind.byName(key as String?): (value as num?)?.toInt() ?? 0,
    };
  }

  /// Asks the launcher to pin a [kind] widget; once added it takes the pool
  /// file at [pendingPath]. False when the launcher can't pin widgets.
  Future<bool> pin(HomeWidgetKind kind, String pendingPath) async =>
      await _call<bool>('pin', {'kind': kind.name, 'pending': pendingPath}) ??
      false;

  /// The widget tap that started the app, once.
  Future<KanaLink?> initialLink() async =>
      KanaLink.fromMap(await _call<Object?>('initialLink'));

  /// Widget taps while the app runs.
  Stream<KanaLink> get links {
    if (_links case final links?) return links.stream;
    final links = _links = StreamController<KanaLink>.broadcast();
    _channel.setMethodCallHandler((call) async {
      if (call.method != 'openKana') return;
      if (KanaLink.fromMap(call.arguments) case final link?) links.add(link);
    });
    return links.stream;
  }

  /// The setup screen of widget [id] is done: Android draws it and closes.
  Future<void> configDone(int id) => _call<void>('configDone', id);

  /// Closed without saving.
  Future<void> configCancel() => _call<void>('configCancel');
}
