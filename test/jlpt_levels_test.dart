import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:japanese_flow/n5/jlpt_level.dart';
import 'package:japanese_flow/n5/n5_controller.dart';
import 'package:japanese_flow/n5/n5_deck.dart';
import 'package:japanese_flow/n5/n5_progress.dart';
import 'package:japanese_flow/n5/n5_settings.dart';
import 'package:japanese_flow/n5/n5_store.dart';
import 'package:japanese_flow/n5/n5_word.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'n5_page_test.dart' show FakeVoice;

/// The real N5 deck from disk, plus a small N4 deck (N4's real deck comes
/// with card JTL4), for controllers of two levels.
class _Bundle extends CachingAssetBundle {
  static final n4 = jsonEncode({
    'level': 'n4',
    'topics': ['kataKerja', 'benda'],
    'words': [
      {'w': '運ぶ', 'k': 'はこぶ', 'r': 'hakobu', 't': 'kataKerja', 'id': 'membawa'},
      {'w': '鏡', 'k': 'かがみ', 'r': 'kagami', 't': 'benda', 'id': 'cermin'},
    ],
  });

  @override
  Future<ByteData> load(String key) async {
    final text = switch (key) {
      'assets/n4/deck.json' => n4,
      _ => File(key).readAsStringSync(),
    };
    return ByteData.sublistView(Uint8List.fromList(utf8.encode(text)));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('levels: assets, progress files, the menu has the shipped ones', () {
    expect(JlptLevel.shipped.first, JlptLevel.n5);
    expect(JlptLevel.n5.deckAsset, 'assets/n5/deck.json');
    expect(JlptLevel.n4.strokesAsset, 'assets/n4/strokes.json');
    // N5 keeps the 1.1 file, so the saved progress stays.
    expect(JlptLevel.n5.progressFile, FileN5Store.fileName);
    expect(JlptLevel.n3.progressFile, 'n3_progress.json');
    for (final level in JlptLevel.shipped) {
      expect(File(level.deckAsset).existsSync(), isTrue, reason: '$level');
      expect(File(level.strokesAsset).existsSync(), isTrue, reason: '$level');
    }
  });

  test('progress saved by 1.1 still counts on the merged deck', () async {
    // 1.1 saved progress under `word|kana` of our 690 words.
    final base = jsonDecode(File('tool/n5/n5_base.json').readAsStringSync());
    final old = [
      for (final b in (base as List).take(40))
        N5Word(
          word: b['word'] as String,
          kana: b['kana'] as String,
          romaji: b['romaji'] as String,
          topic: N5Topic.benda,
          en: '',
          id: '',
        ),
    ];
    final saved = N5Progress();
    for (final w in old) {
      saved.answer(w, known: true, today: 100);
    }
    final deck = N5Deck.fromJson(
      File('assets/n5/deck.json').readAsStringSync(),
    );
    final loaded = N5Progress.fromJson(saved.toJson());
    expect(loaded.knownCount(deck.words), 40);

    // A topic saved by 1.1 that the merged set no longer has is Semua.
    SharedPreferences.setMockInitialValues({'n5_topic': 'kegiatan'});
    final settings = N5Settings(await SharedPreferences.getInstance());
    expect(settings.topic, isNull);
    final c = N5Controller(
      settings: settings,
      services: N5Services(store: MemoryN5Store(), voice: FakeVoice()),
    );
    expect(c.topic, isNull);
    c.dispose();
  });

  test('each level has its own progress file, topic and "Baru"', () async {
    SharedPreferences.setMockInitialValues({'n5_topic': 'makanan'});
    final settings = N5Settings(await SharedPreferences.getInstance());
    final n5Store = MemoryN5Store();
    final n4Store = MemoryN5Store();
    final services = N5Services(
      stores: {JlptLevel.n5: n5Store, JlptLevel.n4: n4Store},
      voice: FakeVoice(),
      clock: () => DateTime(2027, 1, 10, 9),
    );
    expect(services.storeFor(JlptLevel.n5), same(n5Store));
    expect(services.storeFor(JlptLevel.n4), same(n4Store));
    final n5 = N5Controller(settings: settings, services: services);
    final n4 = N5Controller(
      settings: settings,
      services: services,
      level: JlptLevel.n4,
    );
    final bundle = _Bundle();
    await n5.load(bundle);
    await n4.load(bundle);
    expect(n4.deck!.words, hasLength(2));
    expect(n4.deck!.topics, [N5Topic.kataKerja, N5Topic.benda]);
    expect(N5Deck.loadedOf(JlptLevel.n4), same(n4.deck));
    expect(n5.deck!.words.length, greaterThan(1000));

    // Topics: N5 keeps n5_topic, N4 has its own key.
    expect(n5.topic, N5Topic.makanan);
    expect(n4.topic, isNull);
    n4.topic = N5Topic.benda;
    expect(n4.topicWords.single.word, '鏡');
    expect(n5.topic, N5Topic.makanan);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('n4_topic'), 'benda');

    // Answers go to the level's own store.
    n4.answer(n4.deck!.words.first, known: true);
    await pumpEventQueue();
    expect(n4Store.json, contains('運ぶ|はこぶ'));
    expect(n5Store.json, isNull);
    n5.answer(n5.deck!.words.first, known: true);
    await pumpEventQueue();
    expect(n5Store.json, isNot(contains('運ぶ')));
    expect(n4.progress!.knownCount(n4.deck!.words), 1);

    // Reset all on N4 leaves N5 alone.
    await n4.resetProgress(null);
    expect(n4.progress!.knownCount(n4.deck!.words), 0);
    expect(n5.progress!.knownCount(n5.deck!.words), 1);

    // "Baru" per level.
    n4.markSeen();
    expect(n4.seen, isTrue);
    expect(n5.seen, isFalse);
    expect(prefs.getBool('n4_seen'), isTrue);
    n5.dispose();
    n4.dispose();
  });
}
