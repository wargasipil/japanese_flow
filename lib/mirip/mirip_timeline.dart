import '../strokes/kana_strokes.dart';
import 'mirip_group.dart';

/// What one kana of a card shows at one moment of the card's animation.
class MiripFrame {
  const MiripFrame({
    required this.ink,
    required this.marks,
    this.turn,
    this.shown = true,
  });

  /// Everything drawn: the still card.
  MiripFrame.full(int strokes, int marks)
    : ink = List.filled(strokes, 1),
      marks = List.filled(marks, 1),
      turn = null,
      shown = true;

  /// Per stroke: how much of its ink part (the part before any mark) is
  /// drawn, 0 to 1.
  final List<double> ink;

  /// Per [MiripMark] of the kana: how much of it is drawn, 0 to 1.
  final List<double> marks;

  /// While the kana before it turns into this one: 0 to 1; else null.
  final double? turn;

  /// False for a turned kana before its turn starts.
  final bool shown;
}

/// A card's animation as steps for [StrokePlayback] (one step = one
/// "stroke" of the player):
/// 1. the ink of every kana at once, stroke by stroke in writing order (a
///    kana that is the turn of another waits);
/// 2. the accent parts: one after the other along the chain for an
///    [MiripKind.added] card, else every kana's first part together, then
///    the second;
/// 3. each turn, in reading order, as one step.
class MiripTimeline {
  MiripTimeline._(this.length, this._cells);

  factory MiripTimeline(MiripGroup group, KanaStrokes strokes) {
    final kana = group.kana.toList();
    final cells = [for (final k in kana) _Cell(k, strokes.drawing(k.kana))];

    // Which kana a turn link turns into which.
    final turns = <(int from, int to)>[];
    var index = 0;
    for (final row in group.rows) {
      for (final (i, item) in row.indexed) {
        if (item is MiripKana) index++;
        if (item is MiripLink && item.turns && i + 1 < row.length) {
          turns.add((index - 1, index));
          cells[index].turnFrom = index - 1;
          cells[index].link = item;
        }
      }
    }

    var inkSteps = 0;
    for (final cell in cells) {
      if (cell.turnFrom != null) continue;
      var step = 0;
      for (var i = 0; i < cell.inkStep.length; i++) {
        if (cell.inkEnd(i) > 0) cell.inkStep[i] = step++;
      }
      if (step > inkSteps) inkSteps = step;
    }

    var next = inkSteps;
    if (group.kinds.contains(MiripKind.added)) {
      for (final (i, cell) in cells.indexed) {
        for (var m = 0; m < cell.markStep.length; m++) {
          cell.markStep[m] = next++;
        }
        if (i + 1 < cells.length && cells[i + 1].turnFrom == i) {
          cells[i + 1].turnStep = next++;
        }
      }
    } else {
      var most = 0;
      for (final cell in cells) {
        for (var m = 0; m < cell.markStep.length; m++) {
          cell.markStep[m] = next + m;
        }
        if (cell.markStep.length > most) most = cell.markStep.length;
      }
      next += most;
      for (final (_, to) in turns) {
        cells[to].turnStep = next++;
      }
    }
    return MiripTimeline._(next, cells);
  }

  /// The number of steps.
  final int length;
  final List<_Cell> _cells;

  /// For kana [cell] (its index in [MiripGroup.kana]): the kana it is the
  /// turn of, and the link that says how; null when it is not a turn.
  (int from, MiripLink link)? turnOf(int cell) => switch (_cells[cell]) {
    _Cell(:final turnFrom?, :final link?) => (turnFrom, link),
    _ => null,
  };

  /// Kana [cell] while step [step] is [progress] (0 to 1) drawn; steps
  /// before it are done, steps after it not started.
  MiripFrame frame(int cell, int step, double progress) {
    double at(int? s) => s == null
        ? 1
        : s < step
        ? 1
        : s == step
        ? progress
        : 0;
    final c = _cells[cell];
    if (c.turnStep case final turn?) {
      if (step < turn) {
        return MiripFrame(
          ink: List.filled(c.inkStep.length, 0),
          marks: List.filled(c.markStep.length, 0),
          shown: false,
        );
      }
      if (step == turn) {
        return MiripFrame(
          ink: List.filled(c.inkStep.length, 1),
          marks: List.filled(c.markStep.length, 1),
          turn: progress,
        );
      }
    }
    return MiripFrame(
      ink: [for (final s in c.inkStep) at(s)],
      marks: [for (final s in c.markStep) at(s)],
    );
  }

  /// The still card: everything drawn.
  MiripFrame done(int cell) => frame(cell, length, 0);
}

class _Cell {
  _Cell(this.kana, this.drawing)
    : inkStep = List.filled(drawing.length, null),
      markStep = List.filled(kana.marks.length, 0);

  final MiripKana kana;
  final KanaDrawing drawing;
  final List<int?> inkStep;
  final List<int> markStep;
  int? turnFrom;
  MiripLink? link;
  int? turnStep;

  /// Where stroke [i]'s ink part ends: the start of its mark, or 1.
  double inkEnd(int i) {
    var end = 1.0;
    for (final mark in kana.marks) {
      if (mark.stroke == i && mark.from < end) end = mark.from;
    }
    return end;
  }
}
