"""Builds the N5 Flashcard deck (assets/n5/) from public data.

Sources (downloaded into --src, not committed):
  * smk_n5.csv: Jonathan Waller's JLPT N5 list (tanos.co.uk, CC BY) with
    JMdict ids, from github.com/stephenmk/yomitan-jlpt-vocab
    (original_data/n5.csv). tanos.co.uk itself no longer resolves.
  * jlpt-voc-4.utf: the old official 4級 list (Test Content Specification,
    1994), from www.thbz.org/kanjimots/ (cross-check only).
  * JMdict_e.gz: JMdict (EDRDG, CC BY-SA 4.0), ftp.edrdg.org/pub/Nihongo/.
  * kanjivg.xml.gz: KanjiVG (CC BY-SA 3.0), github.com/KanjiVG/kanjivg
    releases (kanjivg-<date>.xml.gz).

Steps:
  python3 tool/n5/build_n5.py base --src ~/jfn5_data
      -> tool/n5/n5_base.json (word, kana, romaji, JMdict senses) and
         tool/n5/n5_crosscheck.md (Tanos vs old 4級).
  (tool/n5/n5_meanings.tsv: topic, short English, Indonesian, note per
   word; written by hand from n5_base.json.)
  python3 tool/n5/build_n5.py deck --src ~/jfn5_data
      -> assets/n5/deck.json + assets/n5/strokes.json (KanjiVG strokes of
         every kanji and every kana in the deck that
         assets/kana_strokes.json lacks, e.g. small kana).
"""
import argparse
import csv
import gzip
import json
import os
import re
import sys
import xml.etree.ElementTree as ET

sys.path.insert(0, os.path.dirname(__file__))
from romaji import romaji, to_hiragana  # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))
APP = os.path.dirname(os.path.dirname(HERE))

# Tanos rows that are another spelling/reading of a word already in the
# deck: dropped, the meaning mentions the other reading where it matters.
DROP = {
    ('行く', 'ゆく'): 'variant reading of 行く (いく kept)',
    ('河', 'かわ'): 'same word as 川 (kept)',
    ('九', 'く'): 'second reading of 九 (きゅう kept, meaning notes く)',
    ('四', 'し'): 'second reading of 四 (よん kept, meaning notes し)',
    ('七', 'しち'): 'second reading of 七 (なな kept, meaning notes しち)',
    ('毎月', 'まいげつ'): 'formal reading of 毎月 (まいつき kept)',
    ('毎年', 'まいねん'): 'formal reading of 毎年 (まいとし kept)',
    ('', 'じゃ'): 'short form of じゃあ (kept)',
    ('始め', 'はじめ'): 'other spelling of 初め (kept)',
    ('円い', 'まるい'): 'other spelling of 丸い (kept)',
    ('観る', 'みる'): 'other spelling of 見る (kept)',
}

# Old 4級 words that Tanos' N5 list lacks but every N5 textbook teaches
# (lesson 1-25 of Minna no Nihongo / Genki I): added, with the reason.
ADD = [
    ('', 'ああ', 'old 4級; basic interjection'),
    ('', 'うち', 'old 4級; "my home", used beside いえ'),
    ('顔', 'かお', 'old 4級; body word taught with 目, 口, 耳'),
    ('父', 'ちち', 'old 4級; "my father", pairs with お父さん'),
    ('母', 'はは', 'old 4級; "my mother", pairs with お母さん'),
    ('平仮名', 'ひらがな', 'old 4級; the app teaches it'),
    ('片仮名', 'かたかな', 'old 4級; the app teaches it'),
    ('', 'どんな', 'old 4級; question word (どんな人)'),
    ('', 'そう', 'old 4級; そうです / そうですか'),
    ('', 'もしもし', 'old 4級; phone greeting'),
    ('', 'もちろん', 'old 4級; common adverb'),
    ('本当に', 'ほんとうに', 'old 4級; adverb beside 本当'),
    ('', 'たいてい', 'old 4級; frequency adverb'),
    ('', 'かぶる', 'old 4級; "to wear (a hat)", one of the wear verbs'),
    ('', 'ない', 'old 4級; "there is not", the negative of ある'),
    ('家内', 'かない', 'old 4級; "my wife" (family words)'),
    ('ご主人', 'ごしゅじん', 'old 4級; "your husband" (family words)'),
]

# Usually written in kana, but two N5 words share the kana (居る / 要る
# いる): keep the kanji of the second so the cards differ.
KEEP_KANJI = {'要る'}

# Old okurigana / 御 spellings in Tanos -> what today's textbooks print.
RESPELL = {
    '終る': '終わる', '曲る': '曲がる', '御飯': 'ご飯', '昼御飯': '昼ご飯',
    '晩御飯': '晩ご飯', '朝御飯': '朝ご飯',
}

_UK = 'word usually written using kana alone'
_BAD_KANJI = ('rarely used kanji form', 'irregular kanji usage',
              'out-dated kanji', 'search-only kanji form', 'ateji')


def is_kanji(c):
    o = ord(c)
    return 0x4E00 <= o <= 0x9FFF or 0x3400 <= o <= 0x4DBF or c == '々'


def load_jmdict(path, seqs, adds=()):
    """Entries by seq, plus for each (kanji, kana) of [adds] the best
    matching entry (common words first), under the key (kanji, kana)."""
    ents = {}
    best = {}
    want = {(k, r) for k, r, _ in adds}
    for _, el in ET.iterparse(gzip.open(path), events=('end',)):
        if el.tag != 'entry':
            continue
        seq = int(el.findtext('ent_seq'))
        keep = seq in seqs
        rebs = {r.findtext('reb') for r in el.findall('r_ele')}
        kebs = {k.findtext('keb') for k in el.findall('k_ele')}
        common = bool(el.findall('r_ele/re_pri') or el.findall('k_ele/ke_pri'))
        for k, r in want:
            if r in rebs and (k in kebs if k else True):
                score = (common, bool(k) or not kebs)
                if (k, r) not in best or score > best[(k, r)][0]:
                    best[(k, r)] = (score, el)
                    keep = True
        if seq in seqs:
            ents[seq] = el
        if not keep:
            el.clear()
    for key, (_, el) in best.items():
        ents[key] = el
    return ents


def senses_of(entry, kana, kanji):
    """The entry's senses that apply to this spelling: [(pos, misc, glosses)]."""
    out = []
    pos = []
    for s in entry.findall('sense'):
        stagk = [x.text for x in s.findall('stagk')]
        stagr = [x.text for x in s.findall('stagr')]
        p = [x.text for x in s.findall('pos')]
        if p:
            pos = p  # pos carries over to following senses
        if stagk and kanji not in stagk:
            continue
        if stagr and kana not in stagr:
            continue
        out.append({
            'pos': pos,
            'misc': [x.text for x in s.findall('misc')],
            'gloss': [g.text for g in s.findall('gloss')],
        })
    return out


def pick_kanji(entry, tanos_kanji, kana):
    """Tanos' spelling unless JMdict marks it rare/irregular; then the first
    common spelling that has this reading."""
    kes = []
    for k in entry.findall('k_ele'):
        inf = ' '.join(i.text for i in k.findall('ke_inf'))
        kes.append((k.findtext('keb'), inf))
    restr = {}
    for r in entry.findall('r_ele'):
        if r.findtext('reb') == to_hiragana(kana) or r.findtext('reb') == kana:
            restr = {x.text for x in r.findall('re_restr')}
    bad = dict(kes)
    if tanos_kanji in bad and not any(b in bad[tanos_kanji] for b in _BAD_KANJI):
        return tanos_kanji
    for keb, inf in kes:
        if any(b in inf for b in _BAD_KANJI):
            continue
        if restr and keb not in restr:
            continue
        return keb
    return tanos_kanji


def cmd_base(src):
    rows = list(csv.DictReader(open(os.path.join(src, 'smk_n5.csv'),
                                    encoding='utf-8')))
    ents = load_jmdict(os.path.join(src, 'JMdict_e.gz'),
                       {int(r['jmdict_seq']) for r in rows}, ADD)
    for k, r, _ in ADD:
        if (k, r) not in ents:
            sys.exit(f'no JMdict entry for added word {k} {r}')
        e = ents[(k, r)]
        rows.append({'jmdict_seq': e.findtext('ent_seq'), 'kana': r,
                     'kanji': k, 'waller_definition': '(added)'})
        ents[int(e.findtext('ent_seq'))] = e
    words, dropped, respelled, kana_usual = [], [], [], []
    seen = set()
    for r in rows:
        kana, kanji = r['kana'], r['kanji']
        if (kanji, kana) in DROP:
            dropped.append((kanji, kana, DROP[(kanji, kana)]))
            continue
        e = ents[int(r['jmdict_seq'])]
        written = kanji
        if kanji:
            better = RESPELL.get(kanji) or pick_kanji(e, kanji, kana)
            if better != kanji:
                respelled.append((kanji, better, kana))
                written = better
        senses = senses_of(e, kana, written)
        if (written and senses and _UK in senses[0]['misc']
                and written not in KEEP_KANJI):
            kana_usual.append((written, kana))
            written = ''
        word = written or kana
        if (word, kana) in seen:
            dropped.append((word, kana, 'duplicate after respelling'))
            continue
        seen.add((word, kana))
        godan_u = any("Godan verb with 'u' ending" in p
                      for s in senses[:1] for p in s['pos'])
        words.append({
            'no': len(words) + 1,
            'seq': int(r['jmdict_seq']),
            'word': word,
            'kanji': written,
            'kana': kana,
            'romaji': romaji(kana, split_last_u=godan_u),
            'tanos': r['waller_definition'],
            'pos': senses[0]['pos'] if senses else [],
            'senses': [s['gloss'] for s in senses[:5]],
        })
    json.dump(words, open(os.path.join(HERE, 'n5_base.json'), 'w',
                          encoding='utf-8'), ensure_ascii=False, indent=1)

    # Cross-check with the old official 4級 list.
    old = []
    for line in open(os.path.join(src, 'jlpt-voc-4.utf'), encoding='utf-8'):
        line = line.strip().lstrip('\ufeff')
        if not line or line.startswith('#'):
            continue
        parts = line.split()
        if len(parts) >= 2 and not parts[1].startswith('（'):
            old.append((parts[0], parts[1]))
        else:
            old.append(('', parts[0]))
    kana_set = {to_hiragana(w['kana']) for w in words}
    word_set = {w['kanji'] for w in words if w['kanji']}
    not_in_n5 = [(k, r) for k, r in old
                 if to_hiragana(r) not in kana_set and k not in word_set]
    old_kana = {to_hiragana(r) for _, r in old} | {k for k, _ in old}
    not_in_old = [w for w in words if to_hiragana(w['kana']) not in old_kana
                  and w['kanji'] not in old_kana]
    with open(os.path.join(HERE, 'n5_crosscheck.md'), 'w',
              encoding='utf-8') as f:
        f.write('# N5 deck: Tanos N5 vs the old official 4級 list\n\n')
        f.write(f'Tanos N5 rows: {len(rows)}; deck words: {len(words)}; '
                f'old 4級 entries: {len(old)}.\n\n')
        f.write(f'## Dropped Tanos rows ({len(dropped)})\n\n')
        for k, r, why in dropped:
            f.write(f'- {k or r} {r}: {why}\n')
        f.write(f'\n## Added from old 4級 ({len(ADD)})\n\n')
        for k, r, why in ADD:
            f.write(f'- {k or r} {r}: {why}\n')
        f.write(f'\n## Respelled to the common JMdict form ({len(respelled)})\n\n')
        for a, b, r in respelled:
            f.write(f'- {a} -> {b} ({r})\n')
        f.write(f'\n## Shown in kana: JMdict "usually written in kana" '
                f'({len(kana_usual)})\n\n')
        f.write(', '.join(f'{k} ({r})' for k, r in kana_usual) + '\n')
        f.write(f'\n## In old 4級, still not in the deck ({len(not_in_n5)})\n\n'
                'Mostly counters and affixes (~円, ~枚, お~), which Tanos '
                'leaves out of word lists, and rarer family terms.\n\n')
        f.write(', '.join(f'{k} {r}'.strip() for k, r in not_in_n5) + '\n')
        f.write(f'\n## In the deck, not in old 4級 ({len(not_in_old)})\n\n')
        f.write(', '.join(f"{w['word']} ({w['kana']})" for w in not_in_old)
                + '\n')
    print(f'base: {len(words)} words, dropped {len(dropped)}, respelled '
          f'{len(respelled)}, kana-usual {len(kana_usual)}, old-only '
          f'{len(not_in_n5)}, deck-only {len(not_in_old)}')


TOPICS = [
    'angka', 'waktu', 'keluarga', 'orang', 'tubuh', 'makanan', 'tempat',
    'alam', 'benda', 'kegiatan', 'kataKerja', 'kataSifat', 'kataTunjuk',
    'keterangan', 'ungkapan', 'lainnya',
]

# Every small kana gets strokes, also the ones no word uses yet.
SMALL_KANA = 'っゃゅょぁぃぅぇぉッャュョァィゥェォ'


def load_kanjivg(path, chars):
    """{char: [svg path d, ...]} in writing order, for the base variant."""
    want = {f'kvg:kanji_{ord(c):05x}': c for c in chars}
    out = {}
    for _, el in ET.iterparse(gzip.open(path), events=('end',)):
        if el.tag != 'kanji':
            continue
        c = want.get(el.get('id'))
        if c is not None:
            paths = []
            for p in el.iter('path'):
                m = re.search(r'-s(\d+)$', p.get('id', ''))
                paths.append((int(m.group(1)) if m else len(paths) + 1,
                              p.get('d')))
            out[c] = [d for _, d in sorted(paths)]
        el.clear()
    return out


def cmd_deck(src):
    base = json.load(open(os.path.join(HERE, 'n5_base.json'), encoding='utf-8'))
    rows = {}
    with open(os.path.join(HERE, 'n5_meanings.tsv'), encoding='utf-8') as f:
        for r in csv.DictReader(f, delimiter='\t'):
            rows[(r['word'], r['kana'])] = r
    deck = []
    problems = []
    for w in base:
        r = rows.get((w['word'], w['kana']))
        if r is None:
            problems.append(f"no meaning row: {w['word']} {w['kana']}")
            continue
        if r['topic'] not in TOPICS:
            problems.append(f"bad topic {r['topic']!r}: {w['word']}")
        for key in ('en', 'id'):
            if not r[key].strip():
                problems.append(f'no {key}: {w["word"]}')
        deck.append({
            'w': w['word'], 'k': w['kana'], 'r': w['romaji'],
            't': r['topic'], 'en': r['en'].strip(), 'id': r['id'].strip(),
        })
    extra = set(rows) - {(w['word'], w['kana']) for w in base}
    problems += [f'meaning row not in base: {k}' for k in sorted(extra)]
    if problems:
        print('\n'.join(problems))
        sys.exit(1)
    os.makedirs(os.path.join(APP, 'assets', 'n5'), exist_ok=True)
    with open(os.path.join(APP, 'assets', 'n5', 'deck.json'), 'w',
              encoding='utf-8') as f:
        json.dump({'topics': TOPICS, 'words': deck}, f, ensure_ascii=False,
                  separators=(',', ':'))
    kana_have = set(json.load(open(os.path.join(APP, 'assets',
                                                'kana_strokes.json'),
                                   encoding='utf-8')))
    chars = set(SMALL_KANA) - kana_have
    for w in deck:
        for c in w['w'] + w['k']:
            if c == 'ー':
                continue
            if is_kanji(c) or c not in kana_have:
                chars.add(c)
    strokes = load_kanjivg(os.path.join(src, 'kanjivg.xml.gz'), chars)
    missing = sorted(chars - set(strokes))
    if missing:
        print('no KanjiVG strokes for', ''.join(missing))
        sys.exit(1)
    with open(os.path.join(APP, 'assets', 'n5', 'strokes.json'), 'w',
              encoding='utf-8') as f:
        json.dump({c: strokes[c] for c in sorted(strokes)}, f,
                  ensure_ascii=False, separators=(',', ':'))
    kanji = [c for c in strokes if is_kanji(c)]
    by_topic = {t: sum(1 for w in deck if w['t'] == t) for t in TOPICS}
    print(f'deck: {len(deck)} words, {len(kanji)} kanji, '
          f'{len(strokes) - len(kanji)} extra kana; topics {by_topic}')


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('step', choices=['base', 'deck'])
    ap.add_argument('--src', default=os.path.expanduser('~/jfn5_data'))
    a = ap.parse_args()
    cmd_base(a.src) if a.step == 'base' else cmd_deck(a.src)


if __name__ == '__main__':
    main()
