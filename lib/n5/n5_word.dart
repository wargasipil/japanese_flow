import '../l10n/app_localizations.dart';

/// The topics of the N5 deck, in the order of the chips. Every word is in
/// exactly one (`tool/n5/n5_meanings.tsv`); the names are the ids in
/// `assets/n5/deck.json`.
enum N5Topic {
  angka,
  waktu,
  keluarga,
  orang,
  tubuh,
  makanan,
  tempat,
  alam,
  benda,
  kegiatan,
  kataKerja,
  kataSifat,
  kataTunjuk,
  keterangan,
  ungkapan,
  lainnya;

  String label(AppLocalizations l) => switch (this) {
    angka => l.n5TopicAngka,
    waktu => l.n5TopicWaktu,
    keluarga => l.n5TopicKeluarga,
    orang => l.n5TopicOrang,
    tubuh => l.n5TopicTubuh,
    makanan => l.n5TopicMakanan,
    tempat => l.n5TopicTempat,
    alam => l.n5TopicAlam,
    benda => l.n5TopicBenda,
    kegiatan => l.n5TopicKegiatan,
    kataKerja => l.n5TopicKataKerja,
    kataSifat => l.n5TopicKataSifat,
    kataTunjuk => l.n5TopicKataTunjuk,
    keterangan => l.n5TopicKeterangan,
    ungkapan => l.n5TopicUngkapan,
    lainnya => l.n5TopicLainnya,
  };
}

/// Whether [char] is a kanji (or the repeat mark 々), not kana.
bool isKanjiChar(String char) {
  final c = char.codeUnitAt(0);
  return (c >= 0x4E00 && c <= 0x9FFF) ||
      (c >= 0x3400 && c <= 0x4DBF) ||
      c == 0x3005;
}

/// One card of the deck: 学校 / がっこう / gakkō / sekolah.
class N5Word {
  const N5Word({
    required this.word,
    required this.kana,
    required this.romaji,
    required this.topic,
    required this.en,
    required this.id,
  });

  factory N5Word.fromJson(Map<String, dynamic> json) => N5Word(
    word: json['w'] as String,
    kana: json['k'] as String,
    romaji: json['r'] as String,
    topic: N5Topic.values.byName(json['t'] as String),
    en: json['en'] as String,
    id: json['id'] as String,
  );

  /// How it is usually written: with kanji (学校), or the kana when the word
  /// is normally written in kana (これ, コーヒー).
  final String word;
  final String kana;

  /// Hepburn with long-vowel macrons (gakkō).
  final String romaji;
  final N5Topic topic;
  final String en;
  final String id;

  /// A stable key for the saved progress (the deck order may change).
  String get key => '$word|$kana';

  /// Whether the word is normally written in kana alone.
  bool get kanaOnly => !word.split('').any(isKanjiChar);

  /// The meaning in the app's language (Indonesian, or English).
  String meaning(String languageCode) => languageCode == 'en' ? en : id;
}
