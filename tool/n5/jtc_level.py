"""Builds the word list of a JTC-only level (N4, N3: San's decision
2026-12-27, "N4 and N3 decks = JTC data only, deduplicated") from
tool/n5/sources/<level>_dictionary.json (Japan Tech Career).

  python3 tool/n5/jtc_level.py --level n4 [--src ~/jfn5_data]
      reads  tool/n5/sources/<level>_dictionary.json,
             tool/n5/<level>_config.py (topics, fixes, hand English),
             JMdict_e.gz (English meanings, word types)
      writes tool/n5/<level>_words.tsv (one row per card; the deck step of
             build_n5.py reads it) and tool/n5/<level>_report.md.

Rules (the same as the N5 merge, tool/n5/merge_n5.py):
  * kana/kanji cleaned (jtc.clean_entry, `・` alternatives -> "juga"),
    JTC typos fixed (config FIX by row order), a trailing する / な dropped
    when JMdict knows the short word (散歩する -> 散歩).
  * JTC's own duplicates are dropped: same kana + kanji = one card; a
    different meaning is joined with "; ".
  * Romaji always generated from the kana (romaji.py; phrases spelled in
    ROMAJI, particle は = wa, を = o).
  * English: config EN (by hand) or JMdict's first sense (1-3 glosses),
    looked up by kanji + kana, then by kana with the JTC spelling's kanji
    inside the JMdict spelling (せんたく機 -> 洗濯機), then by kana.
  * Shown in kana when JMdict says "usually written in kana" (like N5).
  * Topic: the config's hand lists (MOVE) first, then the JTC theme's
    topic (THEME_TOPIC); a theme mapped to None goes by word type.
"""
import argparse
import importlib
import json
import os
import re
import sys
from collections import defaultdict

sys.path.insert(0, os.path.dirname(__file__))
from jtc import (JMdict, clean_entry, clean_meaning, english,  # noqa: E402
                 is_kanji, romaji_of, split_example)
from merge_n5 import ROMAJI as N5_ROMAJI, strip_suffix  # noqa: E402
from romaji import to_hiragana  # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))
_UK = 'word usually written using kana alone'


def find(jm, kanji, kana):
    """(entry, senses): kanji + kana, then a JMdict spelling holding the
    JTC spelling's kanji in order (mixed spellings), then the kana."""
    ent, senses = jm.find(kanji, kana)
    if senses or not kanji:
        return ent, senses
    h = to_hiragana(kana.replace('～', ''))
    ks = [c for c in kanji if is_kanji(c)]
    for e in sorted(jm.by_kana.get(h, []), key=lambda e: not e['common']):
        for keb in e['kebs']:
            pos = 0
            ok = True
            for c in ks:
                pos = keb.find(c, pos)
                if pos < 0:
                    ok = False
                    break
                pos += 1
            if ok:
                return jm.find(keb, kana)
    return jm.find('', kana)


def topic_by_type(pos):
    """The word-type topic of a JMdict part of speech."""
    first = pos[0] if pos else ''
    if ('verb' in first and 'suru' not in first and 'noun' not in first) \
            or 'Ichidan' in first or 'Godan' in first:
        return 'kataKerja'
    if 'adjective' in first or 'keiyodoshi' in first \
            or 'adjectival nouns' in first:
        return 'kataSifat'
    return 'keterangan'


NL = chr(10)
_FURIGANA = re.compile(r'([\u4e00-\u9fff々〆ヶ]+)[(（]([\u3041-\u309f]+)[)）]')


def example_of(example):
    """(japanese, indonesian) of a JTC example. Two formats: the N5 one,
    "<sentence>（<translation>）", and about a third of the N4 list,
    "<sentence with readings: 相手(あいて)>", a line break, then the
    translation (in brackets or not: N3 has both). Readings in brackets
    are dropped (the card shows the
    sentence like the N5 ones; tapping the letters teaches them)."""
    e = (example or '').strip()
    if NL in e:
        ja, idn = e.split(NL, 1)
        idn = idn.strip()
        # N3: the translation on its own line keeps its brackets.
        if idn[:1] in '（(' and idn[-1:] in '）)':
            idn = idn[1:-1].strip()
        e = f'{ja.strip()}（{idn}）'
    e = _FURIGANA.sub(r'\1', e)
    x, xi = split_example(e)
    return x, xi.rstrip('（( ')


def build(level, src):
    cfg = importlib.import_module(f'{level}_config')
    jm = JMdict(os.path.join(src, 'JMdict_e.gz'))
    rows = json.load(open(os.path.join(HERE, 'sources',
                                       f'{level}_dictionary.json'),
                          encoding='utf-8'))['words']
    romaji_hand = {**N5_ROMAJI, **cfg.ROMAJI}
    seen = {}
    items, dups = [], []
    for row in rows:
        kana, kanji = cfg.FIX.get(row['order'], (row['kana'], row['kanji']))
        kana, kanji, also = clean_entry(kana, kanji)
        if (kanji or kana) not in cfg.KEEP_FORM:
            kana, kanji = strip_suffix(jm, kana, kanji)
        x, xi = example_of(row['example'])
        x, xi = cfg.EX_FIX.get(row['order'], (x, xi))
        xi = cfg.XI_FIX.get(x, xi)
        meaning = cfg.ID_FIX.get(row['order']) or clean_meaning(
            row['meaning_id'])
        key = (to_hiragana(kana), kanji)
        if key in seen:
            first = seen[key]
            dups.append((row['order'], kana, kanji, meaning, first['order']))
            if first['id'].lower() in meaning.lower():
                first['id'] = meaning
            elif meaning.lower() not in first['id'].lower():
                first['id'] += '; ' + meaning
            if not first['x'] and x:
                first['x'], first['xi'] = x, xi
            continue
        item = {'order': row['order'], 'kana': kana, 'kanji': kanji,
                'also': also, 'x': x, 'xi': xi, 'id': meaning,
                'theme': row['theme']}
        seen[key] = item
        items.append(item)

    kana_count = defaultdict(int)
    for it in items:
        kana_count[to_hiragana(it['kana'])] += 1
    cards, no_en, hand_en, kana_shown = [], [], [], []
    for it in items:
        kana, kanji = it['kana'], it['kanji']
        _, senses = find(jm, kanji, kana)
        pos = senses[0]['pos'] if senses else []
        written = kanji
        if (kanji and senses and _UK in senses[0]['misc']
                and kana_count[to_hiragana(kana)] == 1 and '～' not in kanji
                and kanji not in cfg.KEEP_KANJI):
            written = ''
            kana_shown.append((kanji, kana))
        word = written or kana
        godan_u = any("Godan verb with 'u' ending" in p for p in pos)
        en_hand = cfg.EN.get(f'{word}|{kana}') or cfg.EN.get(word)
        en = en_hand or ('' if '～' in word else english(senses))
        if not en:
            no_en.append(it)
        elif en_hand:
            hand_en.append((word, kana, en))
        topic = (cfg.MOVE.get(f'{word}|{kana}') or cfg.MOVE.get(word)
                 or cfg.THEME_TOPIC[it['theme']] or topic_by_type(pos))
        cards.append({
            'w': word, 'k': kana,
            'r': romaji_hand.get(to_hiragana(kana)) or romaji_hand.get(kana)
            or romaji_of(kana, split_last_u=godan_u),
            'a': it['also'], 't': topic, 'en': en, 'id': it['id'],
            'x': it['x'], 'xi': it['xi'], 'src': f"jtc:{it['order']}",
            'theme': it['theme'], 'pos': ', '.join(pos[:1]),
        })

    keys = defaultdict(list)
    for c in cards:
        keys[(c['w'], c['k'])].append(c)
    clash = [k for k, v in keys.items() if len(v) > 1]
    bad = [(c['w'], c['t']) for c in cards if c['t'] not in cfg.TOPICS]
    names = {c['w'] for c in cards} | {f"{c['w']}|{c['k']}" for c in cards}
    unused = (set(cfg.MOVE) | set(cfg.EN)) - names
    if clash or bad or unused:
        print('DUPLICATE KEYS', clash, 'BAD TOPIC', bad, 'UNUSED MOVE', unused)
        sys.exit(1)

    cards.sort(key=lambda c: (to_hiragana(c['k']).lstrip('～'), c['w']))
    cols = ['w', 'k', 'r', 'a', 't', 'en', 'id', 'x', 'xi', 'src']
    with open(os.path.join(HERE, f'{level}_words.tsv'), 'w',
              encoding='utf-8', newline='\n') as f:
        f.write('\t'.join(['word', 'kana', 'romaji', 'also', 'topic', 'en',
                           'id', 'example', 'example_id', 'source']) + '\n')
        for c in cards:
            f.write('\t'.join(c[k].replace('\t', ' ').replace('\n', '\\n')
                              for k in cols) + '\n')

    n5 = set()
    with open(os.path.join(HERE, 'n5_words.tsv'), encoding='utf-8') as f:
        next(f)
        for line in f:
            p = line.split('\t')
            n5.add((p[0], p[1]))
    also_n5 = [c for c in cards if (c['w'], c['k']) in n5]
    by_topic = {t: sum(1 for c in cards if c['t'] == t) for t in cfg.TOPICS}
    themes = defaultdict(lambda: defaultdict(int))
    for c in cards:
        themes[c['theme']][c['t']] += 1
    L = level.upper()
    with open(os.path.join(HERE, f'{level}_report.md'), 'w',
              encoding='utf-8', newline='\n') as f:
        f.write(f'# {L} deck from the JTC {L} list (Japan Tech Career)\n\n')
        f.write(f'Generated by `tool/n5/jtc_level.py --level {level}`. JTC '
                f'rows: {len(rows)}; JTC duplicates dropped: {len(dups)}; '
                f'cards: {len(cards)}; with an example: '
                f'{sum(1 for c in cards if c["x"])}; without English: '
                f'{len(no_en)}; English by hand: {len(hand_en)}; also in the '
                f'N5 deck (same word + kana): {len(also_n5)}.\n\n')
        f.write('Topics: ' + ', '.join(f'{t} {n}' for t, n in by_topic.items())
                + '\n\n')
        f.write('## JTC theme -> topics (cards)\n\n')
        for th, ts in themes.items():
            f.write(f'- {th}: ' + ', '.join(f'{t} {n}' for t, n in
                                           sorted(ts.items(), key=lambda x: -x[1]))
                    + '\n')
        f.write(f'\n## Data fixes ({len(cfg.FIX) + len(cfg.ID_FIX)})\n\n')
        for o, (k, j) in cfg.FIX.items():
            f.write(f'- #{o}: spelled {j or k} ({k})\n')
        for o, m in cfg.ID_FIX.items():
            f.write(f'- #{o}: meaning \"{m}\"\n')
        f.write(f'\n## JTC duplicates dropped ({len(dups)})\n\n'
                'The first row is kept; a different meaning is added to it '
                '(\"; \").\n\n')
        for o, kana, kanji, m, first in dups:
            f.write(f'- #{o} {kanji or kana} ({kana}) \"{m}\" = #{first}\n')
        f.write(f'\n## Without an English meaning ({len(no_en)})\n\n'
                'No JMdict entry: English mode shows the Indonesian.\n\n')
        for it in no_en:
            f.write(f"- {it['kanji'] or it['kana']} ({it['kana']}): {it['id']}\n")
        f.write(f'\n## English written by hand ({len(hand_en)})\n\n'
                'Phrases, and words whose first JMdict entry for the '
                'spelling is another word.\n\n')
        for word, kana, en in hand_en:
            f.write(f'- {word} ({kana}): {en}\n')
        f.write(f'\n## Shown in kana: JMdict \"usually written in kana\" '
                f'({len(kana_shown)})\n\n')
        f.write(', '.join(f'{k} ({r})' for k, r in kana_shown) + '\n')
        f.write(f'\n## Also in the N5 deck ({len(also_n5)})\n\n'
                'JTC lists them for this level too; the level keeps them '
                '(its own progress).\n\n')
        f.write(', '.join(f"{c['w']}" for c in also_n5) + '\n')
        f.write(f'\n## Cards ({len(cards)})\n\n')
        for c in cards:
            f.write(f"- {c['w']} ({c['k']}, {c['r']}) [{c['t']}] "
                    f"{c['id']} / {c['en'] or '-'}\n")
    print(f'{level}: rows {len(rows)}, cards {len(cards)}, dups {len(dups)}, '
          f'no English {len(no_en)}, hand English {len(hand_en)}, '
          f'kana-shown {len(kana_shown)}, also in N5 {len(also_n5)}')
    print(by_topic)
    return cards


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--level', default='n4')
    ap.add_argument('--src', default=os.path.expanduser('~/jfn5_data'))
    ap.add_argument('--dump', help='write the cards as JSON here (review)')
    a = ap.parse_args()
    cards = build(a.level, a.src)
    if a.dump:
        json.dump(cards, open(a.dump, 'w', encoding='utf-8'),
                  ensure_ascii=False, indent=0)


if __name__ == '__main__':
    main()
