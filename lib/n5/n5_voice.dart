import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Reads a Japanese word aloud with the phone's own voice (offline).
abstract interface class N5Voice {
  /// Speaks [kana]; false when the phone has no Japanese voice (then the
  /// card shows how to add one). Never throws.
  Future<bool> speak(String kana);
}

/// The phone's text-to-speech in ja-JP (`flutter_tts`).
class TtsVoice implements N5Voice {
  FlutterTts? _tts;
  bool _ready = false;

  @override
  Future<bool> speak(String kana) async {
    try {
      final tts = _tts ??= FlutterTts();
      // Checked again until a voice is there: the learner may install one
      // and come back.
      if (!_ready) _ready = await _setUp(tts);
      if (!_ready) return false;
      await tts.stop();
      await tts.speak(kana);
      return true;
    } catch (error) {
      debugPrint('N5 voice: $error');
      return false;
    }
  }

  static Future<bool> _setUp(FlutterTts tts) async {
    if (await tts.isLanguageAvailable('ja-JP') != true) return false;
    if (defaultTargetPlatform == TargetPlatform.android && !kIsWeb) {
      // Available can mean "downloadable": the voice data must be on the
      // phone to work offline.
      if (await tts.isLanguageInstalled('ja-JP') == false) return false;
    }
    await tts.setLanguage('ja-JP');
    await tts.setSpeechRate(kIsWeb ? 0.8 : 0.42);
    return true;
  }
}
