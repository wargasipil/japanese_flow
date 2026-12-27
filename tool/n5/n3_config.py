"""N3 settings for tool/n5/jtc_level.py (the JTC N3 list, 1439 rows, 36
themes). San's rule for every level: ONE merged topic set; a word that
clearly belongs to a situation goes there, otherwise to its word type.
"""

# The 24 N3 topics in chip order (ids are stored names: never rename).
# Shared ids keep their label (keluarga, hubungan, tubuh, ...); the new
# ones are kepribadian, karier and komputer.
TOPICS = [
    'keluarga', 'hubungan', 'kepribadian', 'perasaan', 'tubuh', 'makanan',
    'rumah', 'tempat', 'kendaraan', 'wisata', 'olahraga', 'belanja',
    'sekolah', 'karier', 'pekerjaan', 'komputer', 'pakaian', 'alam',
    'dunia', 'masalah', 'waktu', 'kataKerja', 'kataSifat', 'keterangan',
]

# JTC theme -> topic (36 themes folded into 21 situations). N3's themes
# are looser than N4's: Komunikasi is love and friendship, Karakter a
# person's profile, Kegiatan town and post, Kebiasaan eating, Rumah Sakit
# also holds nature words, Hobi dan Tubuh body words, Wisata sport words,
# Pekerjaan computer words: those move by hand below (MOVE).
THEME_TOPIC = {
    'Keluarga': 'keluarga',
    'Komunikasi': 'hubungan', 'Karakter': 'hubungan',
    'Kepribadian': 'kepribadian', 'Citra Seseorang': 'kepribadian',
    'Perasaan': 'perasaan',
    'Tanda dan Gejala': 'tubuh', 'Rumah Sakit': 'tubuh',
    'Alat Masak Dan Bahan Masakan': 'makanan', 'Memasak': 'makanan',
    'Kebiasaan': 'makanan',
    'Rumah': 'rumah', 'Pekerjaan Rumah': 'rumah',
    'Kota': 'tempat', 'Kegiatan': 'tempat',
    'Kereta Cepat Jepang': 'kendaraan', 'Bus': 'kendaraan',
    'Wisata': 'wisata', 'Liburan': 'wisata',
    'Hobi dan Tubuh': 'olahraga',
    'Berbelanja': 'belanja', 'Uang dan Bank': 'belanja',
    'Sekolah & Belajar': 'sekolah', 'Universitas Jepang': 'sekolah',
    'Usaha / Upaya': 'karier',
    'Pekerjaan': 'pekerjaan', 'Perusahaan': 'pekerjaan',
    'Fashion': 'pakaian', 'Desain': 'pakaian',
    'Cuaca': 'alam',
    'Media Massa': 'dunia', 'Masyarakat': 'dunia', 'Data': 'dunia',
    'Peristiwa': 'masalah', 'Masalah': 'masalah',
    'Waktu': 'waktu',
}

# Hand choices: words that don't belong to their JTC theme's situation go
# to another situation or to their word type. topic -> card words.
_MOVE = {
    'keluarga': '''育児 実家 おんぶ 抱っこ''',
    'hubungan': '''遠慮 幼なじみ 親しい 親友 知りあう 知人 仲間 仲良し 尊敬
        メンバー 友情 握手 ジェスチャー 一言''',
    'kepribadian': '''怠ける 好奇心 活動的 態度 ずるい''',
    'perasaan': '''愛する 憧れ 羨ましい 落ち着く 感激 感心 感情 感動 幸せ 懐かしい
        ドキドキ ワクワク ほっと 微笑む 夢中 気にする 気になる 気に入る 悔しい
        期待''',
    'tubuh': '''カウンセリング 寝不足 汗 息 顔色 血液 血液型 心臓 身長 丈夫 睡眠
        睡眠時間 体温 体重 体重計 ため息 裸 裸足 額 皮膚 まぶた 虫歯 測る くたくた
        爪 頬 まつげ''',
    'makanan': '''出前 ぺこぺこ つぐ''',
    'rumah': '''一人暮らし リサイクル 留守番電話''',
    'wisata': '''見送り 見送る 出迎え 出迎える 大型連休''',
    'olahraga': '''打つ 運動会 引退 ウェア 活躍 キャプテン 競争 蹴る ゴール 新体操
        素早い スポーツウェア 前半 体操 トレーニング 引き分け ハイペース ファン
        プレー プロ ペース ホームラン ライバル 拍手 惜しい 大声 ポイント''',
    'belanja': '''お札 コイン 小銭 食費 生活費 光熱費 無料 販売 カタログ ショップ
        サンプル 取り替える バーゲンセール 保証 商品''',
    'sekolah': '''クラブ活動 知識''',
    'karier': '''就職活動''',
    'pekerjaan': '''アルバイト 時給''',
    'komputer': '''アドレス ホームページ 改行 画像 画面 クリック 件名 削除 受信 送信
        挿入 ダウンロード 添付 デスクトップ 入力 ノートパソコン ブログ プロバイダー
        変換 返信 保存 マウス 新規作成 完了 やりとり 携帯''',
    'pakaian': '''縮む 服装 ワイシャツ''',
    'alam': '''穴 岩 丘 火山 枯れる 草 資源 沈む 太陽 種 散る 土 豊か 浮かぶ 錆びる
        埋める 掘る 尻尾 吠える 薄暗い 乾燥''',
    'dunia': '''増加 減少''',
    'waktu': '''翌 日付 期間 期限 経つ 日課''',
    'kataKerja': '''預かる 預ける 支える 助かる 助ける 抱く ついてくる 振り向く 退ける
        ほどく 諦める 余る 裏返す 配る 仕上げる 優れる 足りる 近づく 現れる 触る 抜く
        控える 取り出す 分ける 済ませる 済む 伸びる あふれる 囲む 語る 崩れる 通じる
        ひっくり返す 広がる 広げる 求める 確かめる 見上げる 見下ろす 探す 受け取る
        得る 試す 失う 迎える 見かける 超える 越える かかる 立ち上がる 踏む 異なる
        つながる つなぐ 連れる 似る''',
    'kataSifat': '''曖昧 まし 微妙 ものすごい やかましい きつい 偉い 正確 適当 でたらめ
        激しい 手軽 当たり前 偉大 強力 順調 有効 盛ん 結構 変 得意 苦手 利口 正常
        くだらない 重大 重要 大型 小型 大きめ 多め 太め 細め 不思議 普通 素敵''',
    'keterangan': '''存在 非常 案外 いちいち 一体 うっかり こっそり ふと わざわざ なんとか
        なんとなく 心から どうか 表現 内側 常に とりあえず 早め 可能性 ギリギリ すらすら
        ちっとも 使用 思い切り 一応 きちんと きっかけ つい 部分 手間 片方 代わり 区別
        結論 限界 前後 それぞれ 対象 当然 パワー あっという間 一度に 一気に いっぺんに
        いつの間にか 次第に 徐々に すっかり せっかく だんだん ところどころ 途端に 突然
        のち ますます 一定 状態 変化 予想 確かに とっくに 一人一人 じっと そっと 想像
        種類 お互いに 再び 偶然 わざと 疑問 早速 ざっと しっかり じっくり 是非 是非とも
        すべて 相当 たとえ まあまあ 理解 レベル およそ ついに とうとう 最も めちゃめちゃ
        もともと 結局 大して 立場 まさか やっと やっぱり かなり 全体 次々 ピーク たった
        ついでに それほど 多少 たっぷり 表面 ペラペラ 様子 しばらく しょっちゅう
        そっくり たびたび たまたま たまに 当時 別々 めったに ばらばら 特色 特徴''',
}
MOVE = {}
for _t, _ws in _MOVE.items():
    for _w in _ws.split():
        assert _w not in MOVE, _w
        MOVE[_w] = _t

# JTC row fixes by order: (kana, kanji) before cleaning.
FIX = {
    # A kana field with kanji or a reading in it, a typo in the katakana.
    333: ('あてな', '宛名'),
    346: ('たつ', '建つ'),
    402: ('ジェイアール', 'JR'),
    618: ('ミーティング', None),
    628: ('ひとりひとり', '一人一人'),
    1033: ('かさをさす', '傘を差す'),
    # Kana typos and a wrong kanji.
    67: ('ひとをふる', '人を振る'),
    69: ('れんあい', '恋愛'),
    91: ('さしあげる', '差し上げる'),
    94: ('みかたする', '味方する'),
    301: ('いっかいばらい', '一回払い'),
    327: ('みおくり', '見送り'),
    328: ('みおくる', '見送る'),
    330: ('こづつみ', '小包'),
    338: ('るすばんでんわ', '留守番電話'),
    543: ('じゅけんせい', '受験生'),
    547: ('うらがえす', '裏返す'),
    1236: ('ずうずうしい', '図々しい'),
    # A word plus と(する)/な/する: the word itself (like N4).
    455: ('うとうと', None),
    579: ('しっかり', None),
    1071: ('だんだん', '段々'),
    1238: ('けち', None),
    1328: ('カウンセリング', None),
    1350: ('すっきり', None),
    1380: ('にっこり', None),
    1383: ('いきいき', '生き生き'),
    1391: ('ぼんやり', None),
    1400: ('たっぷり', None),
}

# Indonesian fixes by order (JTC's meaning is another word's).
ID_FIX = {
    117: 'besok',
    289: 'kode rahasia, kode PIN',
    298: 'produk, barang',
    313: 'hanya, cuma',
    320: 'selagi, sekalian',
    402: 'JR (Japan Railways), perusahaan kereta api Jepang',
    # The degree sign keeps its capital C.
    1057: 'hari bersuhu maksimum 25°C ke atas',
    1058: 'hari bersuhu maksimum 30°C ke atas',
    1059: 'hari bersuhu maksimum 35°C ke atas',
    1060: 'hari bersuhu minimum di bawah 0°C',
    1061: 'hari bersuhu maksimum di bawah 0°C',
}

# Example fixes by order: (sentence, translation). Typos in JTC's
# sentence (起こる for 怒る, 降られる for 振られる, a missing word).
EX_FIX = {
    110: ('アドレスは名刺に書いてある。',
          'Alamat email-nya tertulis di kartu nama.'),
    55: ('彼女の卒業記念に、写真を撮った。',
         'Untuk kenang-kenangan kelulusannya, kami berfoto.'),
    59: ('私が怒ると、彼はすぐに謝る。',
         'Kalau saya marah, dia langsung minta maaf.'),
    63: ('彼は私の秘密を、みんなに話しました。',
         'Dia menceritakan rahasia saya kepada semua orang.'),
    67: ('弟は彼女に振られて、元気がない。',
         'Adik laki-laki saya diputus pacarnya, jadi dia murung.'),
    68: ('友達のお見舞いに、病院へ行った。',
         'Saya pergi ke rumah sakit untuk menjenguk teman.'),
}

# Translations JTC left out (the Komunikasi theme): sentence -> Indonesian.
XI_FIX = {
    '優しい人だとわかり、友情が愛情に変わった。':
        'Setelah tahu dia orang yang baik, persahabatan berubah menjadi cinta.',
    '彼は注意されると、すぐ言い返す。':
        'Kalau ditegur, dia langsung membantah.',
    '彼女ができたので、毎日が楽しい。':
        'Karena sudah punya pacar, setiap hari terasa menyenangkan.',
    '両親は、彼をあまり好きじゃないようだ。':
        'Sepertinya orang tua saya kurang menyukai dia.',
    '明日は結婚記念日だ。': 'Besok hari ulang tahun pernikahan.',
    '私たちは、よくけんかする。': 'Kami sering bertengkar.',
    '彼女の両親が、二人の交際に反対している。':
        'Orang tua pacar saya menentang hubungan kami berdua.',
    '彼女は、みんなに好かれる人だ。': 'Dia orang yang disukai semua orang.',
    '恋人は、僕にとって大切な存在だ。':
        'Bagi saya, kekasih adalah sosok yang berharga.',
    '二人は半年前から付き合っている。':
        'Mereka berdua sudah berpacaran sejak setengah tahun lalu.',
    '両親の家に彼女を連れていきたい。':
        'Saya ingin mengajak pacar saya ke rumah orang tua.',
    '兄が彼女を家に連れてきた。':
        'Kakak laki-laki saya membawa pacarnya ke rumah.',
    'それはドラマのような出会いだった。':
        'Itu adalah pertemuan seperti di drama.',
    'アメリカに旅行したとき、彼女に出会った。':
        'Saya bertemu dengannya saat berwisata ke Amerika.',
    'この話は、ぜったいに内緒にしてね。':
        'Cerita ini benar-benar rahasia, ya.',
    '三日前に喧嘩して、まだ仲直りしていない。':
        'Kami bertengkar tiga hari lalu dan belum berbaikan.',
    'どうして彼が女性にもてるのか、わからない。':
        'Saya tidak mengerti kenapa dia populer di kalangan perempuan.',
    '今は恋愛より、いい友達が欲しい。':
        'Sekarang saya lebih ingin teman baik daripada pacaran.',
}

# Kanji kept although JMdict says "usually written in kana".
KEEP_KANJI = set()

# JTC spellings kept as they are (no trailing な/する dropped).
KEEP_FORM = {'味方する'}

# English by hand: phrases JMdict lacks and words whose first JMdict entry
# for the spelling is another word. Card word (or word|kana) -> English.
EN = {
    # Phrases and words JMdict has no entry for.
    'ご夫妻': 'Mr. and Mrs., married couple', '好かれる': 'to be liked',
    '人を振る': 'to turn someone down (in love)',
    '味方する': 'to take sides with, to support',
    '先おととい': 'three days ago', '卵を割る': 'to crack an egg',
    'いい匂い': 'nice smell', '人を起こす': 'to wake someone up',
    'ごみを出す': 'to take out the garbage',
    '通帳記入': 'updating a bank passbook',
    '一回払い': 'single payment (no installments)',
    '特売日': 'sale day, bargain day',
    '車内アナウンス': 'announcement on the train',
    '鉛筆を削る': 'to sharpen a pencil', '予定を立てる': 'to make a plan',
    '新規作成': 'create new (file)', '五つ星ホテル': 'five-star hotel',
    'お化粧': 'makeup', 'だるさ': 'sluggishness, fatigue',
    '痛みが取れる': 'the pain goes away',
    '傘を差す': 'to open an umbrella', '事件現場': 'crime scene',
    '飛び出し注意': 'watch out for people darting out (sign)',
    '会社が潰れる': 'a company goes bankrupt',
    'おたま': 'ladle', 'しゃもじ': 'rice paddle',
    'どかす': 'to move (something) out of the way',
    'まつげ': 'eyelashes', 'けち': 'stingy, miserly',
    # JMdict's first entry for the spelling is another word or sense.
    '差し上げる': 'to give (humble)',
    'もてる': 'to be popular (with the opposite sex)',
    'オーバー': 'exaggerated, overreacting',
    '上がる': 'to get nervous; to rise', 'どうか': 'please, somehow',
    'リビング': 'living room', '小数': 'decimal (fraction)',
    '解く': 'to solve, to answer', '調子': 'condition, shape',
    'つい': 'unintentionally, without thinking', 'むく': 'to peel',
    'あわ': 'foam, bubbles', 'かび': 'mold, mildew', 'ほうき': 'broom',
    'ほこり': 'dust', '臭う': 'to smell (bad), to stink',
    'ポイント': 'point (score), key point', '急行': 'express (train)',
    '上り': 'up train (toward the capital)',
    '下り': 'down train (away from the capital)',
    '寄る': 'to drop by, to stop by', 'おい': 'nephew', 'おじ': 'uncle',
    'おば': 'aunt', 'いとこ': 'cousin', '三男': 'third son',
    'カット': 'cut, haircut', 'ヒット': 'hit (song, product)',
    '入力': 'input, data entry', 'マウス': 'mouse (computer)',
    '保存': 'saving (a file), storage', '携帯': 'mobile phone; carrying',
    '一定': 'fixed, constant', 'モーニング': 'breakfast set, morning',
    'しみ': 'stain, (skin) spot',
    '引き出す': 'to withdraw (money), to pull out',
    'ぶらぶら': 'strolling, wandering about',
    '当たる': 'to hit; to be exposed (to the sun)',
    '非常': 'extraordinary, very (非常に)',
}

# Romaji of phrases: words apart, particles は = wa, を = o (kana -> romaji).
ROMAJI = dict(line.split('=') for line in '''
ひとをふる=hito o furu
みかたする=mikata suru
たまごをわる=tamago o waru
いいにおい=ii nioi
ひとをおこす=hito o okosu
ごみをだす=gomi o dasu
つうちょうきにゅう=tsūchō kinyū
しゃないあなうんす=shanai anaunsu
えんぴつをけずる=enpitsu o kezuru
よていをたてる=yotei o tateru
しんきさくせい=shinki sakusei
いつつぼしほてる=itsutsuboshi hoteru
いたみがとれる=itami ga toreru
かさをさす=kasa o sasu
じけんげんば=jiken genba
とびだしちゅうい=tobidashi chūi
かいしゃがつぶれる=kaisha ga tsubureru
'''.strip().splitlines())
