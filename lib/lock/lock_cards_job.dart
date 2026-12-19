import 'dart:io';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'lock_card.dart';
import 'lock_style.dart';
import 'widget_png.dart';

/// Draws every lock card of the pool to `<folder>/cards/<id>.png`, the
/// folder the Kotlin service picks a random picture from on each screen-off.
/// The cards are written to `cards.new` first and swapped in at the end, so
/// the service never sees a half-made set. A newer [run] stops an older one.
class LockCardsJob extends ChangeNotifier {
  int _done = 0;
  int _total = 0;
  bool _running = false;
  int _generation = 0;

  /// Whether a finished set of cards is in [folder].
  static bool hasCards(String folder) {
    final dir = Directory('$folder/cards');
    return dir.existsSync() &&
        dir.listSync().any((f) => f.path.endsWith('.png'));
  }

  int get done => _done;
  int get total => _total;
  bool get running => _running;

  /// Returns false when a newer run or [cancel] stopped this one.
  Future<bool> run({
    required String folder,
    required List<(String id, LockCardData data)> cards,
    required LockStyle style,
    required ui.FlutterView view,
  }) async {
    final generation = ++_generation;
    _running = true;
    _done = 0;
    _total = cards.length;
    notifyListeners();

    // The phone's screen, upright, at full resolution.
    final physical = view.physicalSize;
    final ratio = view.devicePixelRatio;
    final size = Size(
      physical.shortestSide / ratio,
      physical.longestSide / ratio,
    );

    final fresh = Directory('$folder/cards.new');
    try {
      if (fresh.existsSync()) fresh.deleteSync(recursive: true);
      fresh.createSync(recursive: true);
      for (final (i, (id, data)) in cards.indexed) {
        if (generation != _generation) return false;
        final png = await renderWidgetPng(
          LockCard(data: data, style: style),
          view: view,
          size: size,
          pixelRatio: ratio,
        );
        if (generation != _generation) return false;
        await File('${fresh.path}/$id.png').writeAsBytes(png);
        _done = i + 1;
        notifyListeners();
      }
      final cardsDir = Directory('$folder/cards');
      if (cardsDir.existsSync()) cardsDir.deleteSync(recursive: true);
      fresh.renameSync(cardsDir.path);
      return true;
    } finally {
      if (generation == _generation) {
        _running = false;
        notifyListeners();
      }
    }
  }

  void cancel() {
    _generation++;
    if (_running) {
      _running = false;
      notifyListeners();
    }
  }
}
