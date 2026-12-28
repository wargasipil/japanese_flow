// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appName => 'Japanese Flow';

  @override
  String get navHome => 'Beranda';

  @override
  String get navHiragana => 'Hiragana';

  @override
  String get navKatakana => 'Katakana';

  @override
  String get groupKana => 'Kana';

  @override
  String get navAccount => 'Akun';

  @override
  String get menuTooltip => 'Menu';

  @override
  String get themeTitle => 'Tema';

  @override
  String get themeLight => 'Terang';

  @override
  String get themeDark => 'Gelap';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get languageTitle => 'Bahasa';

  @override
  String get languageSystem => 'Sistem';

  @override
  String get kanaBasic => 'Dasar';

  @override
  String get kanaDakuten => 'Dakuten';

  @override
  String get kanaCombined => 'Gabungan';

  @override
  String get homeTagline => 'Nyalakan apinya.\nJaga alirannya.';

  @override
  String get homeIntro =>
      'Belajar bahasa Jepang sedikit setiap hari, dari kana pertamamu sampai lancar membaca dan berbicara.';

  @override
  String get homeStart => 'Mulai dari Hiragana';

  @override
  String get homePath => 'Jalur belajarmu';

  @override
  String get pathHiraganaText =>
      'Huruf pertama. 46 bunyi dasar yang dipelajari setiap pemula.';

  @override
  String get pathKatakanaText =>
      'Untuk kata serapan dan nama asing, seperti コ⁠ー⁠ヒ⁠ー (kopi).';

  @override
  String get pathWords => 'Kosakata & frasa';

  @override
  String get pathWordsText =>
      'Bahasa Jepang sehari-hari yang langsung bisa dipakai.';

  @override
  String get pathKanji => 'Kanji';

  @override
  String get pathKanjiText => 'Huruf yang membawa makna, satu per satu.';

  @override
  String get comingSoon => 'Segera hadir';

  @override
  String get closeTooltip => 'Tutup';

  @override
  String kanaStrokeInfo(String script, int count) {
    return '$script · $count goresan';
  }

  @override
  String get kanaTabWrite => 'Cara menulis';

  @override
  String get kanaTabTrace => 'Coba tulis';

  @override
  String strokeProgress(int n, int total) {
    return 'Goresan $n dari $total';
  }

  @override
  String get playerPlay => 'Putar';

  @override
  String get playerPause => 'Jeda';

  @override
  String get playerPrevious => 'Goresan sebelumnya';

  @override
  String get playerNext => 'Goresan berikutnya';

  @override
  String get playerSpeed => 'Kecepatan';

  @override
  String get traceHint => 'Ikuti bentuk samar dengan jarimu.';

  @override
  String get traceUndo => 'Batalkan goresan terakhir';

  @override
  String get traceClear => 'Hapus';

  @override
  String get traceShowGuide => 'Tampilkan contoh';

  @override
  String get traceHideGuide => 'Sembunyikan contoh';

  @override
  String get lockTitle => 'Kana di layar kunci';

  @override
  String get lockSubtitle => 'Kana acak baru tiap layar mati';

  @override
  String lockPool(int count) {
    return '$count kana dalam acakan';
  }

  @override
  String get lockStyleTitle => 'Gaya kartu';

  @override
  String get lockStyleClassic => 'Klasik';

  @override
  String get lockStyleStrokes => 'Urutan goresan';

  @override
  String get lockStylePair => 'Pasangan';

  @override
  String get lockStylePoster => 'Poster + kata';

  @override
  String lockStrokeCount(int count) {
    return '$count goresan';
  }

  @override
  String lockPreparing(int done, int total) {
    return 'Menyiapkan kartu… $done/$total';
  }

  @override
  String get lockFailed =>
      'Kartu belum bisa disiapkan. Coba matikan lalu nyalakan lagi.';

  @override
  String get lockGuideOpen => 'Panduan';

  @override
  String get lockGuideTitle => 'Agar kana selalu muncul';

  @override
  String get lockGuideMagazine =>
      'Matikan majalah layar kunci bawaan ponsel (Oppo: Glance atau Majalah layar kunci, Xiaomi: Carousel wallpaper), karena itu menimpa kartu kana.';

  @override
  String get lockGuideBattery =>
      'Atur baterai aplikasi ini ke \"Tanpa batasan\" agar kana tetap berganti walau ponsel lama tidak dipakai.';

  @override
  String get lockGuideNotification =>
      'Fitur ini berjalan diam-diam di latar belakang, tanpa notifikasi. Android mencantumkannya di daftar Aplikasi aktif.';

  @override
  String get lockOpenBattery => 'Buka pengaturan baterai';

  @override
  String get lockOpenAppSettings => 'Buka info aplikasi';

  @override
  String get lockGuideDone => 'Mengerti';

  @override
  String get lockKeepOne => 'Pilih minimal satu kelompok kana.';

  @override
  String get creditKanjiVG => 'Data goresan: KanjiVG (CC BY-SA 3.0)';

  @override
  String get lockTargetTitle => 'Pasang di';

  @override
  String get lockTargetLock => 'Layar kunci';

  @override
  String get lockTargetBoth => 'Kunci + beranda';

  @override
  String get lockTargetBothHint =>
      'Layar beranda hanya berganti saat layar mati. Kalau kamu kembali ke layar kunci saja, beranda tetap memakai kartu terakhir sampai kamu memilih wallpaper lain.';

  @override
  String get widgetsTitle => 'Widget di beranda';

  @override
  String get widgetsSubtitle =>
      'Kana di layar beranda, tiap widget dengan kananya sendiri.';

  @override
  String get widgetKanaName => 'Kana';

  @override
  String get widgetKanaDesc => 'Satu kana, ketuk untuk melihat bacaannya.';

  @override
  String get widgetWordName => 'Kata';

  @override
  String get widgetWordDesc => 'Kana dengan satu contoh kata dan artinya.';

  @override
  String get widgetQuizName => 'Kuis';

  @override
  String get widgetQuizDesc => 'Tebak bacaan kana, dengan skor harian.';

  @override
  String get widgetPairName => 'Pasangan';

  @override
  String get widgetPairDesc => 'Hiragana dan katakana dari bunyi yang sama.';

  @override
  String get widgetSizeSmall => '2×2';

  @override
  String get widgetSizeWide => '4×2';

  @override
  String get widgetSizePair => '4×1 atau 2×2';

  @override
  String widgetInstalled(int count) {
    return 'Terpasang: $count';
  }

  @override
  String get widgetAdd => 'Tambah ke beranda';

  @override
  String widgetConfigTitle(String name) {
    return 'Widget $name';
  }

  @override
  String get widgetConfigHint => 'Pilih kana yang muncul di widget ini.';

  @override
  String get widgetConfigPairHint =>
      'Pilih tabel kananya. Widget ini selalu menampilkan hiragana dan katakananya.';

  @override
  String get widgetSave => 'Simpan';

  @override
  String get widgetPinAsked =>
      'Konfirmasi di jendela yang muncul untuk memasang widget di beranda.';

  @override
  String get widgetManualTitle => 'Tambahkan secara manual';

  @override
  String widgetManualSteps(String name) {
    return 'Peluncur ponselmu tidak bisa menambah widget dari aplikasi. Tekan lama bagian kosong di layar beranda, pilih Widget, cari Japanese Flow, lalu seret widget $name ke beranda.';
  }

  @override
  String get widgetReveal => 'Lihat bacaan';

  @override
  String get widgetExample => 'Contoh kata';

  @override
  String get widgetWrite => 'Tulis';

  @override
  String get widgetMore => 'Lagi';

  @override
  String get widgetQuizTitle => 'Kuis kana';

  @override
  String get widgetQuizAsk => 'Bacanya apa?';

  @override
  String get widgetQuizRight => 'Benar!';

  @override
  String widgetQuizWrong(String kana, String romaji) {
    return 'Hampir! $kana = $romaji';
  }

  @override
  String get widgetQuizNext => 'Kana berikutnya';

  @override
  String widgetQuizScore(String right, String total) {
    return 'Hari ini: $right benar dari $total';
  }

  @override
  String get widgetShuffle => 'Kana lain';

  @override
  String get widgetOpen => 'Buka cara menulis';

  @override
  String get widgetSettings => 'Atur kana widget';

  @override
  String get groupApp => 'Aplikasi';

  @override
  String get navSettings => 'Pengaturan';

  @override
  String get settingsOutside => 'Belajar di luar aplikasi';

  @override
  String get settingsLook => 'Tampilan';

  @override
  String get settingsLock => 'Layar kunci';

  @override
  String get settingsLockOff => 'Mati';

  @override
  String settingsLockOn(String style) {
    return 'Aktif · gaya $style';
  }

  @override
  String settingsWidgetsValue(int kinds, int count) {
    return '$kinds jenis · terpasang $count';
  }

  @override
  String get settingsAboutRow => 'Tentang Japanese Flow';

  @override
  String settingsAboutValue(String version) {
    return 'Versi $version · data goresan KanjiVG';
  }

  @override
  String get aboutTitle => 'Tentang';

  @override
  String aboutVersion(String version) {
    return 'Versi $version';
  }

  @override
  String get privacyPolicy => 'Kebijakan privasi';

  @override
  String get accountSettingsHint => 'Layar kunci, widget, tema, bahasa';

  @override
  String get kanaMirip => 'Mirip';

  @override
  String get miripHintIntro => 'Huruf mirip dikelompokkan.';

  @override
  String get miripHintBlue => 'Biru';

  @override
  String get miripHintRest => '= goresan yang ditambah atau yang berbeda.';

  @override
  String get miripKindAdded => 'Tambah goresan';

  @override
  String get miripKindSameBody => 'Badan sama, beda di sini';

  @override
  String get miripKindTurned => 'Diputar / dicermin';

  @override
  String get miripKindDirection => 'Arah goresan';

  @override
  String get miripPlayHint => 'Ketuk untuk memutar';

  @override
  String get miripPartStroke => '+ coret';

  @override
  String get miripPartLoop => '+ ikal';

  @override
  String get miripPartLine => '+ garis';

  @override
  String get miripPartPost => '+ tiang';

  @override
  String get miripPartDot => '+ titik';

  @override
  String get miripPartTop => '+ atas';

  @override
  String get miripPartMiddle => '+ tengah';

  @override
  String get miripPartFlat => '+ datar';

  @override
  String get miripPartMirror => 'cermin';

  @override
  String get miripPartTurn => 'putar';

  @override
  String get miripTipH1 => 'お punya titik di kanan atas, あ tidak.';

  @override
  String get miripTipH2 => 'り: garis kanan jauh lebih panjang.';

  @override
  String get miripTipH3 => 'に = こ + tiang kiri.';

  @override
  String get miripTipH4 => 'Atasnya beda: う titik, ら garis miring.';

  @override
  String get miripTipH5 => 'き = さ + garis datar. ち = さ dibalik.';

  @override
  String get miripTipH6 => 'へ = く diputar.';

  @override
  String get miripTipH7 => 'ほ = は + garis atas. ほ = ま + tiang kiri.';

  @override
  String get miripTipH8 => 'つ = し diputar.';

  @override
  String get miripTipH9 => 'む seperti す, ditambah ekor dan titik.';

  @override
  String get miripTipH10 => 'Kiri sama. Kanan: た こ kecil, な titik + ikal.';

  @override
  String get miripTipH11 => 'め = の + coret. ぬ = め + ikal kecil.';

  @override
  String get miripTipH12 =>
      'Badannya sama. Ujung kanan: ね ikal, れ keluar, わ melengkung.';

  @override
  String get miripTipH13 => 'る = ろ + ikal di bawah.';

  @override
  String get miripTipK1 =>
      'シ ン: goresan panjang naik dari bawah. ツ ソ: turun dari atas.';

  @override
  String get miripTipK2 =>
      'ア: kaki panjang ke kiri bawah. マ: ujungnya masuk ke tengah. ム: sudut di kiri bawah + titik.';

  @override
  String get miripTipK3 => 'ウ = ワ + titik di atas.';

  @override
  String get miripTipK4 => 'Dari フ: garis di atas = ラ, garis di tengah = ヲ.';

  @override
  String get miripTipK5 =>
      'タ = ク + garis kecil di dalam. ケ: garis datar keluar ke kanan.';

  @override
  String get miripTipK6 =>
      'ロ = コ + tiang kiri. ヨ = コ + garis tengah. ユ: garis bawah keluar.';

  @override
  String get miripTipK7 => 'メ dan ナ sama-sama dari ノ.';

  @override
  String get miripTipK8 =>
      'ハ: dua kaki terpisah. ル: kaki kanan berkait. レ: satu goresan.';

  @override
  String get miripTipK9 => 'チ: atas miring. テ: atas datar.';

  @override
  String get miripTipK10 => 'ヌ = ス + coret di tengah.';

  @override
  String get miripTipK11 =>
      'Tengahnya sama. オ: satu kaki kiri. ホ: dua titik di samping.';

  @override
  String miripStandalone(int count) {
    return 'Tanpa kembaran ($count)';
  }

  @override
  String get miripMarks => 'Dakuten dan handakuten';

  @override
  String get miripMarksTip => 'Dua garis = b. Lingkaran kecil = p.';

  @override
  String miripSameSound(String ji1, String ji2, String zu1, String zu2) {
    return '$ji1/$ji2 dan $zu1/$zu2 bunyinya sama: ji dan zu.';
  }

  @override
  String get miripSize => 'Besar dan kecil';

  @override
  String get miripSmall => 'kecil';

  @override
  String miripSmallTip(String pair, String word, String wordRomaji) {
    return 'Kecil = menempel ke huruf sebelumnya: $pair = kya, $word = $wordRomaji.';
  }

  @override
  String get miripLikeKatakana => 'Mirip katakana';

  @override
  String get miripLikeHiragana => 'Mirip hiragana';

  @override
  String get lockStyleMirip => 'Mirip';

  @override
  String lockPoolGroups(int count) {
    return '$count kelompok dalam acakan';
  }

  @override
  String lockMiripFooter(String script) {
    return 'Huruf mirip · $script';
  }

  @override
  String get widgetMiripName => 'Huruf mirip';

  @override
  String get widgetMiripDesc =>
      'Satu kelompok huruf mirip, digambar dengan bedanya.';

  @override
  String get widgetTellApartName => 'Bedakan';

  @override
  String get widgetTellApartDesc =>
      'Kuis: pilih yang benar di antara huruf mirip, dengan skor harian.';

  @override
  String get widgetMiripSetup => 'Buka pengaturan widget';

  @override
  String get widgetMiripNext => 'Kelompok lain';

  @override
  String get widgetMiripOpen => 'Buka di tab Mirip';

  @override
  String widgetTellApartAsk(String romaji) {
    return 'Mana yang $romaji?';
  }

  @override
  String get widgetTellApartWhich => 'yang mana?';

  @override
  String get widgetTellApartNext => 'Berikutnya';

  @override
  String get widgetConfigScriptsHint =>
      'Pilih huruf yang kelompok miripnya muncul di widget ini.';

  @override
  String widgetMiripPool(int count) {
    return '$count kelompok huruf mirip';
  }

  @override
  String get widgetArtPreparing => 'Menyiapkan gambar…';

  @override
  String get widgetTellApartSample => 'Mana yang ne?';

  @override
  String get groupVocab => 'Kosakata';

  @override
  String get navN5 => 'N5 Flashcard';

  @override
  String get navN4 => 'N4 Flashcard';

  @override
  String get navN3 => 'N3 Flashcard';

  @override
  String get badgeNew => 'Baru';

  @override
  String n5ProgressOf(int total) {
    return '/ $total hafal';
  }

  @override
  String n5Waiting(int count) {
    return '$count kartu Belum menunggu hari ini';
  }

  @override
  String get n5WaitingNone => 'Tidak ada kartu yang menunggu hari ini';

  @override
  String get n5SectionCards => 'Kartu';

  @override
  String get n5Front => 'Tulisan di depan';

  @override
  String get n5FrontKana => 'Kana';

  @override
  String get n5FrontKanji => 'Kanji';

  @override
  String get n5Direction => 'Arah';

  @override
  String get n5DirToMeaning => 'Jepang → Arti';

  @override
  String get n5DirToJapanese => 'Arti → Jepang';

  @override
  String get n5Order => 'Urutan';

  @override
  String get n5OrderShuffle => 'Acak semua';

  @override
  String get n5OrderReviewsFirst => 'Ulangan dulu, kata baru acak';

  @override
  String get n5OrderNotYetFirst => 'Urutan daftar';

  @override
  String get n5OrderShuffleHint => 'Kartu ulangan dan kata baru dicampur acak.';

  @override
  String get n5OrderReviewsFirstHint =>
      'Kartu yang jatuh tempo dan Belum lebih dulu, lalu kata baru secara acak.';

  @override
  String get n5OrderNotYetFirstHint =>
      'Kartu ulangan dulu, lalu kata baru urut kana (あ, い, う…).';

  @override
  String get n5OrderSheetTitle => 'Urutan kartu';

  @override
  String get n5OrderSheetSubtitle => 'Berlaku untuk sesi berikutnya.';

  @override
  String get n5OrderDefault => 'Bawaan';

  @override
  String get n5Topics => 'Topik';

  @override
  String get n5TopicAll => 'Semua';

  @override
  String n5TopicMore(int count) {
    return '+ $count lagi';
  }

  @override
  String get n5TopicLess => 'Lebih sedikit';

  @override
  String get n5TopicUngkapan => 'Salam & ungkapan';

  @override
  String get n5TopicOrang => 'Perkenalan & orang';

  @override
  String get n5TopicKeluarga => 'Keluarga';

  @override
  String get n5TopicTubuh => 'Tubuh & kesehatan';

  @override
  String get n5TopicMakanan => 'Makanan & minuman';

  @override
  String get n5TopicRumah => 'Rumah';

  @override
  String get n5TopicTempat => 'Kota & tempat';

  @override
  String get n5TopicPerjalanan => 'Perjalanan & arah';

  @override
  String get n5TopicBelanja => 'Belanja & uang';

  @override
  String get n5TopicSekolah => 'Sekolah & belajar';

  @override
  String get n5TopicPekerjaan => 'Pekerjaan';

  @override
  String get n5TopicHobi => 'Hobi & liburan';

  @override
  String get n5TopicPakaian => 'Pakaian';

  @override
  String get n5TopicAlam => 'Cuaca & alam';

  @override
  String get n5TopicWaktu => 'Waktu & tanggal';

  @override
  String get n5TopicAngka => 'Angka';

  @override
  String get n5TopicBenda => 'Benda';

  @override
  String get n5TopicKataKerja => 'Kata kerja';

  @override
  String get n5TopicKataSifat => 'Kata sifat';

  @override
  String get n5TopicKataTunjuk => 'Kata tunjuk & tanya';

  @override
  String get n5TopicKeterangan => 'Kata keterangan & lainnya';

  @override
  String get n5TopicHubungan => 'Orang & hubungan';

  @override
  String get n5TopicPerasaan => 'Perasaan';

  @override
  String get n5TopicKomunikasi => 'Komunikasi & janji';

  @override
  String get n5TopicHarian => 'Kegiatan sehari-hari';

  @override
  String get n5TopicKendaraan => 'Kendaraan & lalu lintas';

  @override
  String get n5TopicWisata => 'Wisata & liburan';

  @override
  String get n5TopicOlahraga => 'Hobi & olahraga';

  @override
  String get n5TopicDunia => 'Dunia & berita';

  @override
  String get n5TopicMasalah => 'Masalah & kejadian';

  @override
  String get n5TopicKepribadian => 'Kepribadian & penampilan';

  @override
  String get n5TopicKarier => 'Mencari kerja';

  @override
  String get n5TopicKomputer => 'Komputer & internet';

  @override
  String get n5Start => 'Mulai belajar';

  @override
  String get n5NothingToday =>
      'Semua kartu di topik ini sudah hafal untuk hari ini. Kembali lagi besok, atau pilih topik lain.';

  @override
  String get n5TapToFlip => 'Ketuk kartu untuk membalik';

  @override
  String get n5Flip => 'Balik kartu';

  @override
  String get n5LabelKanji => 'Kanji';

  @override
  String get n5LabelKanaRomaji => 'Kana · Romaji';

  @override
  String get n5LabelKanaUsual => 'Biasa ditulis kana';

  @override
  String get n5LabelRomaji => 'Romaji';

  @override
  String get n5LabelMeaning => 'Arti';

  @override
  String get n5LabelExample => 'Contoh';

  @override
  String n5AlsoRead(String alts) {
    return 'juga: $alts';
  }

  @override
  String get n5SpeakExample => 'Dengarkan contoh';

  @override
  String get n5TapLetters => 'Ketuk huruf untuk cara menulis';

  @override
  String get n5NotYet => 'Belum';

  @override
  String get n5Known => 'Hafal';

  @override
  String n5AnswerHint(int days) {
    return 'Belum: muncul lagi di sesi ini · Hafal: muncul lagi dalam $days hari';
  }

  @override
  String get n5Speak => 'Dengarkan';

  @override
  String get n5VoiceTitle => 'Suara Jepang belum ada di HP ini';

  @override
  String get n5VoiceBody =>
      'Tombol suara memakai suara bahasa Jepang dari HP-mu, tanpa internet. Pasang dulu sekali:';

  @override
  String get n5VoiceStep1 =>
      'Buka Setelan HP › Setelan tambahan / Sistem › Bahasa & input › Output text-to-speech.';

  @override
  String get n5VoiceStep2 =>
      'Pilih mesin Google, ketuk ikon gerigi › Instal data suara › Jepang (日本語) dan unduh.';

  @override
  String get n5VoiceStep3 => 'Kembali ke kartu dan ketuk tombol suara lagi.';

  @override
  String get n5VoiceOk => 'Mengerti';

  @override
  String get n5DoneTitle => 'Sesi selesai!';

  @override
  String n5DoneSummary(int known, int notYet) {
    return '$known kata hafal · $notYet kata belum';
  }

  @override
  String get n5DoneBack => 'Kembali ke N5 Flashcard';

  @override
  String get n5DoneAgain => 'Belajar lagi';

  @override
  String get n5KanjiTitle => 'Kanji';

  @override
  String n5KanjiInfo(int count, String word) {
    return '$count goresan · dari $word';
  }

  @override
  String n5SmallKana(String sound) {
    return '$sound kecil';
  }

  @override
  String get creditTanos =>
      'Daftar kata N5: JLPT Resources Jonathan Waller, tanos.co.uk (CC BY)';

  @override
  String get creditJmdict =>
      'Bacaan dan arti Inggris: JMdict, EDRDG (CC BY-SA 4.0)';

  @override
  String get creditJtc =>
      'Daftar kata N5-N3: Japan Tech Career (japantechcareer.com)';

  @override
  String get n5MoreActions => 'Lainnya';

  @override
  String get n5ResetMenu => 'Atur ulang progres…';

  @override
  String get n5ResetTitle => 'Atur ulang progres?';

  @override
  String get n5ResetBody =>
      'Kartu yang dipilih kembali menjadi Belum dan jadwal ulangnya dihapus. Pengaturan kartu tidak berubah. Tidak bisa dibatalkan.';

  @override
  String n5ResetTopic(String topic) {
    return 'Topik ini: $topic';
  }

  @override
  String get n5ResetAll => 'Semua kartu';

  @override
  String n5ResetCounts(int count, int known) {
    return '$count kartu · $known hafal';
  }

  @override
  String get n5ResetCancel => 'Batal';

  @override
  String get n5ResetConfirm => 'Atur ulang';

  @override
  String n5ResetDone(String scope, int count) {
    return 'Progres $scope diatur ulang ($count kartu)';
  }

  @override
  String get n5ResetScopeAll => 'semua kartu';

  @override
  String n5ResumeLine(int at, int total) {
    return 'Sesi belum selesai: kartu $at dari $total';
  }

  @override
  String n5Resume(int at, int total) {
    return 'Lanjutkan · $at/$total';
  }

  @override
  String get n5NewSession => 'Mulai sesi baru';

  @override
  String n5LetterStrokes(int count) {
    return '$count goresan';
  }

  @override
  String get miripThis => 'ini';

  @override
  String miripSheetNone(String letter) {
    return 'Tidak ada huruf yang mirip dengan $letter di daftar kami.';
  }

  @override
  String get miripSheetNoneHint =>
      'Tab Mirip tetap ada; angka di tab menunjukkan berapa huruf mirip.';

  @override
  String miripSheetCount(int count) {
    return '$count huruf mirip';
  }

  @override
  String miripCrossTip(String hiragana, String katakana, String romaji) {
    return '$hiragana (hiragana) dan $katakana (katakana) sama-sama dibaca $romaji. Katakana lebih lurus dan bersudut.';
  }

  @override
  String get miripPartPart => '+ bagian';

  @override
  String get miripTipJ1 =>
      '末: garis atas lebih panjang. 未: garis bawah lebih panjang.';

  @override
  String get miripTipJ2 =>
      '土: garis bawah lebih panjang. 士: garis atas lebih panjang.';

  @override
  String get miripTipJ3 =>
      '人: kaki kiri yang panjang. 入: kaki kanan yang panjang, mulai dari atas.';

  @override
  String get miripTipJ4 =>
      '日 + garis = 目. 日 + titik di atas = 白. 白 + garis di atas = 百.';

  @override
  String get miripTipJ5 =>
      'Sama-sama ada titik di atas. 白: 1 garis di dalam, 自: 2 garis.';

  @override
  String get miripTipJ6 =>
      '大 + titik di kanan atas = 犬. 大 + titik di bawah = 太.';

  @override
  String get miripTipJ7 =>
      'Kiri sama (イ). Kanan: 休 = 木, 体 = 本 (garis pendek di bawah).';

  @override
  String get miripTipJ8 => '本 = 木 + garis pendek di bawah.';

  @override
  String get miripTipJ9 =>
      '右: ノ menembus ke atas, bawahnya 口. 左: bawahnya 工. 石: garis datar paling atas, bawahnya 口.';

  @override
  String get miripTipJ10 => 'Goresan pertama: 千 miring, 干 datar.';

  @override
  String get miripTipJ11 => '力 + garis di atas = 万. 万 + titik di atas = 方.';

  @override
  String get miripTipJ12 => 'Titiknya: 玉 di kanan bawah, 主 di atas.';

  @override
  String get miripTipJ13 => 'Garis tegak: 牛 menembus ke atas, 午 tidak.';

  @override
  String get miripTipJ14 =>
      'Goresan miring: 天 mulai di bawah garis atas, 夫 menembus ke atas. 失 = 夫 + ノ kecil di kiri atas.';

  @override
  String get miripTipJ15 =>
      'Garis tengah: 田 di dalam, 由 keluar ke atas, 申 keluar atas dan bawah.';

  @override
  String get miripTipJ16 =>
      'Kanan sama (寺). Kiri: 待 彳 (jalan), 持 扌 (tangan), 特 牛 (sapi), 時 日 (matahari).';

  @override
  String get miripTipJ17 =>
      'Gerbang 門 sama. Di dalam: 間 日, 問 口 (mulut = tanya), 聞 耳 (telinga = dengar).';

  @override
  String get miripTipJ18 => 'Di dalam gerbang: 開 (buka) 开, 閉 (tutup) 才.';

  @override
  String get miripTipJ19 => 'Bawah sama (貝). Atas: 買 罒, 員 口.';

  @override
  String get miripTipJ20 =>
      'Kanan sama (売). Kiri: 読 言 (kata = membaca), 続 糸 (benang = berlanjut).';

  @override
  String get miripTipJ21 => 'Kiri sama (女). Kanan: 姉 市, 妹 未.';

  @override
  String get miripTipJ22 =>
      'Kanan sama (青). Kiri: 晴 日 (cerah), 清 氵 (air = bersih), 情 忄 (hati = perasaan).';

  @override
  String get miripTipJ23 =>
      'Kanan sama. Kiri: 険 阝 (bukit = bahaya), 験 馬 (kuda = uji), 検 木 (kayu = periksa).';

  @override
  String get miripTipJ24 =>
      'Kanan sama. Kiri: 識 言 (kata = pengetahuan), 職 耳 (telinga = pekerjaan).';

  @override
  String get miripTipJ25 =>
      'Kanan sama. Kiri: 輪 車 (roda = cincin), 論 言 (kata = pendapat).';

  @override
  String get miripTipJ26 =>
      'Atap sama. Bawah: 今 = 一 + フ, 令 = 丶 + 卩 (ada garis tegak).';

  @override
  String get miripTipJ27 =>
      'Atas sama. Bawah: 鳥 4 titik (灬), 島 山 (gunung = pulau).';

  @override
  String get miripTipJ28 => '母 + ノ一 di atas = 毎. 毎 + 氵 (air) = 海 (laut).';

  @override
  String get miripTipJ29 => '外 = 夕 + ト di kanan.';

  @override
  String get miripTipJ30 =>
      '北: kedua sisi saling membelakangi. 比: kedua sisi menghadap ke arah yang sama.';

  @override
  String get miripTipJ31 => '字 = 宀 (atap) + 子.';

  @override
  String get miripTipJ32 =>
      'Kiri sama (立 + 木). Kanan: 新 斤 (kapak), 親 見 (melihat).';

  @override
  String get miripTipJ33 =>
      'Kanan sama. Kiri: 経 糸 (benang), 軽 車 (kendaraan = ringan).';

  @override
  String get miripTipJ34 =>
      'Kanan sama. Kiri: 場 土 (tanah = tempat), 湯 氵 (air = air panas).';

  @override
  String get miripTipJ35 =>
      'Kiri sama (飠 makanan). Kanan: 飲 欠 (minum), 飯 反 (nasi).';

  @override
  String get miripTipJ36 => '丸 = 九 + titik.';

  @override
  String get miripTipJ37 => '少 = 小 + goresan miring panjang di bawah.';

  @override
  String get miripTipJ38 =>
      'Tengah sama (袁). 遠: ⻌ (jalan = jauh) di kiri bawah. 園: kotak 囗 di sekeliling (taman).';

  @override
  String get miripTipJ39 =>
      'Badan sama (日 di garis tegak). 東: kaki ノ㇏ di bawah. 車: garis datar panjang di bawah.';

  @override
  String get miripTipJ40 => 'Atas sama (雨 hujan). Bawah: 雪 ヨ, 電 申 dengan ekor.';

  @override
  String get miripTipJ41 =>
      'Kiri dan atas sama. Kanan bawah: 旅 bengkok seperti 衣, 族 矢 (anak panah).';

  @override
  String get miripTipJ42 =>
      'Kanan sama (主). Kiri: 住 イ (orang = tinggal), 注 氵 (air = menuang).';

  @override
  String get miripTipJ43 => '洗 = 氵 (air) + 先: mencuci.';

  @override
  String get miripTipJ44 => '道 = 首 + ⻌ (jalan).';

  @override
  String get miripTipJ45 => '貸 = 代 + 貝 (uang) di bawah: meminjamkan.';

  @override
  String get miripTipJ46 => '暑 = 日 (matahari) di atas + 者: panas.';

  @override
  String get miripTipJ47 =>
      'Kanan sama. Kiri: 帰 dua goresan pendek, 婦 女 (perempuan).';

  @override
  String get miripTipJ48 => 'Kanan sama (斗). Kiri: 料 米 (beras), 科 禾 (padi).';

  @override
  String get miripTipJ49 => 'Kanan sama (阝). Kiri: 部 立 + 口, 都 者.';

  @override
  String get miripTipJ50 => '校 = 木 (kayu) + 交: sekolah.';
}
