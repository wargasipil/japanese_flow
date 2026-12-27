"""N4 settings for tool/n5/jtc_level.py (the JTC N4 list, 1076 rows, 32
themes). San's rule for every level: ONE merged topic set; a word that
clearly belongs to a situation goes there, otherwise to its word type.
"""

# The 23 N4 topics in chip order (ids are stored names: never rename).
# Shared ids keep their N5 label (keluarga, tubuh, ...); the new ones are
# hubungan, perasaan, komunikasi, harian, kendaraan, wisata, olahraga,
# dunia, masalah.
TOPICS = [
    'keluarga', 'hubungan', 'perasaan', 'komunikasi', 'tubuh', 'makanan',
    'rumah', 'harian', 'tempat', 'kendaraan', 'wisata', 'belanja',
    'sekolah', 'pekerjaan', 'olahraga', 'pakaian', 'alam', 'dunia',
    'masalah', 'waktu', 'kataKerja', 'kataSifat', 'keterangan',
]

# JTC theme -> topic (32 themes folded into 20 situations; None = by word
# type: verbs kataKerja, adjectives kataSifat, the rest keterangan).
THEME_TOPIC = {
    'Keluarga': 'keluarga',
    'Pacaran/Hubungan': 'hubungan',
    'Perasaan': 'perasaan',
    'Komunikasi': 'komunikasi', 'Janji': 'komunikasi',
    'Badan': 'tubuh', 'Penyakit': 'tubuh',
    'Masakan＆Makanan': 'makanan',
    'Rumah': 'rumah', 'Ruangan': 'rumah',
    'Dari waktu pagi hingga malam': 'harian',
    'Tempat': 'tempat',
    'Kendaraan': 'kendaraan', 'Mengemudi': 'kendaraan',
    'Wisata': 'wisata',
    'Berbelanja': 'belanja',
    'Sekolah': 'sekolah', 'Kampus': 'sekolah', 'Belajar': 'sekolah',
    'Pekerjaan': 'pekerjaan',
    'Hobi': 'olahraga', 'Olahraga': 'olahraga',
    'Fashion': 'pakaian',
    'Cuaca': 'alam', 'Alam': 'alam',
    'Dunia': 'dunia', 'Berita': 'dunia',
    'Masalah': 'masalah',
    'Waktu': 'waktu',
    'Penampilan/Tampilan': None,
    'Adverbia': 'keterangan', 'Konjugasi': 'keterangan',
}

# Hand choices: words that don't belong to their JTC theme's situation go
# to another situation or to their word type. topic -> card words.
_MOVE = {
    'hubungan': '''親友 先輩 彼ら みんな 大人 お年寄り 赤ちゃん 女性 男性 お客さん''',
    'komunikasi': '''知らせ 合図''',
    'makanan': '''喉が渇く お腹が空く 食事''',
    'rumah': '''家事''',
    'masalah': '''失敗''',
    'kataKerja': '''立てる 立つ 上げる 動く 出す 出る 始まる 始める 開く|ひらく 答える
        考える やる 頑張る 思い出す 足す 役に立つ 戻る 戻す 決まる 決める 慣れる
        頼む 手伝う 急ぐ うまくいく 並ぶ 並べる 捨てる チャレンジ 上がる 数える
        足りる 探す 選ぶ 尋ねる 寄る 比べる 折れる 折る 開く|あく 開ける 閉まる
        閉める すぎる 運ぶ 回す 行く 合う 気づく 触る 踏む 食べる 生きる やめる
        行う 似る''',
    'kataSifat': '''易しい 優しい きびしい まじめ えらい 熱心 かんたん ふくざつ ひつよう
        無理 大事 特別 おかしい じゃま 暇 普通 自由 大きな 小さな''',
    'keterangan': '''方法 仕方 半分 人気 訳''',
}
MOVE = {}
for _t, _ws in _MOVE.items():
    for _w in _ws.split():
        MOVE[_w] = _t

# JTC row fixes by order: (kana, kanji) before cleaning. Typos, a kana
# field with the kanji in it, a noun spelled as the verb, the wrong kanji.
FIX = {
    137: ('るす', '留守'),
    202: ('しめきり', '締め切り'),
    235: ('めいし', '名刺'), 340: ('めいし', '名刺'),
    326: ('あじがうすい', '味が薄い'), 431: ('あじがうすい', '味が薄い'),
    459: ('おちゃをいれる', 'お茶を入れる'),
    678: ('りこんする', '離婚する'),
    679: ('しらせ', '知らせ'),
    684: ('じゃま', None),
    720: ('ひゃくとおばん', '110番'),
    900: ('しっかり', None),
    906: ('はっきり', None),
}

# Indonesian fixes by order (JTC's meaning is another word's).
ID_FIX = {
    619: 'jumlah penduduk',
}

# Example fixes by order: (sentence, translation).
EX_FIX = {}

# Translations JTC left out: sentence -> Indonesian.
XI_FIX = {}

# Kanji kept although JMdict says "usually written in kana".
KEEP_KANJI = set()

# JTC spellings kept as they are (no trailing な/する dropped).
KEEP_FORM = {'大きな', '小さな'}

# English by hand: phrases JMdict lacks and words whose first JMdict entry
# for the spelling is another word (おじ "grandfather", やかん "night").
# Card word (or word|kana) -> English.
EN = {
    # Phrases and words JMdict has no entry for.
    'もうすぐ': 'soon', 'かぎをかける': 'to lock (a door)',
    'かぎがかかる': 'to be locked', '絵をかける': 'to hang a picture',
    'カレンダーがかかる': 'a calendar hangs (on the wall)',
    'いすにかける': 'to sit on a chair',
    '電気をつける': 'to turn on the light', 'テレビがつく': 'the TV comes on',
    'ペットボトル': 'plastic bottle', 'タオルがかわく': 'the towel dries',
    '勉強できる': 'can study', 'ハンコを押す': 'to stamp one\'s seal',
    '醤油をつける': 'to dip in soy sauce', '味が濃い': 'strongly flavored',
    'ビルができる': 'a building goes up', '傘をさす': 'to open an umbrella',
    'お花見': 'cherry blossom viewing', 'おかげ': 'thanks to',
    'お礼する': 'to thank, to return a favor',
    '英会話教室': 'English conversation school', 'ちょうどいい': 'just right',
    '事故が起こる': 'an accident happens', 'スピーチする': 'to give a speech',
    '電話がある': 'there is a phone call', 'スポーツクラブ': 'sports club, gym',
    # JMdict's first entry for the spelling is another word or sense.
    '空く': 'to become empty, to be free', 'あげる': 'to give',
    'あやまる': 'to apologize', 'おじ': 'uncle', 'おば': 'aunt',
    'カット': 'cut, haircut', 'カン': 'can (tin)', 'かんたん': 'simple, easy',
    'きっと': 'surely, certainly', 'かむ': 'to chew, to bite',
    'こうぎ': 'lecture', '調子': 'condition, shape',
    'すごい': 'amazing, great', 'ソフト': 'software',
    'チェック': 'check, checking', 'つとめる': 'to work (for a company)',
    'どんどん': 'rapidly, more and more', '熱': 'fever, heat',
    'はかる': 'to measure, to weigh', 'はる': 'to stick, to paste',
    'フロント': 'front desk, reception', 'やかん': 'kettle',
    '焼く': 'to grill, to bake', '焼ける': 'to be cooked, to be grilled',
    '割る': 'to break, to divide', '渡す': 'to hand over, to give',
    '向かう': 'to head for, to face', '急行': 'express (train)',
    '急に': 'suddenly', '細かい': 'small, fine, detailed',
    '周り': 'surroundings, around', '寄る': 'to drop by, to stop by',
    '入力': 'input, data entry', '戻る': 'to return, to go back',
    '伸ばす': 'to stretch, to extend', '点': 'point, score',
    '合う': 'to fit, to suit, to match', '受ける': 'to take (an exam), to receive',
    '起こす': 'to wake (someone) up', 'テキスト': 'textbook',
    '紅葉|もみじ': 'autumn leaves, maple', '消える': 'to go out (light), to disappear',
    '消す': 'to turn off, to erase', 'つれていく': 'to take (someone) along',
}

# Romaji of phrases: words apart, particles は = wa, を = o (kana -> romaji).
ROMAJI = dict(line.split('=') for line in '''
しんぱいをかける=shinpai o kakeru
かぎをかける=kagi o kakeru
かぎがかかる=kagi ga kakaru
えをかける=e o kakeru
かれんだーがかかる=karendā ga kakaru
いすにかける=isu ni kakeru
でんきをつける=denki o tsukeru
てれびがつく=terebi ga tsuku
たおるがかわく=taoru ga kawaku
はんこをおす=hanko o osu
うまくいく=umaku iku
しょうゆをつける=shōyu o tsukeru
あじがうすい=aji ga usui
あじがこい=aji ga koi
おちゃをいれる=ocha o ireru
おかねをおろす=okane o orosu
かさをさす=kasa o sasu
じこにあう=jiko ni au
やくそくをまもる=yakusoku o mamoru
やくそくをやぶる=yakusoku o yaburu
でんわがある=denwa ga aru
かぜをひく=kaze o hiku
きもちがわるい=kimochi ga warui
よこになる=yoko ni naru
きぶんがわるい=kibun ga warui
じこがおこる=jiko ga okoru
きをつける=ki o tsukeru
びるができる=biru ga dekiru
たちいりきんし=tachiiri kinshi
できるだけ=dekiru dake
あるひ=aru hi
じつは=jitsu wa
たったいま=tatta ima
いまにも=ima ni mo
このごろ=kono goro
このあいだ=kono aida
べんきょうちゅう=benkyōchū
べんきょうできる=benkyō dekiru
すぴーちする=supīchi suru
おれいする=orei suru
ちょうどいい=chōdo ii
さきに=saki ni
きゅうに=kyū ni
とくに=toku ni
ぜったいに=zettai ni
はじめに=hajime ni
または=mata wa
そのうえ=sono ue
みずうみ=mizuumi
いんすたんとしょくひん=insutanto shokuhin
'''.strip().splitlines())
