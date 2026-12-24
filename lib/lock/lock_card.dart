import 'package:material_ui/material_ui.dart';

import '../kana.dart';
import '../l10n/app_localizations.dart';
import '../strokes/kana_strokes.dart';
import 'kana_pool.dart';
import 'kana_words.dart';
import 'lock_card_classic.dart';
import 'lock_card_mirip.dart';
import 'lock_card_pair.dart';
import 'lock_card_poster.dart';
import 'lock_card_strokes.dart';
import 'lock_style.dart';
import 'mirip_card_text.dart';

/// Everything a lock card shows, with the texts already in the app's
/// language, so the card needs no [Localizations] (it is also drawn off
/// screen into a PNG).
class LockCardData {
  const LockCardData({
    required this.kana,
    required this.romaji,
    required this.scriptLabel,
    required this.hiragana,
    required this.katakana,
    required this.hiraganaLabel,
    required this.katakanaLabel,
    required this.strokeLabel,
    required this.languageCode,
    this.drawing,
    this.word,
    this.mirip,
  });

  factory LockCardData.of(
    PoolKana kana,
    AppLocalizations l, {
    required KanaStrokes strokes,
    required KanaWords words,
  }) {
    final drawing = strokes.drawing(kana.kana);
    return LockCardData(
      kana: kana.kana,
      romaji: kana.romaji,
      scriptLabel: kana.script == KanaScript.hiragana
          ? l.navHiragana
          : l.navKatakana,
      hiragana: kana.hiragana,
      katakana: kana.katakana,
      hiraganaLabel: l.navHiragana,
      katakanaLabel: l.navKatakana,
      strokeLabel: l.lockStrokeCount(drawing.length),
      languageCode: l.localeName,
      drawing: drawing,
      word: words[kana.kana],
    );
  }

  final String kana;
  final String romaji;
  final String scriptLabel;
  final String hiragana;
  final String katakana;
  final String hiraganaLabel;
  final String katakanaLabel;
  final String strokeLabel;
  final String languageCode;
  final KanaDrawing? drawing;
  final KanaWord? word;

  /// The look-alike group of the Mirip style.
  final MiripCardText? mirip;

  /// A card of the Mirip style: the group's first kana fills the kana fields.
  factory LockCardData.ofMirip(MiripCardText mirip, AppLocalizations l) {
    final kana = mirip.group.kana.first.kana;
    return LockCardData(
      kana: kana,
      romaji: romajiOf(kana) ?? '',
      scriptLabel: '',
      hiragana: kana,
      katakana: kana,
      hiraganaLabel: l.navHiragana,
      katakanaLabel: l.navKatakana,
      strokeLabel: '',
      languageCode: l.localeName,
      mirip: mirip,
    );
  }

  /// This card with [mirip] (the style previews show one sample for all).
  LockCardData withMirip(MiripCardText? mirip) => LockCardData(
    kana: kana,
    romaji: romaji,
    scriptLabel: scriptLabel,
    hiragana: hiragana,
    katakana: katakana,
    hiraganaLabel: hiraganaLabel,
    katakanaLabel: katakanaLabel,
    strokeLabel: strokeLabel,
    languageCode: languageCode,
    drawing: drawing,
    word: word,
    mirip: mirip,
  );
}

/// A lock-screen card in one [style], laid out for any size: everything
/// scales with the height, so the settings thumbnails and the full-screen PNG
/// come from this same widget.
class LockCard extends StatelessWidget {
  const LockCard({
    super.key,
    required this.data,
    required this.style,
    this.fontFamily,
  });

  final LockCardData data;
  final LockStyle style;

  /// Null uses the system font, as the app does everywhere. The card
  /// renderer tool sets one, since `flutter test` has no system fonts.
  final String? fontFamily;

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      // Same look at every text size setting: this is a picture.
      data: const MediaQueryData(),
      child: DefaultTextStyle(
        style: TextStyle(
          decoration: TextDecoration.none,
          height: 1.2,
          fontFamily: fontFamily,
        ),
        child: LayoutBuilder(
          builder: (context, box) {
            final u = box.maxHeight / 800;
            return ClipRect(
              child: switch (style) {
                LockStyle.classic => ClassicLockCard(data: data, u: u),
                LockStyle.strokes => StrokesLockCard(data: data, u: u),
                LockStyle.pair => PairLockCard(data: data, u: u),
                LockStyle.poster => PosterLockCard(data: data, u: u),
                LockStyle.mirip => MiripLockCard(data: data, u: u),
              },
            );
          },
        ),
      ),
    );
  }
}
