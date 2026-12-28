"""python3 tool/mirip_kanji_gen.py: generates lib/mirip/mirip_kanji.dart, lib/mirip/mirip_kanji_info.dart
and the new ARB keys (resume + writing-sheet Mirip + kanji tips).

Stroke indices were read off numbered KanjiVG sheets rendered from
assets/<level>/strokes.json (0 = the first stroke), then every card was
checked in tool/render_n5_test.dart (JFN8_ONLY). Re-running it also sets the
ARB keys it owns (existing keys keep their place).
"""
import json
import pathlib

ROOT = pathlib.Path(__file__).resolve().parents[1]  # the app

R = lambda a, b: list(range(a, b + 1))  # inclusive stroke range

# kind 'same': items = [(kanji, marks)], kind 'added': items = chain of
# (kanji, marks) and ('>', part) / ('<', part) links.
GROUPS = [
    ('same', [('末', [0]), ('未', [1])],
     '末: garis atas lebih panjang. 未: garis bawah lebih panjang.',
     '末: the top line is longer. 未: the lower line is longer.'),
    ('same', [('土', [2]), ('士', [0])],
     '土: garis bawah lebih panjang. 士: garis atas lebih panjang.',
     '土: the bottom line is longer. 士: the top line is longer.'),
    ('same', [('人', [0]), ('入', [1])],
     '人: kaki kiri yang panjang. 入: kaki kanan yang panjang, mulai dari atas.',
     '人: the left leg is the long one. 入: the right leg is long and starts at the top.'),
    ('added', [('目', [3]), ('<', 'line'), ('日', []), ('>', 'dot'), ('白', [0]), ('>', 'line'), ('百', [0])],
     '日 + garis = 目. 日 + titik di atas = 白. 白 + garis di atas = 百.',
     '日 + a line = 目. 日 + a dot on top = 白. 白 + a line on top = 百.'),
    ('same', [('白', []), ('自', [4])],
     'Sama-sama ada titik di atas. 白: 1 garis di dalam, 自: 2 garis.',
     'Both have a dot on top. 白 has 1 line inside, 自 has 2.'),
    ('added', [('犬', [3]), ('<', 'dot'), ('大', []), ('>', 'dot'), ('太', [3])],
     '大 + titik di kanan atas = 犬. 大 + titik di bawah = 太.',
     '大 + a dot at the top right = 犬. 大 + a dot below = 太.'),
    ('same', [('休', []), ('体', [6])],
     'Kiri sama (イ). Kanan: 休 = 木, 体 = 本 (garis pendek di bawah).',
     'Same left (イ). Right: 休 = 木, 体 = 本 (a short line at the bottom).'),
    ('added', [('木', []), ('>', 'line'), ('本', [4])],
     '本 = 木 + garis pendek di bawah.',
     '本 = 木 + a short line at the bottom.'),
    ('same', [('右', [0]), ('左', [2, 3, 4]), ('石', [0])],
     '右: ノ menembus ke atas, bawahnya 口. 左: bawahnya 工. 石: garis datar paling atas, bawahnya 口.',
     '右: the ノ pokes up, 口 below. 左: 工 below. 石: the flat line is on top, 口 below.'),
    ('same', [('千', [0]), ('干', [0])],
     'Goresan pertama: 千 miring, 干 datar.',
     'The first stroke: 千 slants, 干 is flat.'),
    ('added', [('力', []), ('>', 'line'), ('万', [0]), ('>', 'dot'), ('方', [0])],
     '力 + garis di atas = 万. 万 + titik di atas = 方.',
     '力 + a top line = 万. 万 + a dot on top = 方.'),
    ('same', [('玉', [4]), ('主', [0])],
     'Titiknya: 玉 di kanan bawah, 主 di atas.',
     'The dot: 玉 at the bottom right, 主 on top.'),
    ('same', [('午', [3]), ('牛', [3])],
     'Garis tegak: 牛 menembus ke atas, 午 tidak.',
     'The vertical: 牛 pokes through the top, 午 does not.'),
    ('same', [('天', [2]), ('夫', [2]), ('失', [0])],
     'Goresan miring: 天 mulai di bawah garis atas, 夫 menembus ke atas. 失 = 夫 + ノ kecil di kiri atas.',
     'The slanted stroke: in 天 it starts under the top line, in 夫 it pokes above. 失 = 夫 + a small ノ at the top left.'),
    ('same', [('田', [2]), ('由', [2]), ('申', [4])],
     'Garis tengah: 田 di dalam, 由 keluar ke atas, 申 keluar atas dan bawah.',
     'The middle line: 田 stays inside, 由 pokes out on top, 申 on top and bottom.'),
    ('same', [('待', R(0, 2)), ('持', R(0, 2)), ('特', R(0, 3)), ('時', R(0, 3))],
     'Kanan sama (寺). Kiri: 待 彳 (jalan), 持 扌 (tangan), 特 牛 (sapi), 時 日 (matahari).',
     'Same right side (寺). Left: 待 彳 (going), 持 扌 (hand), 特 牛 (cow), 時 日 (sun).'),
    ('same', [('間', R(8, 11)), ('問', R(8, 10)), ('聞', R(8, 13))],
     'Gerbang 門 sama. Di dalam: 間 日, 問 口 (mulut = tanya), 聞 耳 (telinga = dengar).',
     'Same gate 門. Inside: 間 日, 問 口 (mouth = ask), 聞 耳 (ear = hear).'),
    ('same', [('開', R(8, 11)), ('閉', R(8, 10))],
     'Di dalam gerbang: 開 (buka) 开, 閉 (tutup) 才.',
     'Inside the gate: 開 (open) 开, 閉 (closed) 才.'),
    ('same', [('買', R(0, 4)), ('員', R(0, 2))],
     'Bawah sama (貝). Atas: 買 罒, 員 口.',
     'Same bottom (貝). Top: 買 罒, 員 口.'),
    ('same', [('読', R(0, 6)), ('続', R(0, 5))],
     'Kanan sama (売). Kiri: 読 言 (kata = membaca), 続 糸 (benang = berlanjut).',
     'Same right side (売). Left: 読 言 (words = read), 続 糸 (thread = continue).'),
    ('same', [('姉', R(3, 7)), ('妹', R(3, 7))],
     'Kiri sama (女). Kanan: 姉 市, 妹 未.',
     'Same left (女). Right: 姉 市, 妹 未.'),
    ('same', [('晴', R(0, 3)), ('清', R(0, 2)), ('情', R(0, 2))],
     'Kanan sama (青). Kiri: 晴 日 (cerah), 清 氵 (air = bersih), 情 忄 (hati = perasaan).',
     'Same right (青). Left: 晴 日 (sunny), 清 氵 (water = pure), 情 忄 (heart = feeling).'),
    ('same', [('険', R(0, 1)), ('験', R(0, 9)), ('検', R(0, 3))],
     'Kanan sama. Kiri: 険 阝 (bukit = bahaya), 験 馬 (kuda = uji), 検 木 (kayu = periksa).',
     'Same right. Left: 険 阝 (hill = danger), 験 馬 (horse = test), 検 木 (wood = inspect).'),
    ('same', [('識', R(0, 6)), ('職', R(0, 5))],
     'Kanan sama. Kiri: 識 言 (kata = pengetahuan), 職 耳 (telinga = pekerjaan).',
     'Same right. Left: 識 言 (words = knowledge), 職 耳 (ear = job).'),
    ('same', [('輪', R(0, 6)), ('論', R(0, 6))],
     'Kanan sama. Kiri: 輪 車 (roda = cincin), 論 言 (kata = pendapat).',
     'Same right. Left: 輪 車 (wheel = ring), 論 言 (words = argument).'),
    ('same', [('今', [2, 3]), ('令', [2, 3, 4])],
     'Atap sama. Bawah: 今 = 一 + フ, 令 = 丶 + 卩 (ada garis tegak).',
     'Same roof. Below: 今 = 一 + フ, 令 = 丶 + 卩 (with a vertical).'),
    ('same', [('鳥', R(7, 10)), ('島', R(7, 9))],
     'Atas sama. Bawah: 鳥 4 titik (灬), 島 山 (gunung = pulau).',
     'Same top. Bottom: 鳥 4 dots (灬), 島 山 (mountain = island).'),
    ('added', [('母', []), ('>', 'top'), ('毎', [0, 1]), ('>', 'part'), ('海', [0, 1, 2])],
     '母 + ノ一 di atas = 毎. 毎 + 氵 (air) = 海 (laut).',
     '母 + ノ一 on top = 毎. 毎 + 氵 (water) = 海 (sea).'),
    ('added', [('夕', []), ('>', 'part'), ('外', [3, 4])],
     '外 = 夕 + ト di kanan.',
     '外 = 夕 + ト on the right.'),
    ('same', [('北', [0, 1, 2]), ('比', [0, 1])],
     '北: kedua sisi saling membelakangi. 比: kedua sisi menghadap ke arah yang sama.',
     '北: the halves face away from each other. 比: both halves face the same way.'),
    ('added', [('子', []), ('>', 'top'), ('字', [0, 1, 2])],
     '字 = 宀 (atap) + 子.',
     '字 = 宀 (roof) + 子.'),
    ('same', [('新', R(9, 12)), ('親', R(9, 15))],
     'Kiri sama (立 + 木). Kanan: 新 斤 (kapak), 親 見 (melihat).',
     'Same left (立 + 木). Right: 新 斤 (axe), 親 見 (see).'),
    ('same', [('経', R(0, 5)), ('軽', R(0, 6))],
     'Kanan sama. Kiri: 経 糸 (benang), 軽 車 (kendaraan = ringan).',
     'Same right. Left: 経 糸 (thread), 軽 車 (vehicle = light).'),
    ('same', [('場', R(0, 2)), ('湯', R(0, 2))],
     'Kanan sama. Kiri: 場 土 (tanah = tempat), 湯 氵 (air = air panas).',
     'Same right. Left: 場 土 (soil = place), 湯 氵 (water = hot water).'),
    ('same', [('飲', R(8, 11)), ('飯', R(8, 11))],
     'Kiri sama (飠 makanan). Kanan: 飲 欠 (minum), 飯 反 (nasi).',
     'Same left (飠 food). Right: 飲 欠 (drink), 飯 反 (rice, meal).'),
    ('added', [('九', []), ('>', 'dot'), ('丸', [2])],
     '丸 = 九 + titik.',
     '丸 = 九 + a dot.'),
    ('added', [('小', []), ('>', 'stroke'), ('少', [3])],
     '少 = 小 + goresan miring panjang di bawah.',
     '少 = 小 + a long slanted stroke below.'),
    ('same', [('遠', R(10, 12)), ('園', [0, 1, 12])],
     'Tengah sama (袁). 遠: ⻌ (jalan = jauh) di kiri bawah. 園: kotak 囗 di sekeliling (taman).',
     'Same middle (袁). 遠: ⻌ (road = far) at the bottom left. 園: a box 囗 around it (garden).'),
    ('same', [('東', [6, 7]), ('車', [5])],
     'Badan sama (日 di garis tegak). 東: kaki ノ㇏ di bawah. 車: garis datar panjang di bawah.',
     'Same body (日 on a vertical). 東: legs ノ㇏ below. 車: a long flat line below.'),
    ('same', [('雪', R(8, 10)), ('電', R(8, 12))],
     'Atas sama (雨 hujan). Bawah: 雪 ヨ, 電 申 dengan ekor.',
     'Same top (雨 rain). Bottom: 雪 ヨ, 電 申 with a tail.'),
    ('same', [('旅', R(6, 9)), ('族', R(6, 10))],
     'Kiri dan atas sama. Kanan bawah: 旅 bengkok seperti 衣, 族 矢 (anak panah).',
     'Same left and top. Bottom right: 旅 bends like 衣, 族 is 矢 (arrow).'),
    ('same', [('住', [0, 1]), ('注', [0, 1, 2])],
     'Kanan sama (主). Kiri: 住 イ (orang = tinggal), 注 氵 (air = menuang).',
     'Same right (主). Left: 住 イ (person = live), 注 氵 (water = pour).'),
    ('added', [('先', []), ('>', 'part'), ('洗', [0, 1, 2])],
     '洗 = 氵 (air) + 先: mencuci.',
     '洗 = 氵 (water) + 先: wash.'),
    ('added', [('首', []), ('>', 'part'), ('道', [9, 10, 11])],
     '道 = 首 + ⻌ (jalan).',
     '道 = 首 + ⻌ (road).'),
    ('added', [('代', []), ('>', 'part'), ('貸', R(5, 11))],
     '貸 = 代 + 貝 (uang) di bawah: meminjamkan.',
     '貸 = 代 + 貝 (money) below: lend.'),
    ('added', [('者', []), ('>', 'top'), ('暑', R(0, 3))],
     '暑 = 日 (matahari) di atas + 者: panas.',
     '暑 = 日 (sun) on top + 者: hot.'),
    ('same', [('帰', [0, 1]), ('婦', [0, 1, 2])],
     'Kanan sama. Kiri: 帰 dua goresan pendek, 婦 女 (perempuan).',
     'Same right. Left: 帰 two short strokes, 婦 女 (woman).'),
    ('same', [('料', R(0, 5)), ('科', R(0, 4))],
     'Kanan sama (斗). Kiri: 料 米 (beras), 科 禾 (padi).',
     'Same right (斗). Left: 料 米 (rice), 科 禾 (grain plant).'),
    ('same', [('部', R(0, 7)), ('都', R(0, 7))],
     'Kanan sama (阝). Kiri: 部 立 + 口, 都 者.',
     'Same right (阝). Left: 部 立 + 口, 都 者.'),
    ('added', [('交', []), ('>', 'part'), ('校', R(0, 3))],
     '校 = 木 (kayu) + 交: sekolah.',
     '校 = 木 (wood) + 交: school.'),
]

# Reading (romaji, Hepburn with macrons like the decks) · meaning id / en.
# Single-kanji deck words were used where the decks have one (土 tsuchi,
# 人 hito, 目 me, 白 shiro, 犬 inu...).
INFO = {
    '末': ('matsu', 'akhir', 'end'), '未': ('mi', 'belum', 'not yet'),
    '土': ('tsuchi', 'tanah', 'soil'), '士': ('shi', 'ksatria', 'warrior'),
    '人': ('hito', 'orang', 'person'), '入': ('nyū', 'masuk', 'enter'),
    '目': ('me', 'mata', 'eye'), '日': ('hi', 'hari, matahari', 'day, sun'),
    '白': ('shiro', 'putih', 'white'), '百': ('hyaku', 'seratus', 'hundred'),
    '自': ('ji', 'diri sendiri', 'oneself'), '犬': ('inu', 'anjing', 'dog'),
    '大': ('dai', 'besar', 'big'), '太': ('futoi', 'gemuk, tebal', 'thick'),
    '休': ('kyū', 'istirahat', 'rest'), '体': ('karada', 'badan', 'body'),
    '木': ('ki', 'pohon', 'tree'), '本': ('hon', 'buku', 'book'),
    '右': ('migi', 'kanan', 'right'), '左': ('hidari', 'kiri', 'left'),
    '石': ('ishi', 'batu', 'stone'), '千': ('sen', 'seribu', 'thousand'),
    '干': ('hosu', 'menjemur', 'to dry'), '力': ('chikara', 'tenaga', 'strength'),
    '万': ('man', 'sepuluh ribu', 'ten thousand'), '方': ('hō', 'arah, cara', 'way, side'),
    '玉': ('tama', 'bola, butir', 'ball, bead'), '主': ('shu', 'utama, tuan', 'main, master'),
    '午': ('go', 'siang', 'noon'), '牛': ('ushi', 'sapi', 'cow'),
    '天': ('ten', 'langit', 'sky'), '夫': ('otto', 'suami', 'husband'),
    '失': ('shitsu', 'hilang', 'lose'), '田': ('ta', 'sawah', 'rice field'),
    '由': ('yu', 'alasan', 'reason'), '申': ('mōsu', 'berkata', 'to say (humble)'),
    '待': ('matsu', 'menunggu', 'wait'), '持': ('motsu', 'membawa', 'hold'),
    '特': ('toku', 'khusus', 'special'), '時': ('ji', 'jam, waktu', 'hour, time'),
    '間': ('aida', 'antara', 'between'), '問': ('mon', 'soal, tanya', 'question'),
    '聞': ('kiku', 'mendengar', 'hear'), '開': ('aku', 'terbuka', 'open'),
    '閉': ('shimaru', 'tertutup', 'close'), '買': ('kau', 'membeli', 'buy'),
    '員': ('in', 'anggota', 'member'), '読': ('yomu', 'membaca', 'read'),
    '続': ('tsuzuku', 'berlanjut', 'continue'), '姉': ('ane', 'kakak perempuan', 'older sister'),
    '妹': ('imōto', 'adik perempuan', 'younger sister'), '晴': ('hare', 'cerah', 'clear sky'),
    '清': ('sei', 'bersih', 'pure'), '情': ('jō', 'perasaan', 'feeling'),
    '険': ('ken', 'bahaya', 'danger'), '験': ('ken', 'uji', 'test'),
    '検': ('ken', 'periksa', 'inspect'), '識': ('shiki', 'pengetahuan', 'knowledge'),
    '職': ('shoku', 'pekerjaan', 'job'), '輪': ('wa', 'cincin, roda', 'ring, wheel'),
    '論': ('ron', 'pendapat', 'argument'), '今': ('ima', 'sekarang', 'now'),
    '令': ('rei', 'perintah', 'order'), '鳥': ('tori', 'burung', 'bird'),
    '島': ('shima', 'pulau', 'island'), '母': ('haha', 'ibu', 'mother'),
    '毎': ('mai', 'setiap', 'every'), '海': ('umi', 'laut', 'sea'),
    '夕': ('yū', 'sore', 'evening'), '外': ('soto', 'luar', 'outside'),
    '北': ('kita', 'utara', 'north'), '比': ('hi', 'banding', 'compare'),
    '子': ('ko', 'anak', 'child'), '字': ('ji', 'huruf', 'letter'),
    '新': ('shin', 'baru', 'new'), '親': ('oya', 'orang tua', 'parent'),
    '経': ('kei', 'melalui', 'pass through'), '軽': ('karui', 'ringan', 'light'),
    '場': ('ba', 'tempat', 'place'), '湯': ('yu', 'air panas', 'hot water'),
    '飲': ('nomu', 'minum', 'drink'), '飯': ('han', 'nasi', 'rice, meal'),
    '九': ('kyū', 'sembilan', 'nine'), '丸': ('maru', 'bulat', 'round'),
    '小': ('shō', 'kecil', 'small'), '少': ('sukoshi', 'sedikit', 'a little'),
    '遠': ('tōi', 'jauh', 'far'), '園': ('en', 'taman', 'garden'),
    '東': ('higashi', 'timur', 'east'), '車': ('kuruma', 'mobil', 'car'),
    '雪': ('yuki', 'salju', 'snow'), '電': ('den', 'listrik', 'electricity'),
    '旅': ('tabi', 'perjalanan', 'travel'), '族': ('zoku', 'keluarga, suku', 'family, tribe'),
    '住': ('sumu', 'tinggal', 'live'), '注': ('chū', 'tuang, perhatian', 'pour, attention'),
    '先': ('saki', 'depan, dulu', 'ahead'), '洗': ('arau', 'mencuci', 'wash'),
    '首': ('kubi', 'leher', 'neck'), '道': ('michi', 'jalan', 'road'),
    '代': ('dai', 'ganti, zaman', 'replace, era'), '貸': ('kasu', 'meminjamkan', 'lend'),
    '者': ('sha', 'orang', 'person'), '暑': ('atsui', 'panas', 'hot'),
    '帰': ('kaeru', 'pulang', 'go home'), '婦': ('fu', 'wanita', 'woman'),
    '料': ('ryō', 'bahan, biaya', 'fee, material'), '科': ('ka', 'jurusan', 'department'),
    '部': ('bu', 'bagian', 'section'), '都': ('to', 'ibu kota', 'capital'),
    '交': ('kō', 'silang', 'cross'), '校': ('kō', 'sekolah', 'school'),
}

# Other new texts: key -> (id, en, description, placeholders)
TEXTS = [
    ('n5ResumeLine', 'Sesi belum selesai: kartu {at} dari {total}',
     'Unfinished session: card {at} of {total}',
     'The muted line above Lanjutkan on the deck page; the current word follows after " · ".',
     {'at': 'int', 'total': 'int'}),
    ('n5Resume', 'Lanjutkan · {at}/{total}', 'Continue · {at}/{total}',
     'The solid button of the deck page when the level has an unfinished session: it opens the card left at.',
     {'at': 'int', 'total': 'int'}),
    ('n5NewSession', 'Mulai sesi baru', 'Start a new session',
     'The link under Lanjutkan: drops the unfinished session and starts a new set.', {}),
    ('n5LetterStrokes', '{count} goresan', '{count} strokes',
     'The writing sheet of a kanji opened from the Mirip tab (no word to name).',
     {'count': 'int'}),
    ('miripThis', 'ini', 'this',
     'Under the current letter on a card of the writing sheet\'s Mirip tab.', {}),
    ('miripSheetNone', 'Tidak ada huruf yang mirip dengan {letter} di daftar kami.',
     'No letter in our list looks like {letter}.',
     'The writing sheet\'s Mirip tab when the letter has no look-alike.',
     {'letter': 'String'}),
    ('miripSheetNoneHint', 'Tab Mirip tetap ada; angka di tab menunjukkan berapa huruf mirip.',
     'The Look-alike tab stays; the number on it shows how many letters look alike.',
     'The muted line under miripSheetNone.', {}),
    ('miripSheetCount', '{count} huruf mirip', '{count} look-alike letters',
     'Screen-reader label of the count on the Mirip tab.', {'count': 'int'}),
    ('miripCrossTip', '{hiragana} (hiragana) dan {katakana} (katakana) sama-sama dibaca {romaji}. Katakana lebih lurus dan bersudut.',
     '{hiragana} (hiragana) and {katakana} (katakana) are both read {romaji}. Katakana is straighter and more angular.',
     'Tip of a hiragana/katakana look-alike pair in the writing sheet\'s Mirip tab.',
     {'hiragana': 'String', 'katakana': 'String', 'romaji': 'String'}),
    ('miripPartPart', '+ bagian', '+ part',
     'Link word on a kanji Mirip card: a whole part (radical) is added.', {}),
]


def dart_str(s):
    return "'" + s.replace('\\', '\\\\').replace("'", "\\'") + "'"


def gen_dart():
    out = []
    out.append("""// GENERATED by tool/mirip_kanji_gen.py from its hand-checked list: edit the
// list there, run it, then flutter gen-l10n and the tests.
import '../app_shell.dart';
import 'mirip_group.dart';

// Look-alike kanji of the N5-N3 decks (1.4.1, the writing sheet's Mirip tab).
// Stroke indices count from 0 in KanjiVG writing order
// (assets/<level>/strokes.json), read off numbered stroke sheets; a test
// checks every kanji has strokes and every mark is a real stroke, and the
// render tool draws them all (tool/render_n5_test.dart, JFN8_ONLY).

MiripGroup _same(List<MiripKana> kanji, AppText tip) => MiripGroup(
  kinds: const [MiripKind.sameBody],
  rows: [kanji],
  tips: [tip],
);

MiripGroup _added(List<MiripItem> chain, AppText tip) => MiripGroup(
  kinds: const [MiripKind.added],
  rows: [chain],
  tips: [tip],
);

MiripKana _k(String kanji, [List<int> marks = const []]) =>
    MiripKana(kanji, [for (final m in marks) MiripMark(m)]);
""")
    out.append(f"/// The kanji groups ({len(GROUPS)}), well-known pairs first.")
    out.append("final miripKanji = <MiripGroup>[")
    for i, (kind, items, _, _) in enumerate(GROUPS, 1):
        parts = []
        for a, b in items:
            if a in ('<', '>'):
                left = ', left: true' if a == '<' else ''
                parts.append(f"MiripLink(MiripPart.{b}{left})")
            else:
                marks = ', [' + ', '.join(map(str, b)) + ']' if b else ''
                parts.append(f"_k('{a}'{marks})")
        fn = '_same' if kind == 'same' else '_added'
        out.append(f"  {fn}([{', '.join(parts)}], (l) => l.miripTipJ{i}),")
    out.append("];\n")
    (ROOT / 'lib/mirip/mirip_kanji.dart').write_text('\n'.join(out), encoding='utf-8', newline='\n')

    info = ["""// GENERATED by tool/mirip_kanji_gen.py with mirip_kanji.dart.

/// The lines under a kanji on a Mirip card: a common reading and a short
/// meaning ("matsu", "akhir"), taken from the decks' one-kanji words where
/// they have one.
class MiripKanjiInfo {
  const MiripKanjiInfo(this.romaji, this.id, this.en);

  final String romaji;
  final String id;
  final String en;

  /// The reading over the meaning in the app's language ("matsu",
  /// "akhir"): two short lines keep a chain of four kanji big.
  String caption(String languageCode) =>
      '$romaji\\n${languageCode == 'en' ? en : id}';
}

/// Every kanji of `miripKanji`.
const miripKanjiInfo = <String, MiripKanjiInfo>{"""]
    used = []
    for _, items, _, _ in GROUPS:
        for a, b in items:
            if a not in ('<', '>') and a not in used:
                used.append(a)
    missing = [k for k in used if k not in INFO]
    assert not missing, missing
    extra = [k for k in INFO if k not in used]
    assert not extra, extra
    for k in used:
        r, i, e = INFO[k]
        info.append(f"  '{k}': MiripKanjiInfo({dart_str(r)}, {dart_str(i)}, {dart_str(e)}),")
    info.append("};\n")
    (ROOT / 'lib/mirip/mirip_kanji_info.dart').write_text('\n'.join(info), encoding='utf-8', newline='\n')
    return used


def gen_arb():
    for lang in ('id', 'en'):
        p = ROOT / f'lib/l10n/app_{lang}.arb'
        d = json.loads(p.read_text(encoding='utf-8'))
        for key, idt, ent, desc, ph in TEXTS:
            d[key] = idt if lang == 'id' else ent
            if lang == 'en':
                meta = {'description': desc}
                if ph:
                    meta['placeholders'] = {k: {'type': v} for k, v in ph.items()}
                d['@' + key] = meta
        for i, (_, items, tid, ten) in enumerate(GROUPS, 1):
            key = f'miripTipJ{i}'
            d[key] = tid if lang == 'id' else ten
            if lang == 'en':
                names = ' / '.join(a for a, _ in items if a not in ('<', '>'))
                d['@' + key] = {'description': f'Tip of the look-alike kanji card {names} (writing sheet, Mirip tab).'}
        p.write_text(json.dumps(d, ensure_ascii=False, indent=2) + '\n', encoding='utf-8', newline='\n')


used = gen_dart()
gen_arb()
print(len(GROUPS), 'groups,', len(used), 'kanji')
