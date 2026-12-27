import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_flow/n5/char_strokes.dart';
import 'package:japanese_flow/n5/n5_deck.dart';
import 'package:japanese_flow/n5/n5_letters.dart';
import 'package:japanese_flow/n5/n5_word.dart';
import 'package:japanese_flow/strokes/svg_path.dart';

void main() {
  final deck = N5Deck.fromJson(File('assets/n5/deck.json').readAsStringSync());
  final strokes = CharStrokes.merge(
    File('assets/kana_strokes.json').readAsStringSync(),
    File('assets/n5/strokes.json').readAsStringSync(),
  );

  /// Signs in a word that are not letters: ー, the ～ of affixes (～人),
  /// the 、 of "に、さんにち".
  bool isSign(String c) => c == 'ー' || c == '～' || c == '、';

  test('the deck is the merged N5 vocabulary, each word once and complete', () {
    // Our 690 (Tanos + old 4級) + the JTC N5 words we lacked.
    expect(deck.words.length, inInclusiveRange(1250, 1400));
    final keys = deck.words.map((w) => w.key).toSet();
    expect(keys.length, deck.words.length, reason: 'duplicate word');
    for (final w in deck.words) {
      expect(w.word, isNotEmpty);
      expect(w.kana, isNotEmpty);
      expect(w.romaji, matches(RegExp(r"^[a-zāīūēō' ~,!]+$")), reason: w.key);
      expect(w.meaning('en').trim(), isNotEmpty, reason: w.key);
      expect(w.id.trim(), isNotEmpty, reason: w.key);
      expect(
        w.kana.split('').every((c) => isKanaChar(c) || isSign(c)),
        isTrue,
        reason: '${w.key}: kana line has other letters',
      );
    }
    // Every card has its English (JMdict or written by hand).
    expect(deck.words.where((w) => w.en == null), isEmpty);
  });

  test('the merge keeps our 690 words exactly (saved progress stays)', () {
    final base = jsonDecode(File('tool/n5/n5_base.json').readAsStringSync());
    final rows = File('tool/n5/n5_meanings.tsv').readAsLinesSync().skip(1);
    final meanings = {
      for (final r in rows.where((r) => r.trim().isNotEmpty))
        '${r.split('\t')[0]}|${r.split('\t')[1]}': r.split('\t'),
    };
    final byKey = {for (final w in deck.words) w.key: w};
    expect(base, hasLength(690));
    for (final b in base as List) {
      final key = '${b['word']}|${b['kana']}';
      final w = byKey[key];
      expect(w, isNotNull, reason: 'lost $key');
      expect(w!.romaji, b['romaji'], reason: key);
      expect(w.en, meanings[key]![3].trim(), reason: key);
      expect(w.id, meanings[key]![4].trim(), reason: key);
    }
  });

  test('examples: Japanese, then the Indonesian, split right', () {
    final withExample = deck.words.where((w) => w.example != null).toList();
    expect(withExample.length, greaterThan(1000));
    final japanese = RegExp(r'[\u3041-\u30ff\u4e00-\u9fff]');
    for (final w in withExample) {
      final x = w.example!;
      expect(x, matches(japanese), reason: w.key);
      // No translation left in the sentence: a bracket then Latin text.
      expect(x, isNot(matches(RegExp(r'[（(]\s*[A-Za-z]'))), reason: w.key);
      if (w.exampleId case final xi?) {
        expect(xi, isNot(matches(japanese)), reason: w.key);
        expect(xi.trim(), isNotEmpty, reason: w.key);
        // ①② parts: one line each, in both.
        expect('②'.allMatches(xi).length, '②'.allMatches(x).length);
      }
      for (final part in ['②', '③']) {
        if (x.contains(part)) expect(x, contains('\n$part'), reason: w.key);
      }
    }
    // Every example of the N5 list has its translation.
    expect(withExample.where((w) => w.exampleId == null), isEmpty);
    final watashi = deck.words.firstWhere((w) => w.key == '私|わたし');
    expect(watashi.example, '私はミラーです。');
    expect(watashi.exampleId, 'Saya adalah Miller');
  });

  test('other readings: "juga" and merged JTC spellings', () {
    String? also(String key) => deck.words.firstWhere((w) => w.key == key).also;
    expect(also('四|よん'), 'し');
    expect(also('七|なな'), 'しち');
    expect(also('トイレ|トイレ'), 'おてあらい (お手洗い)');
    // A JTC word we lacked, with its JTC meaning and generated romaji.
    final hair = deck.words.firstWhere((w) => w.key == '髪|かみ');
    expect(
      (hair.id, hair.romaji, hair.topic),
      ('rambut', 'kami', N5Topic.tubuh),
    );
  });

  test('romaji: Hepburn with long-vowel macrons', () {
    String r(String word, String kana) =>
        deck.words.firstWhere((w) => w.word == word && w.kana == kana).romaji;
    expect(r('学校', 'がっこう'), 'gakkō');
    expect(r('先生', 'せんせい'), 'sensei');
    expect(r('大きい', 'おおきい'), 'ōkii');
    expect(r('お母さん', 'おかあさん'), 'okāsan');
    expect(r('コーヒー', 'コーヒー'), 'kōhī');
    expect(r('ちょっと', 'ちょっと'), 'chotto');
    // A godan verb's final う is its ending, not a long vowel.
    expect(r('吸う', 'すう'), 'suu');
    expect(r('向こう', 'むこう'), 'mukō');
    expect(r('金曜日', 'きんようび'), "kin'yōbi");
  });

  test('21 merged topics, every word in exactly one, the counts add up', () {
    expect(deck.topics, N5Topic.values.take(21).toList());
    expect(deck.topics.first, N5Topic.ungkapan);
    expect(deck.topics.last, N5Topic.keterangan);
    final counts = deck.counts;
    expect(counts.keys.toList(), deck.topics);
    expect(counts.values.reduce((a, b) => a + b), deck.words.length);
    for (final t in deck.topics) {
      expect(counts[t], greaterThan(9), reason: '$t has too few words');
    }
    // A word of a situation goes there (くすり: health), others by type.
    N5Topic topic(String key) =>
        deck.words.firstWhere((w) => w.key == key).topic;
    expect(topic('薬|くすり'), N5Topic.tubuh);
    expect(topic('大きい|おおきい'), N5Topic.kataSifat);
    expect(topic('着る|きる'), N5Topic.pakaian);
    expect(topic('駅|えき'), N5Topic.perjalanan);
  });

  test('kana-only words show kana in both scripts', () {
    final kore = deck.words.firstWhere((w) => w.kana == 'これ');
    expect(kore.kanaOnly, isTrue);
    expect(kore.word, 'これ');
    final school = deck.words.firstWhere((w) => w.word == '学校');
    expect(school.kanaOnly, isFalse);
  });

  test('every letter of the deck has strokes, except ー ～ 、', () {
    final missing = <String>{};
    for (final w in deck.words) {
      for (final c in (w.word + w.kana).split('')) {
        if (isSign(c)) continue;
        if (!isWritable(c)) missing.add('$c (not a letter, ${w.key})');
        if (!strokes.has(c)) missing.add(c);
      }
    }
    expect(missing, isEmpty);
    for (final small in 'っゃゅょぁぃぅぇぉッャュョァィゥェォ'.split('')) {
      expect(strokes.has(small), isTrue, reason: small);
    }
  });

  test('every stroke of the N5 file parses', () {
    final file = CharStrokes.merge(
      '{}',
      File(CharStrokes.asset).readAsStringSync(),
    );
    final kanji = deck.words
        .expand((w) => w.word.split(''))
        .where(isKanjiChar)
        .toSet();
    expect(kanji.length, greaterThan(600));
    for (final c in kanji) {
      final d = file.drawing(c);
      expect(d.length, greaterThan(0), reason: c);
      for (final s in d.strokes) {
        expect(s.path.getBounds().isFinite, isTrue, reason: c);
      }
    }
    expect(file.drawing('学').length, 8);
    expect(file.drawing('っ').length, greaterThan(0));
    // The parser itself.
    expect(parseSvgStroke('M10,10c1,1,2,2,3,3').start, const Offset(10, 10));
  });

  test('the letter row: kanji first, then kana, each once', () {
    final school = deck.words.firstWhere((w) => w.word == '学校');
    expect(lettersOf(school), ['学', '校', 'が', 'っ', 'こ', 'う']);
    final coffee = deck.words.firstWhere((w) => w.kana == 'コーヒー');
    expect(lettersOf(coffee), ['コ', 'ヒ']);
    expect(kanaSound('っ'), 'tsu');
    expect(isSmallKana('ッ'), isTrue);
    expect(kanaSound('が'), 'ga');
  });
}
