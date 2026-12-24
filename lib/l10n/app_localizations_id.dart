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
}
