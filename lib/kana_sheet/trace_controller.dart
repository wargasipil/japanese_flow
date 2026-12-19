import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The finger strokes on the "Coba tulis" pad, in pad fractions (0 to 1),
/// so they keep their place when the pad changes size. Nothing is checked:
/// the learner just traces.
class TraceController extends ChangeNotifier {
  TraceController({List<List<Offset>>? strokes})
    : _strokes = [
        for (final s in strokes ?? const <List<Offset>>[]) [...s],
      ];

  final List<List<Offset>> _strokes;
  bool _guide = true;

  List<List<Offset>> get strokes => List.unmodifiable(_strokes);

  /// Whether the faint kana shows under the strokes.
  bool get guide => _guide;
  bool get isEmpty => _strokes.isEmpty;

  void begin(Offset point) {
    _strokes.add([point]);
    notifyListeners();
  }

  void extend(Offset point) {
    if (_strokes.isEmpty) return;
    _strokes.last.add(point);
    notifyListeners();
  }

  /// Removes the last stroke.
  void undo() {
    if (_strokes.isEmpty) return;
    _strokes.removeLast();
    notifyListeners();
  }

  void clear() {
    if (_strokes.isEmpty) return;
    _strokes.clear();
    notifyListeners();
  }

  void toggleGuide() {
    _guide = !_guide;
    notifyListeners();
  }
}
