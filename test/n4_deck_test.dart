import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_flow/n5/char_strokes.dart';
import 'package:japanese_flow/n5/jlpt_level.dart';
import 'package:japanese_flow/n5/n5_deck.dart';
import 'package:japanese_flow/n5/n5_letters.dart';
import 'package:japanese_flow/n5/n5_word.dart';

/// The N4 deck (1.3.0): the JTC N4 list only, deduplicated
/// (tool/n5/jtc_level.py --level n4, settings in tool/n5/n4_config.py).
void main() {
  final deck = N5Deck.fromJson(
    File('assets/n4/deck.json').readAsStringSync(),
    level: JlptLevel.n4,
  );
  final kanaFile = File('assets/kana_strokes.json').readAsStringSync();
  final n5File = File('assets/n5/strokes.json').readAsStringSync();
  final n4File = File('assets/n4/strokes.json').readAsStringSync();
  final strokes = CharStrokes.mergeAll([kanaFile, n5File, n4File]);

  /// Not letters: ー, ～, 、 and the digits of 110番.
  bool isSign(String c) =>
      c == 'ー' || c == '～' || c == '、' || RegExp(r'[0-9]').hasMatch(c);
  N5Word card(String key) => deck.words.firstWhere((w) => w.key == key);

  test('the N4 deck: the JTC N4 list, each word once and complete', () {
    expect(JlptLevel.shipped.take(2), [JlptLevel.n5, JlptLevel.n4]);
    // 1076 JTC rows, 163 of them repeats.
    expect(deck.words.length, inInclusiveRange(880, 950));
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

  test('23 merged topics, every word in exactly one, the counts add up', () {
    expect(deck.topics, [
      N5Topic.keluarga,
      N5Topic.hubungan,
      N5Topic.perasaan,
      N5Topic.komunikasi,
      N5Topic.tubuh,
      N5Topic.makanan,
      N5Topic.rumah,
      N5Topic.harian,
      N5Topic.tempat,
      N5Topic.kendaraan,
      N5Topic.wisata,
      N5Topic.belanja,
      N5Topic.sekolah,
      N5Topic.pekerjaan,
      N5Topic.olahraga,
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
      expect(counts[t], greaterThan(9), reason: '$t has too few words');
    }
    // A word of a situation goes there, others by their word type.
    expect(card('新幹線|しんかんせん').topic, N5Topic.kendaraan);
    expect(card('嬉しい|うれしい').topic, N5Topic.perasaan);
    expect(card('夫|おっと').topic, N5Topic.keluarga);
    expect(card('先輩|せんぱい').topic, N5Topic.hubungan);
    expect(card('立つ|たつ').topic, N5Topic.kataKerja);
    expect(card('易しい|やさしい').topic, N5Topic.kataSifat);
    expect(card('だから|だから').topic, N5Topic.keterangan);
  });

  test('romaji from the kana; JTC fixes; "juga" readings', () {
    expect(card('飼う|かう').romaji, 'kau');
    expect(card('かぎをかける|かぎをかける').romaji, 'kagi o kakeru');
    expect(card('または|または').romaji, 'mata wa');
    expect(card('両替|りょうがえ').romaji, 'ryōgae');
    // JTC typos: 名詞 (noun) for 名刺 (business card), 味か薄い.
    expect(card('名刺|めいし').id, 'kartu nama');
    expect(card('味が薄い|あじがうすい').romaji, 'aji ga usui');
    expect(deck.words.where((w) => w.word == '名詞'), isEmpty);
    // A suffix is dropped when JMdict knows the short word: 訪問する.
    expect(card('訪問|ほうもん').id, 'mengunjungi');
    expect(card('硬い|かたい').also, '固い');
    // The same kanji, two readings: two cards.
    expect(card('止める|とめる').topic, N5Topic.kendaraan);
    expect(card('やめる|やめる').also, '辞める');
    // A merged JTC repeat keeps both meanings.
    expect(card('落とす|おとす').id, contains('; '));
  });

  test('examples: Japanese without readings, then the Indonesian', () {
    final withExample = deck.words.where((w) => w.example != null).toList();
    expect(withExample.length, greaterThan(900));
    final japanese = RegExp(r'[\u3041-\u30ff\u4e00-\u9fff]');
    for (final w in withExample) {
      final x = w.example!;
      expect(x, matches(japanese), reason: w.key);
      // No translation left in the sentence, no (かな) readings.
      expect(x, isNot(matches(RegExp(r'[（(]\s*[A-Za-z]'))), reason: w.key);
      expect(x, isNot(matches(RegExp(r'[a-z]{3,} [a-z]{2,}'))), reason: w.key);
      expect(
        x,
        isNot(matches(RegExp(r'[\u4e00-\u9fff][（(][\u3041-\u309f]+[)）]'))),
        reason: w.key,
      );
      final xi = w.exampleId;
      expect(xi, isNotNull, reason: w.key);
      expect(xi!, isNot(matches(japanese)), reason: w.key);
      expect('②'.allMatches(xi).length, '②'.allMatches(x).length);
      if (x.contains('②')) expect(x, contains('\n②'), reason: w.key);
    }
    // The second JTC format (readings + a line break) split right.
    expect(card('相手|あいて').example, 'メールを送る前に、相手の名前を確認してください。');
    expect(
      card('相手|あいて').exampleId,
      'Sebelum mengirim email, periksa nama penerimanya.',
    );
    expect(card('今度|こんど').example, contains('\n②'));
    expect(card('落とす|おとす').exampleId, contains('(hilang)'));
  });

  test('every letter has strokes; the N4 file adds only new kanji', () {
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
    };
    final added = (jsonDecode(n4File) as Map<String, dynamic>).keys.toSet();
    expect(added.intersection(older), isEmpty);
    expect(added.length, greaterThan(200));
    expect(added.every(isKanjiChar), isTrue);
    final file = CharStrokes.merge('{}', n4File);
    for (final c in added) {
      final d = file.drawing(c);
      expect(d.length, greaterThan(0), reason: c);
      for (final s in d.strokes) {
        expect(s.path.getBounds().isFinite, isTrue, reason: c);
      }
    }
  });
}
