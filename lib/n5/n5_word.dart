import '../l10n/app_localizations.dart';

/// The topics of the flashcard decks. Each level's deck lists its own
/// topics in chip order (`assets/<level>/deck.json` "topics"); every word
/// is in exactly one. The names are the stored ids (deck files, the saved
/// topic choice): never rename one. N5 (1.2.0, merged with the JTC list)
/// uses the first 21; N4 (1.3.0) adds 9; N3 (1.4.0) adds 3.
enum N5Topic {
  ungkapan,
  orang,
  keluarga,
  tubuh,
  makanan,
  rumah,
  tempat,
  perjalanan,
  belanja,
  sekolah,
  pekerjaan,
  hobi,
  pakaian,
  alam,
  waktu,
  angka,
  benda,
  kataKerja,
  kataSifat,
  kataTunjuk,
  keterangan,

  // N4 (1.3.0): its own situations from the JTC N4 themes; it shares
  // keluarga, tubuh, makanan, rumah, tempat, belanja, sekolah, pekerjaan,
  // pakaian, alam, waktu and the word types with N5.
  hubungan,
  perasaan,
  komunikasi,
  harian,
  kendaraan,
  wisata,
  olahraga,
  dunia,
  masalah,

  // N3 (1.4.0): its JTC N3 themes folded like N4's, sharing N4's
  // situations; new are a person's character and looks, job hunting and
  // computers.
  kepribadian,
  karier,
  komputer;

  String label(AppLocalizations l) => switch (this) {
    ungkapan => l.n5TopicUngkapan,
    orang => l.n5TopicOrang,
    keluarga => l.n5TopicKeluarga,
    tubuh => l.n5TopicTubuh,
    makanan => l.n5TopicMakanan,
    rumah => l.n5TopicRumah,
    tempat => l.n5TopicTempat,
    perjalanan => l.n5TopicPerjalanan,
    belanja => l.n5TopicBelanja,
    sekolah => l.n5TopicSekolah,
    pekerjaan => l.n5TopicPekerjaan,
    hobi => l.n5TopicHobi,
    pakaian => l.n5TopicPakaian,
    alam => l.n5TopicAlam,
    waktu => l.n5TopicWaktu,
    angka => l.n5TopicAngka,
    benda => l.n5TopicBenda,
    kataKerja => l.n5TopicKataKerja,
    kataSifat => l.n5TopicKataSifat,
    kataTunjuk => l.n5TopicKataTunjuk,
    keterangan => l.n5TopicKeterangan,
    hubungan => l.n5TopicHubungan,
    perasaan => l.n5TopicPerasaan,
    komunikasi => l.n5TopicKomunikasi,
    harian => l.n5TopicHarian,
    kendaraan => l.n5TopicKendaraan,
    wisata => l.n5TopicWisata,
    olahraga => l.n5TopicOlahraga,
    dunia => l.n5TopicDunia,
    masalah => l.n5TopicMasalah,
    kepribadian => l.n5TopicKepribadian,
    karier => l.n5TopicKarier,
    komputer => l.n5TopicKomputer,
  };
}

/// Whether [char] is a kanji (or the repeat mark 々), not kana.
bool isKanjiChar(String char) {
  final c = char.codeUnitAt(0);
  return (c >= 0x4E00 && c <= 0x9FFF) ||
      (c >= 0x3400 && c <= 0x4DBF) ||
      c == 0x3005;
}

/// One card of a deck: 学校 / がっこう / gakkō / sekolah, and (most cards)
/// an example sentence from the JTC list.
class N5Word {
  const N5Word({
    required this.word,
    required this.kana,
    required this.romaji,
    required this.topic,
    required this.en,
    required this.id,
    this.example,
    this.exampleId,
    this.also,
  });

  factory N5Word.fromJson(Map<String, dynamic> json) => N5Word(
    word: json['w'] as String,
    kana: json['k'] as String,
    romaji: json['r'] as String,
    topic: N5Topic.values.byName(json['t'] as String),
    en: json['en'] as String?,
    id: json['id'] as String,
    example: json['x'] as String?,
    exampleId: json['xi'] as String?,
    also: json['a'] as String?,
  );

  /// How it is usually written: with kanji (学校), or the kana when the word
  /// is normally written in kana (これ, コーヒー).
  final String word;
  final String kana;

  /// Hepburn with long-vowel macrons (gakkō).
  final String romaji;
  final N5Topic topic;

  /// The English meaning; null when there is none (English mode then shows
  /// the Indonesian).
  final String? en;
  final String id;

  /// An example sentence in Japanese; ①② parts are on their own lines.
  final String? example;

  /// The example's Indonesian translation (lines like [example]).
  final String? exampleId;

  /// Other readings or spellings ("し" for 四): shown as "juga: し".
  final String? also;

  /// A stable key for the saved progress (the deck order may change).
  String get key => '$word|$kana';

  /// Whether the word is normally written in kana alone.
  bool get kanaOnly => !word.split('').any(isKanjiChar);

  /// The meaning in the app's language (Indonesian, or English; Indonesian
  /// when the card has no English).
  String meaning(String languageCode) => languageCode == 'en' ? (en ?? id) : id;
}
