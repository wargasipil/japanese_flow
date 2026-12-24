import '../kana.dart';
import 'mirip_groups.dart';

const _no = MiripKind.added;
const _same = MiripKind.sameBody;

/// Katakana: 11 groups (31 kana) + 15 standalone.
final miripKatakana = MiripScript(
  katakana: true,
  groups: [
    MiripGroup(
      kinds: const [MiripKind.direction],
      rows: const [
        [
          MiripKana('シ', [MiripMark(2, arrow: true)]),
          MiripKana('ン', [MiripMark(1, arrow: true)]),
          MiripKana('ツ', [MiripMark(2, arrow: true)]),
          MiripKana('ソ', [MiripMark(1, arrow: true)]),
        ],
      ],
      tips: [(l) => l.miripTipK1],
    ),
    MiripGroup(
      kinds: const [_same],
      rows: const [
        [
          MiripKana('ア', [MiripMark(1)]),
          MiripKana('マ', [MiripMark(1)]),
          MiripKana('ム', [MiripMark(0, from: 0.45), MiripMark(1)]),
        ],
      ],
      tips: [(l) => l.miripTipK2],
    ),
    MiripGroup(
      kinds: const [_no],
      rows: const [
        [
          MiripKana('ワ'),
          MiripLink(MiripPart.dot),
          MiripKana('ウ', [MiripMark(0)]),
        ],
      ],
      tips: [(l) => l.miripTipK3],
    ),
    MiripGroup(
      kinds: const [_no],
      rows: const [
        [
          MiripKana('ラ', [MiripMark(0)]),
          MiripLink(MiripPart.top, left: true),
          MiripKana('フ'),
          MiripLink(MiripPart.middle),
          MiripKana('ヲ', [MiripMark(1)]),
        ],
      ],
      tips: [(l) => l.miripTipK4],
    ),
    MiripGroup(
      kinds: const [_no],
      rows: const [
        [
          MiripKana('ク'),
          MiripLink(MiripPart.line),
          MiripKana('タ', [MiripMark(2)]),
        ],
        [
          MiripKana('ケ', [MiripMark(1)]),
        ],
      ],
      tips: [(l) => l.miripTipK5],
    ),
    MiripGroup(
      kinds: const [_no],
      rows: const [
        [
          MiripKana('ロ', [MiripMark(0)]),
          MiripLink(MiripPart.post, left: true),
          MiripKana('コ'),
          MiripLink(MiripPart.middle),
          MiripKana('ヨ', [MiripMark(1)]),
        ],
        [
          MiripKana('ユ', [MiripMark(1)]),
        ],
      ],
      tips: [(l) => l.miripTipK6],
    ),
    MiripGroup(
      kinds: const [_no],
      rows: const [
        [
          MiripKana('メ', [MiripMark(1)]),
          MiripLink(MiripPart.stroke, left: true),
          MiripKana('ノ'),
          MiripLink(MiripPart.flat),
          MiripKana('ナ', [MiripMark(0)]),
        ],
      ],
      tips: [(l) => l.miripTipK7],
    ),
    MiripGroup(
      kinds: const [_same],
      rows: const [
        [
          MiripKana('ハ', [MiripMark(1)]),
          MiripKana('ル', [MiripMark(1, from: 0.5)]),
          MiripKana('レ', [MiripMark(0, from: 0.6)]),
        ],
      ],
      tips: [(l) => l.miripTipK8],
    ),
    MiripGroup(
      kinds: const [_same],
      rows: const [
        [
          MiripKana('チ', [MiripMark(0)]),
          MiripKana('テ', [MiripMark(0)]),
        ],
      ],
      tips: [(l) => l.miripTipK9],
    ),
    MiripGroup(
      kinds: const [_no],
      rows: const [
        [
          MiripKana('ス'),
          MiripLink(MiripPart.stroke),
          MiripKana('ヌ', [MiripMark(1)]),
        ],
      ],
      tips: [(l) => l.miripTipK10],
    ),
    MiripGroup(
      kinds: const [_same],
      rows: const [
        [
          MiripKana('オ', [MiripMark(2)]),
          MiripKana('ホ', [MiripMark(2), MiripMark(3)]),
        ],
      ],
      tips: [(l) => l.miripTipK11],
    ),
  ],
  standalone: 'イ エ カ キ サ セ ト ニ ネ ヒ ヘ ミ モ ヤ リ'.split(' '),
  marks: MiripGroup(
    kinds: const [_same],
    rows: const [
      [
        MiripKana('バ', [MiripMark(2), MiripMark(3)]),
        MiripKana('ビ', [MiripMark(2), MiripMark(3)]),
        MiripKana('ブ', [MiripMark(1), MiripMark(2)]),
        MiripKana('ベ', [MiripMark(1), MiripMark(2)]),
        MiripKana('ボ', [MiripMark(4), MiripMark(5)]),
      ],
      [
        MiripKana('パ', [MiripMark(2)]),
        MiripKana('ピ', [MiripMark(2)]),
        MiripKana('プ', [MiripMark(1)]),
        MiripKana('ペ', [MiripMark(1)]),
        MiripKana('ポ', [MiripMark(4)]),
      ],
    ],
    tips: [(l) => l.miripMarksTip, (l) => l.miripSameSound('ジ', 'ヂ', 'ズ', 'ヅ')],
  ),
  small: const [('ヤ', 'ャ'), ('ユ', 'ュ'), ('ヨ', 'ョ'), ('ツ', 'ッ')],
  smallExample: (pair: 'キ\u2060ャ', word: 'ベ\u2060ッ\u2060ド', romaji: 'beddo'),
  cross: [for (final h in miripCross) (toKatakana(h), h)],
);
