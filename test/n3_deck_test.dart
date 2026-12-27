import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_flow/n5/char_strokes.dart';
import 'package:japanese_flow/n5/jlpt_level.dart';
import 'package:japanese_flow/n5/n5_deck.dart';
import 'package:japanese_flow/n5/n5_letters.dart';
import 'package:japanese_flow/n5/n5_word.dart';

/// The N3 deck (1.4.0): the JTC N3 list only, deduplicated
/// (tool/n5/jtc_level.py --level n3, settings in tool/n5/n3_config.py).
void main() {
  final deck = N5Deck.fromJson(
    File('assets/n3/deck.json').readAsStringSync(),
    level: JlptLevel.n3,
  );
  final kanaFile = File('assets/kana_strokes.json').readAsStringSync();
  final n5File = File('assets/n5/strokes.json').readAsStringSync();
  final n4File = File('assets/n4/strokes.json').readAsStringSync();
  final n3File = File('assets/n3/strokes.json').readAsStringSync();
  final strokes = CharStrokes.mergeAll([kanaFile, n5File, n4File, n3File]);

  /// Not letters: ー, ～, 、 and digits.
  bool isSign(String c) =>
      c == 'ー' || c == '～' || c == '、' || RegExp(r'[0-9]').hasMatch(c);
  N5Word card(String key) => deck.words.firstWhere((w) => w.key == key);

  test('the N3 deck: the JTC N3 list, each word once and complete', () {
    expect(JlptLevel.shipped, [JlptLevel.n5, JlptLevel.n4, JlptLevel.n3]);
    // 1439 JTC rows, 62 of them repeats.
    expect(deck.words.length, inInclusiveRange(1340, 1420));
    final keys = deck.words.map((w) => w.key).toSet();
    expect(keys.length, deck.words.length, reason: 'duplicate word');
    for (final w in deck.words) {
      expect(w.word, isNotEmpty);
      expect(w.kana, isNotEmpty);
      expect(w.romaji, matches(RegExp(r"^[a-zāīūēō' ~,!]+$")), reason: w.key);
      expect(w.id.trim(), isNotEmpty, reason: w.key);
      expect(w.meaning('en').trim(), isNotEmpty, reason: w.key);
      expect(
        w.kana.split('').every((c) => isKanaChar(c) || isSign(c)),
        isTrue,
        reason: '${w.key}: kana line has other letters',
      );
    }
    // Every card has English (JMdict or written by hand).
    expect(deck.words.where((w) => w.en == null), isEmpty);
  });

  test('24 merged topics, every word in exactly one, the counts add up', () {
    expect(deck.topics, [
      N5Topic.keluarga,
      N5Topic.hubungan,
      N5Topic.kepribadian,
      N5Topic.perasaan,
      N5Topic.tubuh,
      N5Topic.makanan,
      N5Topic.rumah,
      N5Topic.tempat,
      N5Topic.kendaraan,
      N5Topic.wisata,
      N5Topic.olahraga,
      N5Topic.belanja,
      N5Topic.sekolah,
      N5Topic.karier,
      N5Topic.pekerjaan,
      N5Topic.komputer,
      N5Topic.pakaian,
      N5Topic.alam,
      N5Topic.dunia,
      N5Topic.masalah,
      N5Topic.waktu,
      N5Topic.kataKerja,
      N5Topic.kataSifat,
      N5Topic.keterangan,
    ]);
    final counts = deck.counts;
    expect(counts.keys.toList(), deck.topics);
    expect(counts.values.reduce((a, b) => a + b), deck.words.length);
    for (final t in deck.topics) {
      expect(counts[t], greaterThan(19), reason: '$t has too few words');
    }
    // A word of a situation goes there, others by their word type; words
    // JTC filed under a loose theme are moved (火山 was in Rumah Sakit, 汗
    // in Hobi dan Tubuh, 蹴る in Wisata, 保存 in Pekerjaan).
    expect(card('面接|めんせつ').topic, N5Topic.karier);
    expect(card('保存|ほぞん').topic, N5Topic.komputer);
    expect(card('派手|はで').topic, N5Topic.kepribadian);
    expect(card('改札|かいさつ').topic, N5Topic.kendaraan);
    expect(card('感動|かんどう').topic, N5Topic.perasaan);
    expect(card('育児|いくじ').topic, N5Topic.keluarga);
    expect(card('火山|かざん').topic, N5Topic.alam);
    expect(card('汗|あせ').topic, N5Topic.tubuh);
    expect(card('蹴る|ける').topic, N5Topic.olahraga);
    expect(card('諦める|あきらめる').topic, N5Topic.kataKerja);
    expect(card('曖昧|あいまい').topic, N5Topic.kataSifat);
    expect(card('あっという間|あっというま').topic, N5Topic.keterangan);
  });

  test('romaji from the kana; JTC fixes; "juga" readings', () {
    expect(card('曖昧|あいまい').romaji, 'aimai');
    expect(card('傘を差す|かさをさす').romaji, 'kasa o sasu');
    // JTC typos in the kana: れんない, こどつみ, ておくる, じゅっけんせい.
    expect(card('恋愛|れんあい').id, isNotEmpty);
    expect(card('小包|こづつみ').romaji, 'kozutsumi');
    expect(card('見送る|みおくる').romaji, 'miokuru');
    expect(card('受験生|じゅけんせい').romaji, 'jukensei');
    expect(card('宛名|あてな').romaji, 'atena');
    // ～とする / ～な: the word itself.
    expect(card('うとうと|うとうと').en, isNotEmpty);
    expect(deck.words.where((w) => w.word.endsWith('とする')), isEmpty);
    expect(card('けち|けち').en, 'stingy, miserly');
    // JMdict's first entry was another word: written by hand.
    expect(card('おい|おい').en, 'nephew');
    expect(card('ほこり|ほこり').en, 'dust');
    expect(card('測る|はかる').also, '量る, 計る');
    // A merged JTC repeat keeps both meanings.
    expect(card('影響|えいきょう').id, contains('; '));
  });

  test('examples: every card, Japanese then the Indonesian', () {
    final japanese = RegExp(r'[\u3041-\u30ff\u4e00-\u9fff]');
    for (final w in deck.words) {
      final x = w.example;
      expect(x, isNotNull, reason: w.key);
      expect(x!, matches(japanese), reason: w.key);
      // No translation or bracket left over in the sentence.
      expect(x, isNot(matches(RegExp(r'[（(]\s*[A-Za-z]'))), reason: w.key);
      expect(x, isNot(endsWith('（')), reason: w.key);
      final xi = w.exampleId;
      expect(xi, isNotNull, reason: w.key);
      expect(xi!, isNot(matches(japanese)), reason: w.key);
      expect(xi, isNot(startsWith('（')), reason: w.key);
      expect(xi, isNot(endsWith('）')), reason: w.key);
      expect('②'.allMatches(xi).length, '②'.allMatches(x).length);
    }
    // N3's line-break format with the translation in brackets.
    expect(card('草|くさ').example, '週末に庭の草を取りました。');
    expect(
      card('草|くさ').exampleId,
      'Akhir pekan saya mencabuti rumput di halaman.',
    );
    // JTC sentence typos fixed (起こる -> 怒る, 名詞 -> 名刺) and the
    // translations JTC left out added.
    expect(card('謝る|あやまる').example, '私が怒ると、彼はすぐに謝る。');
    expect(card('アドレス|アドレス').example, contains('名刺'));
    expect(card('記念日|きねんび').exampleId, 'Besok hari ulang tahun pernikahan.');
  });

  test('every letter has strokes; the N3 file adds only new kanji', () {
    final missing = <String>{};
    for (final w in deck.words) {
      for (final c in (w.word + w.kana).split('')) {
        if (isSign(c)) continue;
        if (!isWritable(c)) missing.add('$c (not a letter, ${w.key})');
        if (!strokes.has(c)) missing.add(c);
      }
    }
    expect(missing, isEmpty);
    final older = {
      ...(jsonDecode(kanaFile) as Map).keys,
      ...(jsonDecode(n5File) as Map).keys,
      ...(jsonDecode(n4File) as Map).keys,
    };
    final added = (jsonDecode(n3File) as Map<String, dynamic>).keys.toSet();
    expect(added.intersection(older), isEmpty);
    expect(added.length, greaterThan(250));
    expect(added.every(isKanjiChar), isTrue);
    final file = CharStrokes.merge('{}', n3File);
    for (final c in added) {
      final d = file.drawing(c);
      expect(d.length, greaterThan(0), reason: c);
      for (final s in d.strokes) {
        expect(s.path.getBounds().isFinite, isTrue, reason: c);
      }
    }
  });
}
