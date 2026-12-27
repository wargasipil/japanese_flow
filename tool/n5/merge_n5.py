"""Merges the JTC N5 list (tool/n5/sources/n5_dictionary.json) into our N5
deck (San's pick "a", 2026-12-27: keep our 690 words exactly, add every JTC
word we lack).

  python3 tool/n5/merge_n5.py [--src ~/jfn5_data]
      reads  tool/n5/n5_base.json + n5_meanings.tsv (our 690),
             tool/n5/sources/n5_dictionary.json (JTC, 1146 rows),
             JMdict_e.gz (English meanings, word types)
      writes tool/n5/n5_words.tsv (the merged deck, one row per card; the
             deck step of build_n5.py reads it) and
             tool/n5/n5_merge_report.md (matches, kana-only checks, new
             words, JTC duplicates, words without English).

Rules:
  * Our words keep word, kana, romaji, topic hint, en and id (the saved
    progress uses `word|kana`). A JTC row matching one of ours by kana +
    kanji (or kana-only, checked by hand below) only adds its example
    sentence (the first one) and its alternatives ("juga").
  * A new JTC word: kana/kanji cleaned (jtc.clean_entry), romaji generated
    from the kana, Indonesian meaning from JTC (tidied), English from
    JMdict (first sense, 1-3 glosses; none -> empty, the app shows the
    Indonesian), shown in kana when JMdict says "usually written in kana"
    (unless another card shares that kana).
  * Topics: the 21 merged topics below; ours start from their old topic,
    JTC words from their JTC theme and their word type, then the hand
    overrides in TOPIC.
"""
import argparse
import csv
import json
import os
import re
import sys
from collections import defaultdict

sys.path.insert(0, os.path.dirname(__file__))
from jtc import (JMdict, clean_entry, clean_meaning, english,  # noqa: E402
                 is_kanji, romaji_of, split_example)
from romaji import to_hiragana  # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))

# The 21 merged N5 topics (ids stable: they are stored names).
TOPICS = [
    'ungkapan', 'orang', 'keluarga', 'tubuh', 'makanan', 'rumah', 'tempat',
    'perjalanan', 'belanja', 'sekolah', 'pekerjaan', 'hobi', 'pakaian',
    'alam', 'waktu', 'angka', 'benda', 'kataKerja', 'kataSifat',
    'kataTunjuk', 'keterangan',
]

# Our old 16 topics -> the merged set (hand overrides below win).
OLD_TOPIC = {
    'angka': 'angka', 'waktu': 'waktu', 'keluarga': 'keluarga',
    'orang': 'orang', 'tubuh': 'tubuh', 'makanan': 'makanan',
    'tempat': 'tempat', 'alam': 'alam', 'benda': 'benda',
    'kegiatan': 'hobi', 'kataKerja': 'kataKerja', 'kataSifat': 'kataSifat',
    'kataTunjuk': 'kataTunjuk', 'keterangan': 'keterangan',
    'ungkapan': 'ungkapan', 'lainnya': 'keterangan',
}

# JTC theme -> the situation topic its nouns go to.
THEME_TOPIC = {
    'Cuaca': 'alam', 'Kesehatan': 'tubuh', 'Kediaman': 'rumah',
    'Perjalanan dan Arah': 'perjalanan', 'Hari Libur': 'hobi',
    'Hari dan Tanggal': 'waktu', 'Hadiah': 'belanja',
    'Transaksi (barang)': 'belanja', 'Transaksi uang': 'belanja',
    'Berbelanja': 'belanja', 'Perkenalan Diri': 'orang', 'Hobi': 'hobi',
    'Aktivitas Makan': 'makanan', 'Kota': 'tempat', 'Bermain': 'hobi',
    'Memakai Pakaian': 'pakaian', 'Pekerjaan': 'pekerjaan',
    'Karakter Orang': 'orang', 'Belajar': 'sekolah',
}

# JTC rows that share a kana with one of our words but are another word
# (checked by hand): added as new cards. Order -> reason.
NOT_SAME = {
    193: 'れい 例 (example) is not 零 (zero)',
    217: 'かみ 髪 (hair) is not 紙 (paper)',
    407: 'とまる 泊まる (stay overnight) is not 止まる (stop)',
    689: 'おく 億 (hundred million) is not 置く (put)',
    746: 'かえる "mengubah" = 変える, not 帰る (return)',
    913: 'かえる 変える (change) is not 帰る (return)',
}

# JTC field fixes by order (kana, kanji) before cleaning.
FIX = {
    746: ('かえる', '変える'),
    734: ('エーティーエム', None),
    176: ('シーディー', None),
}
# Typos in JTC's spelling: (kana, kanji) as JTC has it -> fixed.
SPELL = {
    ('じゅうに', '十に'): ('じゅうに', '十二'),
    ('にじゅっぷん', 'に十分'): ('にじゅっぷん', '二十分'),
    ('またいらしゃってください', ''): ('またいらっしゃってください', ''),
    ('さどう', '作動'): ('さどう', '茶道'),
}

# Example fixes (JTC typos): kanji -> (sentence, translation).
EX_FIX = {
    '茶道': ('明日大学で茶道をやります。',
             'Besok saya akan berlatih upacara minum teh di universitas.'),
}

# English for JTC words JMdict has no entry for (phrases, counters) or
# where its first entry is another word (タイ "tie", みかん "unfinished").
EN = {
    'タイ': 'Thailand', 'みかん': 'mandarin orange', 'ロック': 'rock (music)',
    '一つ目': 'the first (one)', '二つ目': 'the second (one)',
    '三つ目': 'the third (one)', 'いくつめ': 'which one (in order)?',
    'パンチ': 'hole punch', 'なんばん': 'what number', '日光': 'Nikko',
    '紅葉': 'autumn leaves', '調子': 'condition, shape', 'ソフト': 'software',
    '～ねん': '~ years', '～と': 'and', '～で': 'by, with, at',
    '～半': 'half past ~', '熱': 'fever, heat', '止める': 'to stop, to park',
    '下ろす': 'to withdraw (money), to take down', 'きっと': 'surely, certainly',
    '急行': 'express (train)', 'しんせつ': 'kind, friendly', '一杯': 'full',
    '～かい': '~ times', '～ご': '~ language', '～ごろ': 'about (a time)',
    '～しゅうかん': '~ weeks', '～時間': '~ hours (long)',
    '～人': '~ person (nationality)', '運転': 'driving',
    '～方': 'way of doing ~', 'いらっしゃい': 'welcome, come in',
    '何日': 'what day (of the month)', '各駅': 'local train (every station)',
    '～でございます': 'is ~ (very polite)', 'ずっと': 'much more; all along',
    '秋葉原': 'Akihabara', '浅草': 'Asakusa', '上野': 'Ueno', '新宿': 'Shinjuku',
    '成田': 'Narita', '羽田': 'Haneda', 'ネパール': 'Nepal',
    'いいお天気': 'nice weather', 'いかがですか': 'how about it?',
    'いらっしゃいます': 'to be, to come, to go (honorific)',
    'お探しですか': 'are you looking for ~?', 'お寿司': 'sushi',
    'お世話になりました': 'thank you for all your help',
    'おでかけですか': 'are you going out?', 'お花見': 'cherry blossom viewing',
    'おひきだしですか': 'are you withdrawing money?',
    'お久しぶりですね': "it's been a long time",
    '～から来ました': 'I came from ~', '～がいい': '~ is better',
    '～が痛い': '~ hurts', '結構です': "no thank you, that's enough",
    'こちらこそ': 'likewise, the pleasure is mine',
    'こちらは～さんです': 'this is Mr./Ms. ~',
    'これからお世話になります': 'thank you in advance for your help',
    '少々お待ちください': 'please wait a moment', 'シーディー': 'CD',
    'じゃ、また': 'see you', '全部で': 'altogether, in total',
    'そうですか': 'is that so?, I see',
    'そろそろ失礼します': "it's about time I left",
    'だめです': 'no good, not allowed', '違います': "that's wrong, no",
    'ちょっと～まで': 'just going to ~', '次の': 'next',
    '～でも～ませんか': "won't you ~ or something?",
    'でんわをかける': 'to make a phone call',
    'どうしましたか': "what's wrong?",
    'どうぞお上がりください': 'please come in',
    'どうぞよろしく': 'nice to meet you, please treat me well',
    '何番線': 'which platform?', 'なんメートル': 'how many meters?',
    '二、三日': 'two or three days', '～はちょっと': "~ is a bit... (polite no)",
    'またいらっしゃってください': 'please come again',
    'またこんどおねがいします': 'maybe next time',
    'まだまだです': 'I still have a long way to go',
    'までに': 'by (a deadline)', 'みんなで': 'all together',
    'もう一杯': 'another cup, one more glass', 'もうすぐ': 'soon',
    'もし～たら': 'if ~', '指輪をする': 'to wear a ring',
    '分かりました': 'I understand, certainly', '～をください': 'please give me ~',
    'ニュージーランド': 'New Zealand',
    '～かげつ': '~ months', '～から': 'from ~; because ~',
    '～ぐらい': 'about ~', '～けど': 'but (casual)',
    '午後～': 'p.m. ~, afternoon', '午前～': 'a.m. ~, morning',
    '～について': 'about ~', '～番線': 'platform ~', '～まで': 'until ~, to ~',
    '～メートル': '~ meters', '～屋': '~ shop', '～や～': '~ and ~ (and so on)',
}

# English made from the Indonesian of counter words (9 buah -> 9 pieces).
EN_FROM_ID = [
    (r'^(\d+) buah \(benda kecil\)$', r'\1 pieces (small things)'),
    (r'^berapa buah \(benda kecil\)$', 'how many (small things)'),
    (r'^(\d+) unit \(mesin/kendaraan\)$', r'\1 machines, vehicles'),
    (r'^berapa unit \(mesin/kendaraan\)$', 'how many machines, vehicles'),
    (r'^lantai (\d+)$', r'floor \1'),
    (r'^(\d+) menit$', r'\1 minutes'),
]

# Translations JTC left out (or got wrong): sentence -> Indonesian.
XI_FIX = {
    'ゆっくり言ってください。': 'Tolong katakan pelan-pelan.',
    '飲み物はそのたなです。': 'Minumannya ada di rak itu.',
    '中国語の本を読みました。': 'Saya membaca buku berbahasa Mandarin.',
    'もういちど言います。': 'Saya akan mengatakannya sekali lagi.',
    '昨日、会社を休みました。': 'Kemarin saya tidak masuk kerja.',
    '次に、あんしょう番号を押してください。':
        'Selanjutnya, silakan tekan nomor PIN.',
}

# Indonesian fixes for JTC words: word -> meaning.
ID_FIX = {
    'ニュージーランド': 'Selandia Baru',
    '億': 'seratus juta (100.000.000)',
}


def strip_suffix(jm, kana, kanji):
    """静かな -> 静か, 散歩する -> 散歩: JTC writes some na-adjectives and
    suru-verbs with な/する; the card shows the dictionary word (like ours)
    when JMdict knows the short form and not the long one."""
    for tail, want in (('な', 'keiyodoshi'), ('する', 'suru')):
        if not kana.endswith(tail) or len(kana) <= len(tail) + 1:
            continue
        if kana.endswith('を' + tail):
            continue
        k2 = kana[:-len(tail)]
        j2 = kanji[:-len(tail)] if kanji.endswith(tail) else kanji
        if jm.find(kanji, kana)[1] and not kanji.endswith(tail):
            continue
        _, senses = jm.find(j2, k2)
        if any(want in p for s in senses for p in s['pos']):
            return k2, j2
    if kanji.endswith('な') and not kana.endswith('な'):
        return kana, kanji[:-1]
    if kanji.endswith('する') and not kana.endswith('する'):
        return kana, kanji[:-2]
    return kana, kanji

# Romaji of phrases: words apart, particle は = wa (kana -> romaji).
ROMAJI = dict(line.split('=') for line in '''
ありがとうございました=arigatō gozaimashita
ありがとうございます=arigatō gozaimasu
おはようございます=ohayō gozaimasu
おめでとうございます=omedetō gozaimasu
いいおてんき=ii otenki
いかがですか=ikaga desu ka
おげんきですか=ogenki desu ka
おさがしですか=osagashi desu ka
おせわになりました=osewa ni narimashita
おでかけですか=odekake desu ka
おなかがすく=onaka ga suku
おひきだしですか=ohikidashi desu ka
おひさしぶりですね=ohisashiburi desu ne
～からきました=~kara kimashita
からだにいい=karada ni ii
～がいい=~ga ii
～がいたい=~ga itai
きをつけて=ki o tsukete
けっこうです=kekkō desu
こちらは～さんです=kochira wa ~san desu
これからおせわになります=korekara osewa ni narimasu
こまかいおかね=komakai okane
こんにちは=konnichiwa
こんばんは=konbanwa
しょうしょうおまちください=shōshō omachi kudasai
しつれいですが=shitsurei desu ga
そうです=sō desu
そうですか=sō desu ka
そうですね=sō desu ne
そろそろしつれいします=sorosoro shitsurei shimasu
だめです=dame desu
ちょっと～まで=chotto ~made
つごうがいい=tsugō ga ii
つごうがわるい=tsugō ga warui
つれていく=tsurete iku
つれてくる=tsurete kuru
～でございます=~de gozaimasu
～でも～ませんか=~demo ~masen ka
でんわをかける=denwa o kakeru
としをとる=toshi o toru
どうぞおあがりください=dōzo oagari kudasai
どうぞよろしく=dōzo yoroshiku
どういたしまして=dō itashimashite
のどがかわく=nodo ga kawaku
～はちょっと=~wa chotto
またいらっしゃってください=mata irasshatte kudasai
またこんどおねがいします=mata kondo onegai shimasu
まだまだです=madamada desu
めがねをかける=megane o kakeru
もういっぱい=mō ippai
もうすこし=mō sukoshi
もし～たら=moshi ~tara
もっていく=motte iku
もってくる=motte kuru
やくにたつ=yaku ni tatsu
ゆびわをする=yubiwa o suru
～をください=~o kudasai
ごちそうさまでした=gochisōsama deshita
おねがいします=onegai shimasu
あたまがいい=atama ga ii
～について=~ni tsuite
あっ=a!
えっ=e!
'''.strip().splitlines())

# JTC rows that are one of our words read another way (JTC kana, kanji)
# -> our (word, kana).
SAME_AS = {('しち', '七'): ('七', 'なな')}

# Hand topic choices (San's rule: a word that clearly belongs to a
# situation goes there, otherwise to its word type). topic -> words (the
# card's word; "word|kana" when two cards share the word).
_TOPIC_LISTS = {
    'ungkapan': '''いかがですか 結構です おでかけですか ちょっと～まで ～でも～ませんか
        ～はちょっと またこんどおねがいします だめです こちらこそ じゃ、また 違います
        どうぞよろしく ～から来ました まだまだです お世話になりました これからお世話になります
        そろそろ失礼します どうぞお上がりください またいらっしゃってください
        こちらは～さんです お久しぶりですね そうですか 分かりました''',
    'orang': '''男の人 女の人 彼 彼女 僕 あのかた 名前 紹介 独身 ～人''',
    'keluarga': '''夫 妻 結婚''',
    'tubuh': '''体にいい 髪 病院 薬 痛い''',
    'makanan': '''お腹が空く 喉が渇く 乾杯 食堂 喫茶店 レストラン お皿 カップ コップ
        スプーン ちゃわん ナイフ 箸 フォーク おいしい まずい 甘い 辛い''',
    'rumah': '''鏡 生活 アパート 家 うち 階段 玄関 お手洗い お風呂 風呂 台所 庭 部屋
        廊下 門 トイレ いす 鍵 シャワー ストーブ せっけん 机 テーブル 戸 ドア 窓
        ベッド 本棚 冷蔵庫 電気 花瓶 洗濯 掃除''',
    'tempat': '''スーパー 世界 本屋 市役所 エスカレーター ビル 田舎''',
    'perjalanan': '''上 後ろ 角 北 交差点 下 外 そば 近く 隣 中 西 橋 東 左 辺 前 右 道
        南 向こう 横 駅 ホテル 車 自転車 自動車 タクシー 地下鉄 電車 バス 飛行機 地図
        切符 荷物 旅行 乗り換える 止める 泊まる 案内 運転 空港 各駅 急行 新幹線
        時刻表 駐車場 特急 何番線 乗り場 バイク ～番線 船 予約 ホームステイ ロビー
        交通 パスポート ビザ''',
    'belanja': '''デパート 八百屋 店 銀行 郵便局 お金 財布 切手 はがき 封筒 ポスト 買い物
        下ろす 払う お土産 サービス 細かいお金 ～屋''',
    'sekolah': '''学校 大学 教室 図書館 鉛筆 辞書 字引 ノート ペン ボールペン 万年筆
        ページ 本 紙 消しゴム シャープペンシル 意味 英語 かたかな 漢字 クラス 言葉
        作文 質問 宿題 授業 テスト ひらがな 文章 勉強 問題 練習 先生 学生 生徒
        留学生 説明 経済 研究 研究者 専門 大学院 留学 美術 ～ご''',
    'pekerjaan': '''会社 仕事 コピー 医者 警官 おまわりさん アルバイト 辞める 製品 転勤''',
    'hobi': '''映画館 公園 プール ギター カメラ ニュース デート クリスマス お花見 番組 花火
        約束''',
    'pakaian': '''上着 靴 靴下 コート シャツ スカート スリッパ ズボン 背広 セーター ネクタイ
        服 帽子 洋服 ワイシャツ めがね ハンカチ ボタン ポケット 着る かぶる 脱ぐ 履く
        締める めがねをかける''',
    'alam': '''曇る 晴れる 降る 吹く 咲く 暑い 寒い 涼しい 暖かい ペット 馬 象 パンダ 地球''',
    'waktu': '''週末 日 これから 終わり 最近 将来 二、三日 何時間 一月|いちがつ 二月 三月 四月
        五月 六月 七月 八月 九月 十月 十一月 十二月 何月 何曜日''',
    'angka': '''何回 なんばん 億''',
    'benda': '''自動販売機 シーディー インターネット コンピューター ケータイ スマホ パソコン
        電池 ビデオ ソフト ロボット''',
    'kataKerja': '''連れて来る 年を取る 持っていく 持ってくる 役に立つ いらっしゃいます''',
    'kataSifat': '''頭がいい しんせつ 不便 無駄 心配''',
    'kataTunjuk': '''どうやって どちらも どのくらい''',
    'keterangan': '''後で 一度も 自分で ～について 一人で 他に もう少し 一緒に すぐ ずっと ぜひ
        ぜんぜん そんなに だいたい 特に なかなか 早く 別々に まず 何回も 次の チャンス
        用事 みんなで 一度 きっと ～方 音 もし～たら 嘘 お祈り こと までに もうすぐ 夢
        ～がいい 話''',
}
TOPIC = {}
for _t, _ws in _TOPIC_LISTS.items():
    for _w in _ws.split():
        TOPIC[_w] = _t

# New JTC counter words: the counter decides (二個 -> angka, 三時 -> waktu).
_NUM = '一二三四五六七八九十何'
_COUNTER_TOPIC = [
    (rf'^[{_NUM}]+(時|分|日|曜日)$', 'waktu'),
    (rf'^[{_NUM}]+(個|台|人|歳|階|回)$', 'angka'),
    (r'^(～時間|～半|～ごろ|午前～|午後～|～しゅうかん|～かげつ|～ねん)$', 'waktu'),
    (r'^～かい$', 'angka'),
]


def topic_of(word, kana, fallback):
    t = TOPIC.get(f'{word}|{kana}') or TOPIC.get(word)
    if t:
        return t
    for pat, topic in _COUNTER_TOPIC:
        if re.match(pat, word):
            return topic
    return fallback



def load_ours():
    base = json.load(open(os.path.join(HERE, 'n5_base.json'), encoding='utf-8'))
    rows = {}
    with open(os.path.join(HERE, 'n5_meanings.tsv'), encoding='utf-8') as f:
        for r in csv.DictReader(f, delimiter='\t'):
            rows[(r['word'], r['kana'])] = r
    out = []
    for w in base:
        r = rows[(w['word'], w['kana'])]
        out.append({
            'w': w['word'], 'k': w['kana'], 'r': w['romaji'],
            'old': r['topic'], 'en': r['en'].strip(), 'id': r['id'].strip(),
            'src': 'ours', 'x': '', 'xi': '', 'a': '', 'theme': '',
            'pos': w['pos'], 'jtc': [],
        })
    return out


def topic_by_type(pos, theme):
    p = ' '.join(pos)
    first = pos[0] if pos else ''
    if 'verb' in first and 'suru' not in first and 'noun' not in first:
        return 'kataKerja'
    if 'Ichidan' in first or 'Godan' in first or 'Kuru' in first:
        return 'kataKerja'
    if 'adjective (keiyoushi)' in first or 'keiyodoshi' in first:
        return 'kataSifat'
    if 'pronoun' in first:
        return 'kataTunjuk'
    if first.startswith('adverb'):
        return 'keterangan'
    if 'interjection' in first or first.startswith('expressions'):
        return 'ungkapan'
    if 'numeric' in p:
        return 'angka'
    if 'temporal' in first:
        return 'waktu'
    if first in ('conjunction', 'particle', 'suffix', 'prefix'):
        return 'keterangan'
    return THEME_TOPIC[theme]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--src', default=os.path.expanduser('~/jfn5_data'))
    ap.add_argument('--dump', action='store_true')
    a = ap.parse_args()
    ours = load_ours()
    jm = JMdict(os.path.join(a.src, 'JMdict_e.gz'))
    jtc = json.load(open(os.path.join(HERE, 'sources', 'n5_dictionary.json'),
                         encoding='utf-8'))['words']

    by_pair = {(to_hiragana(w['k']), w['w']): w for w in ours}
    by_kana = defaultdict(list)
    for w in ours:
        by_kana[to_hiragana(w['k'])].append(w)

    seen = {}
    dups, exact, kana_only, new = [], [], [], []
    for row in jtc:
        kana, kanji = FIX.get(row['order'], (row['kana'], row['kanji']))
        kana, kanji, also = clean_entry(kana, kanji)
        kana, kanji = SPELL.get((kana, kanji), (kana, kanji))
        kana, kanji = strip_suffix(jm, kana, kanji)
        h = to_hiragana(kana)
        key = (h, kanji)
        x, xi = EX_FIX.get(kanji) or split_example(row['example'])
        xi = XI_FIX.get(x, xi)
        meaning = clean_meaning(row['meaning_id'])
        if key in seen:
            first = seen[key]
            dups.append((row['order'], kana, kanji, meaning, first['order']))
            if first['id'].lower() in meaning.lower():
                first['id'] = meaning
            elif meaning.lower() not in first['id'].lower():
                first['id_more'].append(meaning)
            continue
        item = {'order': row['order'], 'kana': kana, 'kanji': kanji,
                'also': also, 'x': x, 'xi': xi, 'id': meaning, 'id_more': [],
                'theme': row['theme']}
        seen[key] = item
        # Ours: same kana + same kanji, or a kana-only spelling on one side.
        same = SAME_AS.get((kana, kanji))
        target = (by_pair.get((to_hiragana(same[1]), same[0])) if same
                  else None) or by_pair.get((h, kanji or kana)) or (
            by_pair.get((h, kana)) if kanji else None)
        if target is None and h.startswith('お'):
            target = by_pair.get((h[1:], kanji[1:] if kanji else kana[1:]))
        if target is not None:
            exact.append((item, target))
            target['jtc'].append(item)
            continue
        cands = by_kana.get(h, [])
        if cands and row['order'] not in NOT_SAME:
            # The same word in another spelling: hand-checked list in the
            # report. Several of ours with this kana: the one whose
            # meaning shares a word with JTC's.
            pick = cands[0]
            if len(cands) > 1:
                words = set(meaning.lower().replace(',', ' ').split())
                pick = max(cands, key=lambda c: len(
                    words & set(c['id'].lower().replace(',', ' ').split())))
            kana_only.append((item, pick))
            pick['jtc'].append(item)
            continue
        new.append(item)

    # A kana-only JTC row and a JTC row with kanji for the same new word
    # (おねがいします / お願いします): one card, with the kanji.
    with_kanji = defaultdict(list)
    for item in new:
        if item['kanji']:
            with_kanji[to_hiragana(item['kana'])].append(item)
    keep = []
    for item in new:
        others = with_kanji.get(to_hiragana(item['kana']), [])
        if not item['kanji'] and len(others) == 1:
            dups.append((item['order'], item['kana'], '', item['id'],
                         others[0]['order']))
            continue
        keep.append(item)
    new = keep

    cards = []
    for w in ours:
        if w['jtc']:
            j = w['jtc'][0]
            w['x'], w['xi'] = j['x'], j['xi']
            w['theme'] = j['theme']
            alsos = []
            for j2 in w['jtc']:
                for alt in [j2['kana']] + [x for x in j2['also'].split(', ') if x]:
                    if (to_hiragana(alt.split(' (')[0]) != to_hiragana(w['k'])
                            and alt != w['w'] and alt not in alsos):
                        alsos.append(alt)
            w['a'] = ', '.join(alsos)
        w['t'] = topic_of(w['w'], w['k'], OLD_TOPIC[w['old']])
        w['en_src'] = 'ours'
        cards.append(w)

    kana_count = defaultdict(int)
    for w in ours:
        kana_count[to_hiragana(w['k'])] += 1
    for item in new:
        kana_count[to_hiragana(item['kana'])] += 1
    no_en = []
    hand_en = []
    for item in new:
        kana, kanji = item['kana'], item['kanji']
        ent, senses = jm.find(kanji, kana)
        pos = senses[0]['pos'] if senses else []
        written = kanji
        if (kanji and senses and 'word usually written using kana alone'
                in senses[0]['misc'] and kana_count[to_hiragana(kana)] == 1
                and '～' not in kanji):
            written = ''
        word = written or kana
        godan_u = any("Godan verb with 'u' ending" in p for p in pos)
        idm = ID_FIX.get(word) or item['id']
        if item['id_more']:
            idm = '; '.join([idm] + item['id_more'])
        en_hand = EN.get(word) or next(
            (re.sub(p, r, idm) for p, r in EN_FROM_ID if re.match(p, idm)), '')
        en = en_hand or ('' if '～' in word else english(senses))
        if not en:
            no_en.append(item)
        elif en_hand:
            hand_en.append((word, kana, en))
        card = {
            'w': word, 'k': kana,
            'r': ROMAJI.get(kana) or romaji_of(kana, split_last_u=godan_u),
            'en': en, 'id': idm, 'x': item['x'], 'xi': item['xi'],
            'a': item['also'], 'src': f"jtc:{item['order']}",
            'theme': item['theme'], 'pos': pos, 'old': '',
            'en_src': 'jmdict' if en else 'none',
        }
        card['t'] = topic_of(word, kana, topic_by_type(pos, item['theme']))
        cards.append(card)

    # "juga" fixes: JTC wrote only the changed part (どのくらい・ぐらい).
    also_fix = {'どのくらい': 'どのぐらい', '何階': 'なんがい', '辞める': ''}
    for c in cards:
        if c['w'] in also_fix:
            c['a'] = also_fix[c['w']]

    keys = defaultdict(list)
    for c in cards:
        keys[(c['w'], c['k'])].append(c)
    clash = {k: v for k, v in keys.items() if len(v) > 1}
    if clash:
        print('DUPLICATE KEYS', clash.keys())
        sys.exit(1)
    bad = [c for c in cards if c['t'] not in TOPICS]
    if bad:
        print('BAD TOPIC', [(c['w'], c['t']) for c in bad])
        sys.exit(1)

    cards.sort(key=lambda c: (to_hiragana(c['k']).lstrip('～'), c['w']))
    cols = ['w', 'k', 'r', 'a', 't', 'en', 'id', 'x', 'xi', 'src']
    with open(os.path.join(HERE, 'n5_words.tsv'), 'w', encoding='utf-8',
              newline='\n') as f:
        f.write('\t'.join(['word', 'kana', 'romaji', 'also', 'topic', 'en', 'id',
                           'example', 'example_id', 'source']) + '\n')
        for c in cards:
            f.write('\t'.join(c[k].replace('\t', ' ').replace('\n', '\\n')
                              for k in cols) + '\n')

    by_topic = {t: sum(1 for c in cards if c['t'] == t) for t in TOPICS}
    with open(os.path.join(HERE, 'n5_merge_report.md'), 'w',
              encoding='utf-8', newline='\n') as f:
        f.write('# N5 merge: our list + JTC (Japan Tech Career)\n\n')
        f.write(f'Generated by `tool/n5/merge_n5.py`. Our words: {len(ours)}; '
                f'JTC rows: {len(jtc)}; JTC duplicates dropped: {len(dups)}; '
                f'exact matches (kana + kanji): {len(exact)}; kana-only '
                f'matches (same word, other spelling): {len(kana_only)}; '
                f'new words from JTC: {len(new)}; cards: {len(cards)}; '
                f'our words with an example: '
                f'{sum(1 for w in ours if w["x"])}.\n\n')
        f.write('Topics: ' + ', '.join(f'{t} {n}' for t, n in by_topic.items())
                + '\n\n')
        f.write(f'## Kana-only matches, checked by hand ({len(kana_only)})\n\n'
                'JTC spells these with another kanji (or none); each is the '
                'same word as ours, so ours stays and gains the example.\n\n')
        for item, w in kana_only:
            f.write(f"- JTC #{item['order']} {item['kanji'] or item['kana']} "
                    f"({item['kana']}) \"{item['id']}\" = ours {w['w']} "
                    f"({w['k']}) \"{w['id']}\"\n")
        f.write(f'\n## Same kana, another word: added as new ({len(NOT_SAME)})\n\n')
        for o, why in NOT_SAME.items():
            f.write(f'- JTC #{o}: {why}\n')
        f.write(f'\n## JTC duplicates dropped ({len(dups)})\n\n'
                'The first row is kept; a different meaning is added to it '
                '(\"; \") when that word is new.\n\n')
        for o, kana, kanji, m, first in dups:
            f.write(f'- #{o} {kanji or kana} ({kana}) "{m}" = #{first}\n')
        f.write(f'\n## New words without an English meaning ({len(no_en)})\n\n'
                'No JMdict entry for the spelling: English mode shows the '
                'Indonesian meaning.\n\n')
        for item in no_en:
            f.write(f"- {item['kanji'] or item['kana']} ({item['kana']}): "
                    f"{item['id']}\n")
        f.write(f'\n## New words with English written by hand ({len(hand_en)})'
                '\n\nJMdict has no entry for these phrases/counters, or its '
                'first entry for the spelling is another word (タイ "tie", '
                'みかん "unfinished").\n\n')
        for word, kana, en in hand_en:
            f.write(f'- {word} ({kana}): {en}\n')
        f.write(f'\n## New words ({len(new)})\n\n')
        for c in cards:
            if c['src'] != 'ours':
                f.write(f"- {c['w']} ({c['k']}, {c['r']}) [{c['t']}] "
                        f"{c['id']} / {c['en'] or '-'}\n")
    print(f'cards {len(cards)}: ours {len(ours)} (+example '
          f'{sum(1 for w in ours if w["x"])}), exact {len(exact)}, kana-only '
          f'{len(kana_only)}, new {len(new)}, dups {len(dups)}, no English '
          f'{len(no_en)}')
    print(by_topic)
    if a.dump:
        json.dump(cards, open(os.path.expanduser('~/jtl5_cards.json'), 'w',
                              encoding='utf-8'), ensure_ascii=False)


if __name__ == '__main__':
    main()
