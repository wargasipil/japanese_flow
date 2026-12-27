"""Kana -> Hepburn romaji with long-vowel macrons (gakkō, ōkii, okāsan,
kōhī), as most textbooks print it: "ei" and "ii" stay (sensei, oniisan),
"ou"/"oo" -> ō, "uu" -> ū, "aa" -> ā, "ee" -> ē, katakana ー lengthens the
vowel before it. ん is "n" ("n'" before a vowel or y), っ doubles the next
consonant ("tch" before ch).

`romaji(kana, split_last_u=False)`: True for godan verbs ending in -u
(思う omou, 吸う suu): their final う is the verb ending, not a long vowel.
"""

_BASE = {
    'あ': 'a', 'い': 'i', 'う': 'u', 'え': 'e', 'お': 'o',
    'か': 'ka', 'き': 'ki', 'く': 'ku', 'け': 'ke', 'こ': 'ko',
    'さ': 'sa', 'し': 'shi', 'す': 'su', 'せ': 'se', 'そ': 'so',
    'た': 'ta', 'ち': 'chi', 'つ': 'tsu', 'て': 'te', 'と': 'to',
    'な': 'na', 'に': 'ni', 'ぬ': 'nu', 'ね': 'ne', 'の': 'no',
    'は': 'ha', 'ひ': 'hi', 'ふ': 'fu', 'へ': 'he', 'ほ': 'ho',
    'ま': 'ma', 'み': 'mi', 'む': 'mu', 'め': 'me', 'も': 'mo',
    'や': 'ya', 'ゆ': 'yu', 'よ': 'yo',
    'ら': 'ra', 'り': 'ri', 'る': 'ru', 'れ': 're', 'ろ': 'ro',
    'わ': 'wa', 'を': 'o', 'ん': 'n',
    'が': 'ga', 'ぎ': 'gi', 'ぐ': 'gu', 'げ': 'ge', 'ご': 'go',
    'ざ': 'za', 'じ': 'ji', 'ず': 'zu', 'ぜ': 'ze', 'ぞ': 'zo',
    'だ': 'da', 'ぢ': 'ji', 'づ': 'zu', 'で': 'de', 'ど': 'do',
    'ば': 'ba', 'び': 'bi', 'ぶ': 'bu', 'べ': 'be', 'ぼ': 'bo',
    'ぱ': 'pa', 'ぴ': 'pi', 'ぷ': 'pu', 'ぺ': 'pe', 'ぽ': 'po',
    'ゔ': 'vu',
    'ぁ': 'a', 'ぃ': 'i', 'ぅ': 'u', 'ぇ': 'e', 'ぉ': 'o',
    'ゃ': 'ya', 'ゅ': 'yu', 'ょ': 'yo', 'ゎ': 'wa',
}

# Two-letter sounds (a kana + a small kana).
_PAIRS = {
    'きゃ': 'kya', 'きゅ': 'kyu', 'きょ': 'kyo',
    'しゃ': 'sha', 'しゅ': 'shu', 'しょ': 'sho', 'しぇ': 'she',
    'ちゃ': 'cha', 'ちゅ': 'chu', 'ちょ': 'cho', 'ちぇ': 'che',
    'にゃ': 'nya', 'にゅ': 'nyu', 'にょ': 'nyo',
    'ひゃ': 'hya', 'ひゅ': 'hyu', 'ひょ': 'hyo',
    'みゃ': 'mya', 'みゅ': 'myu', 'みょ': 'myo',
    'りゃ': 'rya', 'りゅ': 'ryu', 'りょ': 'ryo',
    'ぎゃ': 'gya', 'ぎゅ': 'gyu', 'ぎょ': 'gyo',
    'じゃ': 'ja', 'じゅ': 'ju', 'じょ': 'jo', 'じぇ': 'je',
    'びゃ': 'bya', 'びゅ': 'byu', 'びょ': 'byo',
    'ぴゃ': 'pya', 'ぴゅ': 'pyu', 'ぴょ': 'pyo',
    'ふぁ': 'fa', 'ふぃ': 'fi', 'ふぇ': 'fe', 'ふぉ': 'fo',
    'てぃ': 'ti', 'でぃ': 'di', 'とぅ': 'tu', 'どぅ': 'du',
    'うぃ': 'wi', 'うぇ': 'we', 'うぉ': 'wo',
    'ゔぁ': 'va', 'ゔぃ': 'vi', 'ゔぇ': 've', 'ゔぉ': 'vo',
    'つぁ': 'tsa', 'いぇ': 'ye',
}

_MACRON = {'a': 'ā', 'i': 'ī', 'u': 'ū', 'e': 'ē', 'o': 'ō'}


def to_hiragana(text):
    return ''.join(
        chr(ord(c) - 0x60) if 0x30A1 <= ord(c) <= 0x30F6 else c for c in text)


def _syllables(kana):
    """(romaji, is_long_mark) per sound."""
    h = to_hiragana(kana)
    out = []
    i = 0
    while i < len(h):
        c = h[i]
        if c == 'ー':
            out.append(('ー', True))
            i += 1
            continue
        if h[i:i + 2] in _PAIRS:
            out.append((_PAIRS[h[i:i + 2]], False))
            i += 2
            continue
        if c not in _BASE and c != 'っ':
            raise ValueError(f'no romaji for {c!r} in {kana!r}')
        out.append(('っ' if c == 'っ' else _BASE[c], False))
        i += 1
    return out


def romaji(kana, split_last_u=False):
    syl = [s for s, _ in _syllables(kana)]
    res = []
    for i, s in enumerate(syl):
        if s == 'っ':
            nxt = syl[i + 1] if i + 1 < len(syl) else ''
            res.append('t' if nxt.startswith('ch') else nxt[:1])
            continue
        if s == 'ー':
            last = res[-1] if res else ''
            if last and last[-1] in _MACRON:
                res[-1] = last[:-1] + _MACRON[last[-1]]
            continue
        if s == 'n':
            nxt = syl[i + 1] if i + 1 < len(syl) else ''
            res.append("n'" if nxt[:1] in ('a', 'i', 'u', 'e', 'o', 'y') else 'n')
            continue
        res.append(s)
    # Long vowels: a vowel-only syllable after a syllable ending in the
    # matching vowel ("ou", "oo", "uu", "aa", "ee"; never "ei", "ii").
    out = []
    last_index = len(res) - 1
    for i, s in enumerate(res):
        prev = out[-1] if out else ''
        if (s in ('u', 'o', 'a', 'e') and prev and prev[-1] in 'aeiou'
                and not (split_last_u and i == last_index and s == 'u')):
            v = prev[-1]
            if (v == 'o' and s in ('u', 'o')) or (v == s and v in 'uae'):
                out[-1] = prev[:-1] + _MACRON[v]
                continue
        out.append(s)
    return ''.join(out)


if __name__ == '__main__':
    tests = {
        'がっこう': 'gakkō', 'せんせい': 'sensei', 'おおきい': 'ōkii',
        'おかあさん': 'okāsan', 'おにいさん': 'oniisan', 'コーヒー': 'kōhī',
        'きょう': 'kyō', 'しんぶん': 'shinbun', 'きんえん': "kin'en",
        'マッチ': 'matchi', 'ちょっと': 'chotto', 'フィルム': 'firumu',
        'おねえさん': 'onēsan', 'ええ': 'ē', 'とお': 'tō', 'じゃあ': 'jā',
        'テープ': 'tēpu', 'ビール': 'bīru', 'ほんや': "hon'ya",
    }
    for k, v in tests.items():
        assert romaji(k) == v, (k, romaji(k), v)
    assert romaji('おもう', split_last_u=True) == 'omou'
    assert romaji('すう', split_last_u=True) == 'suu'
    assert romaji('いう', split_last_u=True) == 'iu'
    print('romaji ok')
