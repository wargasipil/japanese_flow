import '../kana.dart';
import 'mirip_groups.dart';

const _no = MiripKind.added;
const _same = MiripKind.sameBody;
const _turn = MiripKind.turned;

/// Hiragana: 13 groups (31 kana) + 15 standalone.
final miripHiragana = MiripScript(
  katakana: false,
  groups: [
    MiripGroup(
      kinds: const [_same],
      rows: const [
        [
          MiripKana('あ'),
          MiripKana('お', [MiripMark(2)]),
        ],
      ],
      tips: [(l) => l.miripTipH1],
    ),
    MiripGroup(
      kinds: const [_same],
      rows: const [
        [
          MiripKana('い', [MiripMark(1)]),
          MiripKana('り', [MiripMark(1)]),
        ],
      ],
      tips: [(l) => l.miripTipH2],
    ),
    MiripGroup(
      kinds: const [_no],
      rows: const [
        [
          MiripKana('こ'),
          MiripLink(MiripPart.post),
          MiripKana('に', [MiripMark(0)]),
        ],
      ],
      tips: [(l) => l.miripTipH3],
    ),
    MiripGroup(
      kinds: const [_same],
      rows: const [
        [
          MiripKana('う', [MiripMark(0)]),
          MiripKana('ら', [MiripMark(0)]),
        ],
      ],
      tips: [(l) => l.miripTipH4],
    ),
    MiripGroup(
      kinds: const [_no, _turn],
      rows: const [
        [
          MiripKana('き', [MiripMark(0)]),
          MiripLink(MiripPart.line, left: true),
          MiripKana('さ'),
          MiripLink(MiripPart.mirror, flip: true),
          MiripKana('ち'),
        ],
      ],
      tips: [(l) => l.miripTipH5],
    ),
    MiripGroup(
      kinds: const [_turn],
      rows: const [
        [MiripKana('く'), MiripLink(MiripPart.turn, angle: 90), MiripKana('へ')],
      ],
      tips: [(l) => l.miripTipH6],
    ),
    MiripGroup(
      kinds: const [_no],
      rows: const [
        [
          MiripKana('け'),
          MiripLink(MiripPart.loop),
          MiripKana('は', [MiripMark(2, from: 0.55)]),
          MiripLink(MiripPart.line),
          MiripKana('ほ', [MiripMark(1)]),
          MiripLink(MiripPart.post, left: true),
          MiripKana('ま'),
        ],
      ],
      tips: [(l) => l.miripTipH7],
    ),
    MiripGroup(
      kinds: const [_turn],
      rows: const [
        [
          MiripKana('し'),
          MiripLink(MiripPart.turn, angle: 90, flip: true),
          MiripKana('つ'),
        ],
      ],
      tips: [(l) => l.miripTipH8],
    ),
    MiripGroup(
      kinds: const [_same],
      rows: const [
        [
          MiripKana('す'),
          MiripKana('む', [MiripMark(1, from: 0.6), MiripMark(2)]),
        ],
      ],
      tips: [(l) => l.miripTipH9],
    ),
    MiripGroup(
      kinds: const [_same],
      rows: const [
        [
          MiripKana('た', [MiripMark(2), MiripMark(3)]),
          MiripKana('な', [MiripMark(2), MiripMark(3)]),
        ],
      ],
      tips: [(l) => l.miripTipH10],
    ),
    MiripGroup(
      kinds: const [_no],
      rows: const [
        [
          MiripKana('の'),
          MiripLink(MiripPart.stroke),
          MiripKana('め', [MiripMark(0)]),
          MiripLink(MiripPart.loop),
          MiripKana('ぬ', [MiripMark(1, from: 0.8)]),
        ],
      ],
      tips: [(l) => l.miripTipH11],
    ),
    MiripGroup(
      kinds: const [_same],
      rows: const [
        [
          MiripKana('ね', [MiripMark(1, from: 0.65)]),
          MiripKana('れ', [MiripMark(1, from: 0.6)]),
          MiripKana('わ', [MiripMark(1, from: 0.6)]),
        ],
      ],
      tips: [(l) => l.miripTipH12],
    ),
    MiripGroup(
      kinds: const [_no],
      rows: const [
        [
          MiripKana('ろ'),
          MiripLink(MiripPart.loop),
          MiripKana('る', [MiripMark(0, from: 0.7)]),
        ],
      ],
      tips: [(l) => l.miripTipH13],
    ),
  ],
  standalone: 'え か せ そ て と ひ ふ み も や ゆ よ を ん'.split(' '),
  marks: MiripGroup(
    kinds: const [_same],
    rows: const [
      [
        MiripKana('ば', [MiripMark(3), MiripMark(4)]),
        MiripKana('び', [MiripMark(1), MiripMark(2)]),
        MiripKana('ぶ', [MiripMark(4), MiripMark(5)]),
        MiripKana('べ', [MiripMark(1), MiripMark(2)]),
        MiripKana('ぼ', [MiripMark(4), MiripMark(5)]),
      ],
      [
        MiripKana('ぱ', [MiripMark(3)]),
        MiripKana('ぴ', [MiripMark(1)]),
        MiripKana('ぷ', [MiripMark(4)]),
        MiripKana('ぺ', [MiripMark(1)]),
        MiripKana('ぽ', [MiripMark(4)]),
      ],
    ],
    tips: [(l) => l.miripMarksTip, (l) => l.miripSameSound('じ', 'ぢ', 'ず', 'づ')],
  ),
  small: const [('や', 'ゃ'), ('ゆ', 'ゅ'), ('よ', 'ょ'), ('つ', 'っ')],
  smallExample: (pair: 'き\u2060ゃ', word: 'き\u2060っ\u2060て', romaji: 'kitte'),
  cross: [for (final h in miripCross) (h, toKatakana(h))],
);
