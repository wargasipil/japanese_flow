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

  test('the deck is the N5 vocabulary, each word once and complete', () {
    expect(deck.words.length, inInclusiveRange(650, 720));
    final keys = deck.words.map((w) => w.key).toSet();
    expect(keys.length, deck.words.length, reason: 'duplicate word');
    for (final w in deck.words) {
      expect(w.word, isNotEmpty);
      expect(w.kana, isNotEmpty);
      expect(w.romaji, matches(RegExp(r"^[a-zāīūēō' ]+$")), reason: w.key);
      expect(w.en.trim(), isNotEmpty, reason: w.key);
      expect(w.id.trim(), isNotEmpty, reason: w.key);
      expect(
        w.kana.split('').every((c) => isKanaChar(c) || c == 'ー'),
        isTrue,
        reason: '${w.key}: kana line has other letters',
      );
    }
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

  test('every word is in exactly one topic and the counts add up', () {
    final counts = deck.counts;
    expect(counts.keys.toSet(), N5Topic.values.toSet());
    expect(counts.values.reduce((a, b) => a + b), deck.words.length);
    for (final t in N5Topic.values) {
      expect(counts[t], greaterThan(0), reason: '$t has no words');
    }
  });

  test('kana-only words show kana in both scripts', () {
    final kore = deck.words.firstWhere((w) => w.kana == 'これ');
    expect(kore.kanaOnly, isTrue);
    expect(kore.word, 'これ');
    final school = deck.words.firstWhere((w) => w.word == '学校');
    expect(school.kanaOnly, isFalse);
  });

  test('every letter of the deck has strokes, except ー', () {
    final missing = <String>{};
    for (final w in deck.words) {
      for (final c in (w.word + w.kana).split('')) {
        if (c == 'ー') continue;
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
    expect(kanji.length, greaterThan(300));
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
