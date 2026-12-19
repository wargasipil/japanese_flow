import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_flow/strokes/stroke_playback.dart';

void main() {
  const stroke = StrokePlayback.strokeTime;
  const gap = StrokePlayback.gapTime;

  test('plays stroke by stroke, then stops on the last', () {
    final p = StrokePlayback(strokeCount: 3);
    expect(p.playing, isTrue);
    p.advance(stroke * 0.5);
    expect(p.index, 0);
    expect(p.progress, closeTo(0.5, 1e-6));
    p.advance(stroke * 0.5 + gap);
    expect(p.index, 1);
    expect(p.progress, 0);
    p.advance((stroke + gap) * 5);
    expect(p.index, 2);
    expect(p.progress, 1);
    expect(p.finished, isTrue);
    expect(p.playing, isFalse);
  });

  test('pause holds; play at the end starts again', () {
    final p = StrokePlayback(strokeCount: 2);
    p.advance(stroke * 0.3);
    p.toggle();
    expect(p.playing, isFalse);
    p.advance(stroke);
    expect(p.progress, closeTo(0.3, 1e-6));
    p.toggle();
    p.advance((stroke + gap) * 3);
    expect(p.finished, isTrue);
    p.toggle();
    expect(p.playing, isTrue);
    expect((p.index, p.progress), (0, 0.0));
  });

  test('next and previous show whole strokes, paused', () {
    final p = StrokePlayback(strokeCount: 3);
    p.advance(stroke * 0.4);
    p.next();
    expect((p.index, p.progress, p.playing), (0, 1.0, false));
    p.next();
    expect((p.index, p.progress), (1, 1.0));
    p.next();
    p.next();
    expect((p.index, p.progress), (2, 1.0));
    p.previous();
    expect((p.index, p.progress), (1, 1.0));
    p.previous();
    p.previous();
    expect((p.index, p.progress), (0, 1.0));
    // Play after a step goes on from the next stroke.
    p.toggle();
    expect((p.index, p.progress, p.playing), (1, 0.0, true));
  });

  test('speed chip: 1x, 0.5x, 2x, 1x; time scales with it', () {
    final p = StrokePlayback(strokeCount: 3);
    expect(p.speed, 1);
    p.cycleSpeed();
    expect(p.speed, 0.5);
    p.advance(stroke * 0.5);
    expect(p.progress, closeTo(0.25, 1e-6));
    p.cycleSpeed();
    expect(p.speed, 2);
    p.advance(stroke * 0.25);
    expect(p.progress, closeTo(0.75, 1e-6));
    p.cycleSpeed();
    expect(p.speed, 1);
  });
}
