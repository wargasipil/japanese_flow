import 'package:flutter/foundation.dart';

/// The playback speeds, in the order the speed chip cycles through them.
const playbackSpeeds = [1.0, 0.5, 2.0];

/// The state of the stroke-order animation: which stroke is drawing, how far,
/// whether it plays, and how fast. Time comes in through [advance], so tests
/// and the widget's ticker drive it the same way.
class StrokePlayback extends ChangeNotifier {
  StrokePlayback({
    required this.strokeCount,
    this._index = 0,
    this._progress = 0,
    this._playing = true,
  });

  /// Time to draw one stroke at 1x.
  static const strokeTime = Duration(milliseconds: 900);

  /// The pause after each stroke at 1x.
  static const gapTime = Duration(milliseconds: 300);

  final int strokeCount;
  int _index;
  double _progress;
  bool _playing;
  double _speed = playbackSpeeds.first;
  double _gapLeft = 0;

  /// The stroke being drawn, from 0. Strokes before it are done.
  int get index => _index;

  /// How much of stroke [index] is drawn, 0 to 1.
  double get progress => _progress;
  bool get playing => _playing;
  double get speed => _speed;
  bool get finished => _index == strokeCount - 1 && _progress >= 1;

  /// Moves the animation on by [elapsed] of real time.
  void advance(Duration elapsed) {
    if (!_playing || strokeCount == 0) return;
    var seconds = elapsed.inMicroseconds / 1e6 * _speed;
    final strokeSeconds = strokeTime.inMicroseconds / 1e6;
    while (seconds > 0 && _playing) {
      if (_gapLeft > 0) {
        final used = seconds < _gapLeft ? seconds : _gapLeft;
        _gapLeft -= used;
        seconds -= used;
        if (_gapLeft <= 1e-9) {
          _gapLeft = 0;
          _index++;
          _progress = 0;
        }
        continue;
      }
      final left = (1 - _progress) * strokeSeconds;
      if (seconds < left - 1e-9) {
        _progress += seconds / strokeSeconds;
        seconds = 0;
      } else {
        seconds -= left;
        _progress = 1;
        if (_index >= strokeCount - 1) {
          _playing = false;
        } else {
          _gapLeft = gapTime.inMicroseconds / 1e6;
        }
      }
    }
    notifyListeners();
  }

  /// Play, or pause. Playing at the end starts again from the first stroke.
  void toggle() {
    if (_playing) {
      _playing = false;
    } else {
      if (finished) {
        _index = 0;
        _progress = 0;
      } else if (_progress >= 1) {
        _index++;
        _progress = 0;
      }
      _playing = true;
    }
    _gapLeft = 0;
    notifyListeners();
  }

  /// Shows the next stroke whole, paused.
  void next() {
    _pauseForStep();
    if (_progress < 1) {
      _progress = 1;
    } else if (_index < strokeCount - 1) {
      _index++;
    }
    notifyListeners();
  }

  /// Shows the previous stroke whole, paused.
  void previous() {
    _pauseForStep();
    if (_index > 0) _index--;
    _progress = 1;
    notifyListeners();
  }

  /// 1x, then 0.5x, then 2x, then 1x again.
  void cycleSpeed() {
    final i = playbackSpeeds.indexOf(_speed);
    _speed = playbackSpeeds[(i + 1) % playbackSpeeds.length];
    notifyListeners();
  }

  void _pauseForStep() {
    _playing = false;
    if (_gapLeft > 0) {
      // A finished stroke waiting for the next: step from the finished one.
      _gapLeft = 0;
    }
  }
}
