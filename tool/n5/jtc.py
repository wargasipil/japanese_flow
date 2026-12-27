"""Shared helpers for the JTC word lists (tool/n5/sources/n?_dictionary.json,
Japan Tech Career, japantechcareer.com): cleaning the kana/kanji fields,
splitting the example sentences, tidying the Indonesian meanings, and the
JMdict lookups for English meanings and word types.

Used by tool/n5/merge_n5.py (N5: our list + JTC) and the N4/N3 builders.
"""
import gzip
import re
import xml.etree.ElementTree as ET

from romaji import romaji, to_hiragana

_OPEN = '(（'
_CLOSE = ')）'


def is_kanji(c):
    o = ord(c)
    return 0x4E00 <= o <= 0x9FFF or 0x3400 <= o <= 0x4DBF or c == '々'


def is_kana(c):
    return 0x3041 <= ord(c) <= 0x30FF


def _unwrap(text, drop_tail=True):
    """Removes optional parts: a trailing （する）/（な）/（さん）/（と）/
    （など） is dropped (the card shows the core word), any other
    parenthesised part is kept without its brackets（（お）かね -> おかね,
    （でんわを）かける -> でんわをかける）."""
    text = text.strip()
    if drop_tail:
        text = re.sub(r'[（(](する|な|さん|と|など)[)）]$', '', text)
    return re.sub(r'[（()）]', '', text).replace(' ', '').replace('\u3000', '')


def split_alts(text):
    return [t for t in re.split(r'[・/／]', text) if t.strip()]


def clean_entry(kana, kanji):
    """(kana, kanji or '', also) from the JTC fields. Alternatives after
    ・ (よん・し, 書く・描く) are kept as `also`; "-" kanji means none; a
    ～ in the kana is mirrored in the kanji (～じん / 人 -> ～人)."""
    kalts = [_unwrap(k) for k in split_alts(kana)]
    jalts = [_unwrap(k) for k in split_alts(kanji or '')]
    jalts = ['' if k in ('-', '－') else k for k in jalts]
    kana1 = kalts[0]
    kanji1 = jalts[0] if jalts else ''
    if kanji1 and '～' not in kanji1:
        if kana1.startswith('～'):
            kanji1 = '～' + kanji1
        elif kana1.endswith('～'):
            kanji1 = kanji1 + '～'
    if kanji1 and not any(is_kanji(c) for c in kanji1):
        kanji1 = ''  # e.g. "CD": no kanji
    also = []
    for i, k in enumerate(kalts[1:], 1):
        j = jalts[i] if i < len(jalts) else ''
        also.append(f'{k} ({j})' if j and j != k else k)
    for j in jalts[len(kalts):]:
        also.append(j)
    return kana1, kanji1, ', '.join(also)


def romaji_of(kana, split_last_u=False):
    """Romaji for a kana field that may hold ～ and 、 (～じん -> ~jin)."""
    parts = re.split(r'(～|、)', kana)
    out = []
    for p in parts:
        if p == '～':
            out.append('~')
        elif p == '、':
            out.append(', ')
        elif p:
            out.append(romaji(p, split_last_u=split_last_u))
    return ''.join(out).strip()


def split_example(example):
    """(japanese, indonesian) of "<sentence>（<translation>）". The
    translation starts at the first bracket followed by a Latin letter (so
    Japanese brackets inside the sentence stay). ①② parts go on their own
    lines. No translation -> ''."""
    e = (example or '').strip()
    cut = None
    for m in re.finditer(r'[(（]', e):
        rest = e[m.end():].lstrip(' \u3000')
        if rest and (rest[0].isascii() and (rest[0].isalpha() or rest[0] in '"\'')
                     or rest[0] in '①②③'
                     or re.match(r'\d[\d.,]*\s*[A-Za-z]', rest)):
            if rest[0] in '①②③' and not re.match(r'[①②③][\s\u3000]*[A-Za-z]', rest):
                continue
            cut = m.start()
            break
    if cut is None:
        ja, idn = e, ''
    else:
        ja = e[:cut]
        idn = e[cut + 1:].strip()
        if idn and idn[-1] in _CLOSE:
            idn = idn[:-1]
    ja = re.sub(r'[ \u3000]+', ' ', ja).strip()
    idn = re.sub(r'\s+', ' ', idn).strip()
    idn = idn.replace('？', '?').replace('！', '!')

    def lines(t):
        t = re.sub(r'\s*([②③④])\s*', r'\n\1', t)
        t = re.sub(r'([①②③④])[\s\u3000]+', r'\1', t)
        return t.strip()
    return lines(ja), lines(idn)


# Words that keep their capital letter in a meaning.
PROPER = {
    'Jepang', 'Indonesia', 'Inggris', 'Cina', 'China', 'Tiongkok', 'Amerika',
    'Korea', 'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', "Jum'at", 'Sabtu',
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus',
    'September', 'Oktober', 'November', 'Desember', 'Tokyo', 'Kyoto', 'Osaka',
    'Miller', 'Jhon', 'Fuji', 'Prancis', 'Perancis', 'Jerman', 'Eropa', 'Asia',
    'Thailand', 'Vietnam', 'Filipina', 'India', 'Tuhan', 'Anda', 'Natal',
    'Islam', 'Kristen', 'Buddha', 'Shinto', 'Golden', 'Week', 'Lebaran',
    'Idul', 'Fitri', 'Arab', 'Spanyol', 'Rusia', 'Italia', 'Brasil', 'Mesir',
    'Nepal', 'Narita', 'Ueno', 'Asakusa', 'Shinjuku', 'Akihabara', 'Haneda',
    'Shibuya', 'Ginza', 'Hokkaido', 'Okinawa', 'Nara', 'Yokohama', 'Kobe',
    'Nagoya', 'Malaysia', 'Singapura', 'Australia', 'Kanada', 'Meksiko',
    'Myanmar', 'Kamboja', 'Laos', 'Mongolia', 'Taiwan', 'Bali', 'Jakarta',
    'Kenya', 'Swiss', 'Turki', 'Brazil', 'Kanazawa', 'Kamakura', 'Sapporo',
    'Sendai', 'Nagasaki', 'Nikko', 'Hiroshima', 'Fukuoka', 'Natal', 'Baru',
}


def clean_meaning(text):
    """Lower-case first letters (except proper nouns and abbreviations),
    half-width brackets, tidy spaces: "Memakai （Topi）" -> "memakai (topi)"."""
    t = (text or '').strip()
    t = t.replace('（', '(').replace('）', ')').replace('，', ',').replace('？', '?')
    t = re.sub(r'\s*,\s*', ', ', t)
    t = re.sub(r'\s*;\s*', '; ', t)
    t = re.sub(r'\(\s+', '(', t)
    t = re.sub(r'\s+\)', ')', t)
    t = re.sub(r'(\S)\(', r'\1 (', t)
    t = re.sub(r'\s+', ' ', t).strip()

    def low(m):
        w = m.group(0)
        if w in PROPER or (len(w) > 1 and w.isupper()):
            return w
        return w[0].lower() + w[1:]
    return re.sub(r"[A-Za-z][A-Za-z'\-]*", low, t)


class JMdict:
    """JMdict_e (EDRDG, CC BY-SA 4.0) indexed by spelling and reading."""

    def __init__(self, path):
        self.by_pair = {}
        self.by_kana = {}
        for _, el in ET.iterparse(gzip.open(path), events=('end',)):
            if el.tag != 'entry':
                continue
            kebs = [k.findtext('keb') for k in el.findall('k_ele')]
            rebs = [r.findtext('reb') for r in el.findall('r_ele')]
            common = bool(el.findall('r_ele/re_pri') or el.findall('k_ele/ke_pri'))
            senses = []
            pos = []
            for s in el.findall('sense'):
                p = [x.text for x in s.findall('pos')]
                if p:
                    pos = p
                senses.append({
                    'stagk': [x.text for x in s.findall('stagk')],
                    'stagr': [x.text for x in s.findall('stagr')],
                    'pos': pos,
                    'misc': [x.text for x in s.findall('misc')],
                    'gloss': [g.text for g in s.findall('gloss')],
                })
            ent = {'kebs': kebs, 'rebs': rebs, 'common': common,
                   'senses': senses}
            for r in rebs:
                self.by_kana.setdefault(to_hiragana(r), []).append(ent)
                for k in kebs:
                    self.by_pair.setdefault((k, to_hiragana(r)), []).append(ent)
            el.clear()

    def find(self, kanji, kana):
        """(entry, senses for this spelling) or (None, [])."""
        h = to_hiragana(kana.replace('～', ''))
        k = kanji.replace('～', '') if kanji else ''
        cands = self.by_pair.get((k, h), []) if k else []
        if not cands:
            cands = [e for e in self.by_kana.get(h, [])
                     if not k and (not e['kebs'] or e['common'])]
            # A kana-only word: prefer entries written in kana.
            cands.sort(key=lambda e: (not e['common'], bool(e['kebs'])))
        else:
            cands = sorted(cands, key=lambda e: not e['common'])
        if not cands:
            return None, []
        e = cands[0]
        out = [s for s in e['senses']
               if (not s['stagk'] or k in s['stagk'])
               and (not s['stagr'] or h in [to_hiragana(x) for x in s['stagr']])]
        return e, out


def english(senses, limit=3):
    """The first sense's first 1-3 glosses, short."""
    if not senses:
        return ''
    gl = [g for g in senses[0]['gloss'] if g]
    out = []
    for g in gl[:limit]:
        if out and len(', '.join(out + [g])) > 40:
            break
        out.append(g)
    return ', '.join(out)
