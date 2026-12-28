// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Japanese Flow';

  @override
  String get navHome => 'Home';

  @override
  String get navHiragana => 'Hiragana';

  @override
  String get navKatakana => 'Katakana';

  @override
  String get groupKana => 'Kana';

  @override
  String get navAccount => 'Account';

  @override
  String get menuTooltip => 'Menu';

  @override
  String get themeTitle => 'Theme';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get kanaBasic => 'Basic';

  @override
  String get kanaDakuten => 'Dakuten';

  @override
  String get kanaCombined => 'Combined';

  @override
  String get homeTagline => 'Light the spark.\nKeep the flow.';

  @override
  String get homeIntro =>
      'Learn Japanese a little every day, from your first kana to reading and speaking with confidence.';

  @override
  String get homeStart => 'Start with Hiragana';

  @override
  String get homePath => 'Your path';

  @override
  String get pathHiraganaText =>
      'The first script. 46 sounds every learner starts with.';

  @override
  String get pathKatakanaText =>
      'For foreign words and names, like コ⁠ー⁠ヒ⁠ー (coffee).';

  @override
  String get pathWords => 'Words & phrases';

  @override
  String get pathWordsText => 'Everyday Japanese you can use right away.';

  @override
  String get pathKanji => 'Kanji';

  @override
  String get pathKanjiText => 'The characters behind meaning, one at a time.';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get closeTooltip => 'Close';

  @override
  String kanaStrokeInfo(String script, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count strokes',
      one: '1 stroke',
    );
    return '$script · $_temp0';
  }

  @override
  String get kanaTabWrite => 'How to write';

  @override
  String get kanaTabTrace => 'Try writing';

  @override
  String strokeProgress(int n, int total) {
    return 'Stroke $n of $total';
  }

  @override
  String get playerPlay => 'Play';

  @override
  String get playerPause => 'Pause';

  @override
  String get playerPrevious => 'Previous stroke';

  @override
  String get playerNext => 'Next stroke';

  @override
  String get playerSpeed => 'Speed';

  @override
  String get traceHint => 'Trace the faint shape with your finger.';

  @override
  String get traceUndo => 'Undo last stroke';

  @override
  String get traceClear => 'Clear';

  @override
  String get traceShowGuide => 'Show the guide';

  @override
  String get traceHideGuide => 'Hide the guide';

  @override
  String get lockTitle => 'Kana on the lock screen';

  @override
  String get lockSubtitle => 'A new random kana each time the screen turns off';

  @override
  String lockPool(int count) {
    return '$count kana in the shuffle';
  }

  @override
  String get lockStyleTitle => 'Card style';

  @override
  String get lockStyleClassic => 'Classic';

  @override
  String get lockStyleStrokes => 'Stroke order';

  @override
  String get lockStylePair => 'Pair';

  @override
  String get lockStylePoster => 'Poster + word';

  @override
  String lockStrokeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count strokes',
      one: '1 stroke',
    );
    return '$_temp0';
  }

  @override
  String lockPreparing(int done, int total) {
    return 'Preparing cards… $done/$total';
  }

  @override
  String get lockFailed =>
      'The cards could not be prepared. Try turning it off and on again.';

  @override
  String get lockGuideOpen => 'Guide';

  @override
  String get lockGuideTitle => 'So the kana always shows';

  @override
  String get lockGuideMagazine =>
      'Turn off your phone\'s lock-screen magazine (Oppo: Glance or Lock screen magazine, Xiaomi: Wallpaper carousel); it covers the kana card.';

  @override
  String get lockGuideBattery =>
      'Set this app\'s battery use to \"No restrictions\" so the kana keeps changing even when the phone sits idle for a long time.';

  @override
  String get lockGuideNotification =>
      'It runs quietly in the background with no notification. Android lists it under Active apps.';

  @override
  String get lockOpenBattery => 'Open battery settings';

  @override
  String get lockOpenAppSettings => 'Open app info';

  @override
  String get lockGuideDone => 'Got it';

  @override
  String get lockKeepOne => 'Keep at least one kana group.';

  @override
  String get creditKanjiVG => 'Stroke data: KanjiVG (CC BY-SA 3.0)';

  @override
  String get lockTargetTitle => 'Show on';

  @override
  String get lockTargetLock => 'Lock screen';

  @override
  String get lockTargetBoth => 'Lock + home';

  @override
  String get lockTargetBothHint =>
      'The home screen changes only while the screen is off. If you switch back to the lock screen only, the home screen keeps the last card until you pick another wallpaper.';

  @override
  String get widgetsTitle => 'Home-screen widgets';

  @override
  String get widgetsSubtitle =>
      'Kana on your home screen, each widget with its own kana.';

  @override
  String get widgetKanaName => 'Kana';

  @override
  String get widgetKanaDesc => 'One kana, tap to see how it is read.';

  @override
  String get widgetWordName => 'Word';

  @override
  String get widgetWordDesc => 'A kana with an example word and its meaning.';

  @override
  String get widgetQuizName => 'Quiz';

  @override
  String get widgetQuizDesc =>
      'Guess how the kana is read, with a daily score.';

  @override
  String get widgetPairName => 'Pair';

  @override
  String get widgetPairDesc => 'Hiragana and katakana of the same sound.';

  @override
  String get widgetSizeSmall => '2×2';

  @override
  String get widgetSizeWide => '4×2';

  @override
  String get widgetSizePair => '4×1 or 2×2';

  @override
  String widgetInstalled(int count) {
    return 'On home screen: $count';
  }

  @override
  String get widgetAdd => 'Add to home screen';

  @override
  String widgetConfigTitle(String name) {
    return '$name widget';
  }

  @override
  String get widgetConfigHint => 'Pick the kana this widget shows.';

  @override
  String get widgetConfigPairHint =>
      'Pick the kana tables. This widget always shows both the hiragana and the katakana.';

  @override
  String get widgetSave => 'Save';

  @override
  String get widgetPinAsked =>
      'Confirm in the window that opens to put the widget on your home screen.';

  @override
  String get widgetManualTitle => 'Add it by hand';

  @override
  String widgetManualSteps(String name) {
    return 'Your launcher cannot add widgets from an app. Long-press an empty spot on the home screen, choose Widgets, find Japanese Flow, then drag the $name widget onto it.';
  }

  @override
  String get widgetReveal => 'Show reading';

  @override
  String get widgetExample => 'Example word';

  @override
  String get widgetWrite => 'Write';

  @override
  String get widgetMore => 'Another';

  @override
  String get widgetQuizTitle => 'Kana quiz';

  @override
  String get widgetQuizAsk => 'How is it read?';

  @override
  String get widgetQuizRight => 'Correct!';

  @override
  String widgetQuizWrong(String kana, String romaji) {
    return 'Almost! $kana = $romaji';
  }

  @override
  String get widgetQuizNext => 'Next kana';

  @override
  String widgetQuizScore(String right, String total) {
    return 'Today: $right of $total right';
  }

  @override
  String get widgetShuffle => 'Another kana';

  @override
  String get widgetOpen => 'Open how to write';

  @override
  String get widgetSettings => 'Widget kana settings';

  @override
  String get groupApp => 'App';

  @override
  String get navSettings => 'Settings';

  @override
  String get settingsOutside => 'Learning outside the app';

  @override
  String get settingsLook => 'Appearance';

  @override
  String get settingsLock => 'Lock screen';

  @override
  String get settingsLockOff => 'Off';

  @override
  String settingsLockOn(String style) {
    return 'On · $style style';
  }

  @override
  String settingsWidgetsValue(int kinds, int count) {
    return '$kinds kinds · $count placed';
  }

  @override
  String get settingsAboutRow => 'About Japanese Flow';

  @override
  String settingsAboutValue(String version) {
    return 'Version $version · stroke data KanjiVG';
  }

  @override
  String get aboutTitle => 'About';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get accountSettingsHint => 'Lock screen, widgets, theme, language';

  @override
  String get kanaMirip => 'Look-alike';

  @override
  String get miripHintIntro => 'Look-alike kana are grouped.';

  @override
  String get miripHintBlue => 'Blue';

  @override
  String get miripHintRest => '= the added or different stroke.';

  @override
  String get miripKindAdded => 'Added stroke';

  @override
  String get miripKindSameBody => 'Same body, different here';

  @override
  String get miripKindTurned => 'Turned / mirrored';

  @override
  String get miripKindDirection => 'Stroke direction';

  @override
  String get miripPlayHint => 'Tap to play';

  @override
  String get miripPartStroke => '+ slash';

  @override
  String get miripPartLoop => '+ loop';

  @override
  String get miripPartLine => '+ line';

  @override
  String get miripPartPost => '+ post';

  @override
  String get miripPartDot => '+ dot';

  @override
  String get miripPartTop => '+ top';

  @override
  String get miripPartMiddle => '+ middle';

  @override
  String get miripPartFlat => '+ flat';

  @override
  String get miripPartMirror => 'mirror';

  @override
  String get miripPartTurn => 'turn';

  @override
  String get miripTipH1 => 'お has a dot at the top right, あ doesn\'t.';

  @override
  String get miripTipH2 => 'り: the right line is much longer.';

  @override
  String get miripTipH3 => 'に = こ + a post on the left.';

  @override
  String get miripTipH4 => 'The tops differ: う a dot, ら a slanted dash.';

  @override
  String get miripTipH5 => 'き = さ + a flat line. ち = さ mirrored.';

  @override
  String get miripTipH6 => 'へ = く turned.';

  @override
  String get miripTipH7 => 'ほ = は + a top line. ほ = ま + a post on the left.';

  @override
  String get miripTipH8 => 'つ = し turned.';

  @override
  String get miripTipH9 => 'む is like す, plus a tail and a dot.';

  @override
  String get miripTipH10 =>
      'Same left side. Right: た a small こ, な a dot + a loop.';

  @override
  String get miripTipH11 => 'め = の + a slash. ぬ = め + a small loop.';

  @override
  String get miripTipH12 =>
      'Same body. The right end: ね loops, れ kicks out, わ curves.';

  @override
  String get miripTipH13 => 'る = ろ + a loop at the bottom.';

  @override
  String get miripTipK1 =>
      'シ ン: the long stroke goes up from the bottom. ツ ソ: down from the top.';

  @override
  String get miripTipK2 =>
      'ア: a long leg to the bottom left. マ: its end turns into the middle. ム: a corner at the bottom left + a dot.';

  @override
  String get miripTipK3 => 'ウ = ワ + a dot on top.';

  @override
  String get miripTipK4 =>
      'From フ: a line on top = ラ, a line in the middle = ヲ.';

  @override
  String get miripTipK5 =>
      'タ = ク + a small line inside. ケ: the flat line sticks out to the right.';

  @override
  String get miripTipK6 =>
      'ロ = コ + a post on the left. ヨ = コ + a middle line. ユ: the bottom line sticks out.';

  @override
  String get miripTipK7 => 'メ and ナ both start from ノ.';

  @override
  String get miripTipK8 =>
      'ハ: two separate legs. ル: the right leg hooks up. レ: one stroke.';

  @override
  String get miripTipK9 => 'チ: slanted top. テ: flat top.';

  @override
  String get miripTipK10 => 'ヌ = ス + a slash through the middle.';

  @override
  String get miripTipK11 =>
      'Same middle. オ: one leg on the left. ホ: two dots at the sides.';

  @override
  String miripStandalone(int count) {
    return 'No look-alike ($count)';
  }

  @override
  String get miripMarks => 'Dakuten and handakuten';

  @override
  String get miripMarksTip => 'Two lines = b. Small circle = p.';

  @override
  String miripSameSound(String ji1, String ji2, String zu1, String zu2) {
    return '$ji1/$ji2 and $zu1/$zu2 sound the same: ji and zu.';
  }

  @override
  String get miripSize => 'Big and small';

  @override
  String get miripSmall => 'small';

  @override
  String miripSmallTip(String pair, String word, String wordRomaji) {
    return 'Small = joins the kana before it: $pair = kya, $word = $wordRomaji.';
  }

  @override
  String get miripLikeKatakana => 'Look-alike in katakana';

  @override
  String get miripLikeHiragana => 'Look-alike in hiragana';

  @override
  String get lockStyleMirip => 'Look-alike';

  @override
  String lockPoolGroups(int count) {
    return '$count groups in the shuffle';
  }

  @override
  String lockMiripFooter(String script) {
    return 'Look-alike kana · $script';
  }

  @override
  String get widgetMiripName => 'Look-alike kana';

  @override
  String get widgetMiripDesc =>
      'One group of look-alike kana, drawn to show the difference.';

  @override
  String get widgetTellApartName => 'Tell apart';

  @override
  String get widgetTellApartDesc =>
      'Quiz: pick the right one among look-alike kana, with a daily score.';

  @override
  String get widgetMiripSetup => 'Open the widget settings';

  @override
  String get widgetMiripNext => 'Another group';

  @override
  String get widgetMiripOpen => 'Open in the Look-alike tab';

  @override
  String widgetTellApartAsk(String romaji) {
    return 'Which one is $romaji?';
  }

  @override
  String get widgetTellApartWhich => 'which one?';

  @override
  String get widgetTellApartNext => 'Next';

  @override
  String get widgetConfigScriptsHint =>
      'Pick the script(s) whose look-alike groups this widget shows.';

  @override
  String widgetMiripPool(int count) {
    return '$count look-alike groups';
  }

  @override
  String get widgetArtPreparing => 'Preparing the pictures…';

  @override
  String get widgetTellApartSample => 'Which one is ne?';

  @override
  String get groupVocab => 'Vocabulary';

  @override
  String get navN5 => 'N5 Flashcard';

  @override
  String get navN4 => 'N4 Flashcard';

  @override
  String get navN3 => 'N3 Flashcard';

  @override
  String get badgeNew => 'New';

  @override
  String n5ProgressOf(int total) {
    return '/ $total known';
  }

  @override
  String n5Waiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cards waiting today',
      one: '1 card waiting today',
    );
    return '$_temp0';
  }

  @override
  String get n5WaitingNone => 'No cards waiting today';

  @override
  String get n5SectionCards => 'Cards';

  @override
  String get n5Front => 'Script on the front';

  @override
  String get n5FrontKana => 'Kana';

  @override
  String get n5FrontKanji => 'Kanji';

  @override
  String get n5Direction => 'Direction';

  @override
  String get n5DirToMeaning => 'JP → Meaning';

  @override
  String get n5DirToJapanese => 'Meaning → JP';

  @override
  String get n5Order => 'Order';

  @override
  String get n5OrderShuffle => 'Shuffle all';

  @override
  String get n5OrderReviewsFirst => 'Reviews first, new words shuffled';

  @override
  String get n5OrderNotYetFirst => 'List order';

  @override
  String get n5OrderShuffleHint =>
      'Review cards and new words, mixed at random.';

  @override
  String get n5OrderReviewsFirstHint =>
      'Due and Not yet cards first, then new words at random.';

  @override
  String get n5OrderNotYetFirstHint =>
      'Review cards first, then new words in kana order (あ, い, う…).';

  @override
  String get n5OrderSheetTitle => 'Card order';

  @override
  String get n5OrderSheetSubtitle => 'Applies from the next session.';

  @override
  String get n5OrderDefault => 'Default';

  @override
  String get n5Topics => 'Topics';

  @override
  String get n5TopicAll => 'All';

  @override
  String n5TopicMore(int count) {
    return '+ $count more';
  }

  @override
  String get n5TopicLess => 'Fewer';

  @override
  String get n5TopicUngkapan => 'Greetings & phrases';

  @override
  String get n5TopicOrang => 'Introductions & people';

  @override
  String get n5TopicKeluarga => 'Family';

  @override
  String get n5TopicTubuh => 'Body & health';

  @override
  String get n5TopicMakanan => 'Food & drink';

  @override
  String get n5TopicRumah => 'Home';

  @override
  String get n5TopicTempat => 'Town & places';

  @override
  String get n5TopicPerjalanan => 'Travel & directions';

  @override
  String get n5TopicBelanja => 'Shopping & money';

  @override
  String get n5TopicSekolah => 'School & study';

  @override
  String get n5TopicPekerjaan => 'Work';

  @override
  String get n5TopicHobi => 'Hobbies & holidays';

  @override
  String get n5TopicPakaian => 'Clothes';

  @override
  String get n5TopicAlam => 'Weather & nature';

  @override
  String get n5TopicWaktu => 'Time & dates';

  @override
  String get n5TopicAngka => 'Numbers';

  @override
  String get n5TopicBenda => 'Things';

  @override
  String get n5TopicKataKerja => 'Verbs';

  @override
  String get n5TopicKataSifat => 'Adjectives';

  @override
  String get n5TopicKataTunjuk => 'Pointing & question words';

  @override
  String get n5TopicKeterangan => 'Adverbs & others';

  @override
  String get n5TopicHubungan => 'People & relationships';

  @override
  String get n5TopicPerasaan => 'Feelings';

  @override
  String get n5TopicKomunikasi => 'Communication & plans';

  @override
  String get n5TopicHarian => 'Daily life';

  @override
  String get n5TopicKendaraan => 'Vehicles & traffic';

  @override
  String get n5TopicWisata => 'Travel & holidays';

  @override
  String get n5TopicOlahraga => 'Hobbies & sports';

  @override
  String get n5TopicDunia => 'World & news';

  @override
  String get n5TopicMasalah => 'Trouble & mishaps';

  @override
  String get n5TopicKepribadian => 'Personality & looks';

  @override
  String get n5TopicKarier => 'Job hunting';

  @override
  String get n5TopicKomputer => 'Computers & internet';

  @override
  String get n5Start => 'Start studying';

  @override
  String get n5NothingToday =>
      'Every card in this topic is known for today. Come back tomorrow, or pick another topic.';

  @override
  String get n5TapToFlip => 'Tap the card to flip it';

  @override
  String get n5Flip => 'Flip card';

  @override
  String get n5LabelKanji => 'Kanji';

  @override
  String get n5LabelKanaRomaji => 'Kana · Romaji';

  @override
  String get n5LabelKanaUsual => 'Usually written in kana';

  @override
  String get n5LabelRomaji => 'Romaji';

  @override
  String get n5LabelMeaning => 'Meaning';

  @override
  String get n5LabelExample => 'Example';

  @override
  String n5AlsoRead(String alts) {
    return 'also: $alts';
  }

  @override
  String get n5SpeakExample => 'Listen to the example';

  @override
  String get n5TapLetters => 'Tap a letter to see how to write it';

  @override
  String get n5NotYet => 'Not yet';

  @override
  String get n5Known => 'Got it';

  @override
  String n5AnswerHint(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Not yet: back in this session · Got it: back in $_temp0';
  }

  @override
  String get n5Speak => 'Listen';

  @override
  String get n5VoiceTitle => 'No Japanese voice on this phone yet';

  @override
  String get n5VoiceBody =>
      'The speaker uses your phone\'s own Japanese voice, offline. Add it once:';

  @override
  String get n5VoiceStep1 =>
      'Open the phone\'s Settings › Additional settings / System › Languages & input › Text-to-speech output.';

  @override
  String get n5VoiceStep2 =>
      'Pick Google\'s engine, tap its gear › Install voice data › Japanese (日本語) and download it.';

  @override
  String get n5VoiceStep3 => 'Come back to the card and tap the speaker again.';

  @override
  String get n5VoiceOk => 'Got it';

  @override
  String get n5DoneTitle => 'Session done!';

  @override
  String n5DoneSummary(int known, int notYet) {
    return '$known known · $notYet not yet';
  }

  @override
  String get n5DoneBack => 'Back to N5 Flashcard';

  @override
  String get n5DoneAgain => 'Study more';

  @override
  String get n5KanjiTitle => 'Kanji';

  @override
  String n5KanjiInfo(int count, String word) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count strokes',
      one: '1 stroke',
    );
    return '$_temp0 · from $word';
  }

  @override
  String n5SmallKana(String sound) {
    return 'small $sound';
  }

  @override
  String get creditTanos =>
      'N5 word list: Jonathan Waller\'s JLPT Resources, tanos.co.uk (CC BY)';

  @override
  String get creditJmdict =>
      'Readings and English meanings: JMdict, EDRDG (CC BY-SA 4.0)';

  @override
  String get creditJtc =>
      'N5-N3 word lists: Japan Tech Career (japantechcareer.com)';

  @override
  String get n5MoreActions => 'More';

  @override
  String get n5ResetMenu => 'Reset progress…';

  @override
  String get n5ResetTitle => 'Reset progress?';

  @override
  String get n5ResetBody =>
      'The chosen cards go back to Not yet and their review dates are cleared. Your card settings stay the same. This can\'t be undone.';

  @override
  String n5ResetTopic(String topic) {
    return 'This topic: $topic';
  }

  @override
  String get n5ResetAll => 'All cards';

  @override
  String n5ResetCounts(int count, int known) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cards',
      one: '1 card',
    );
    return '$_temp0 · $known known';
  }

  @override
  String get n5ResetCancel => 'Cancel';

  @override
  String get n5ResetConfirm => 'Reset';

  @override
  String n5ResetDone(String scope, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cards',
      one: '1 card',
    );
    return 'Progress reset for $scope ($_temp0)';
  }

  @override
  String get n5ResetScopeAll => 'all cards';

  @override
  String n5ResumeLine(int at, int total) {
    return 'Unfinished session: card $at of $total';
  }

  @override
  String n5Resume(int at, int total) {
    return 'Continue · $at/$total';
  }

  @override
  String get n5NewSession => 'Start a new session';

  @override
  String n5LetterStrokes(int count) {
    return '$count strokes';
  }

  @override
  String get miripThis => 'this';

  @override
  String miripSheetNone(String letter) {
    return 'No letter in our list looks like $letter.';
  }

  @override
  String get miripSheetNoneHint =>
      'The Look-alike tab stays; the number on it shows how many letters look alike.';

  @override
  String miripSheetCount(int count) {
    return '$count look-alike letters';
  }

  @override
  String miripCrossTip(String hiragana, String katakana, String romaji) {
    return '$hiragana (hiragana) and $katakana (katakana) are both read $romaji. Katakana is straighter and more angular.';
  }

  @override
  String get miripPartPart => '+ part';

  @override
  String get miripTipJ1 =>
      '末: the top line is longer. 未: the lower line is longer.';

  @override
  String get miripTipJ2 =>
      '土: the bottom line is longer. 士: the top line is longer.';

  @override
  String get miripTipJ3 =>
      '人: the left leg is the long one. 入: the right leg is long and starts at the top.';

  @override
  String get miripTipJ4 =>
      '日 + a line = 目. 日 + a dot on top = 白. 白 + a line on top = 百.';

  @override
  String get miripTipJ5 =>
      'Both have a dot on top. 白 has 1 line inside, 自 has 2.';

  @override
  String get miripTipJ6 =>
      '大 + a dot at the top right = 犬. 大 + a dot below = 太.';

  @override
  String get miripTipJ7 =>
      'Same left (イ). Right: 休 = 木, 体 = 本 (a short line at the bottom).';

  @override
  String get miripTipJ8 => '本 = 木 + a short line at the bottom.';

  @override
  String get miripTipJ9 =>
      '右: the ノ pokes up, 口 below. 左: 工 below. 石: the flat line is on top, 口 below.';

  @override
  String get miripTipJ10 => 'The first stroke: 千 slants, 干 is flat.';

  @override
  String get miripTipJ11 => '力 + a top line = 万. 万 + a dot on top = 方.';

  @override
  String get miripTipJ12 => 'The dot: 玉 at the bottom right, 主 on top.';

  @override
  String get miripTipJ13 =>
      'The vertical: 牛 pokes through the top, 午 does not.';

  @override
  String get miripTipJ14 =>
      'The slanted stroke: in 天 it starts under the top line, in 夫 it pokes above. 失 = 夫 + a small ノ at the top left.';

  @override
  String get miripTipJ15 =>
      'The middle line: 田 stays inside, 由 pokes out on top, 申 on top and bottom.';

  @override
  String get miripTipJ16 =>
      'Same right side (寺). Left: 待 彳 (going), 持 扌 (hand), 特 牛 (cow), 時 日 (sun).';

  @override
  String get miripTipJ17 =>
      'Same gate 門. Inside: 間 日, 問 口 (mouth = ask), 聞 耳 (ear = hear).';

  @override
  String get miripTipJ18 => 'Inside the gate: 開 (open) 开, 閉 (closed) 才.';

  @override
  String get miripTipJ19 => 'Same bottom (貝). Top: 買 罒, 員 口.';

  @override
  String get miripTipJ20 =>
      'Same right side (売). Left: 読 言 (words = read), 続 糸 (thread = continue).';

  @override
  String get miripTipJ21 => 'Same left (女). Right: 姉 市, 妹 未.';

  @override
  String get miripTipJ22 =>
      'Same right (青). Left: 晴 日 (sunny), 清 氵 (water = pure), 情 忄 (heart = feeling).';

  @override
  String get miripTipJ23 =>
      'Same right. Left: 険 阝 (hill = danger), 験 馬 (horse = test), 検 木 (wood = inspect).';

  @override
  String get miripTipJ24 =>
      'Same right. Left: 識 言 (words = knowledge), 職 耳 (ear = job).';

  @override
  String get miripTipJ25 =>
      'Same right. Left: 輪 車 (wheel = ring), 論 言 (words = argument).';

  @override
  String get miripTipJ26 =>
      'Same roof. Below: 今 = 一 + フ, 令 = 丶 + 卩 (with a vertical).';

  @override
  String get miripTipJ27 =>
      'Same top. Bottom: 鳥 4 dots (灬), 島 山 (mountain = island).';

  @override
  String get miripTipJ28 => '母 + ノ一 on top = 毎. 毎 + 氵 (water) = 海 (sea).';

  @override
  String get miripTipJ29 => '外 = 夕 + ト on the right.';

  @override
  String get miripTipJ30 =>
      '北: the halves face away from each other. 比: both halves face the same way.';

  @override
  String get miripTipJ31 => '字 = 宀 (roof) + 子.';

  @override
  String get miripTipJ32 => 'Same left (立 + 木). Right: 新 斤 (axe), 親 見 (see).';

  @override
  String get miripTipJ33 =>
      'Same right. Left: 経 糸 (thread), 軽 車 (vehicle = light).';

  @override
  String get miripTipJ34 =>
      'Same right. Left: 場 土 (soil = place), 湯 氵 (water = hot water).';

  @override
  String get miripTipJ35 =>
      'Same left (飠 food). Right: 飲 欠 (drink), 飯 反 (rice, meal).';

  @override
  String get miripTipJ36 => '丸 = 九 + a dot.';

  @override
  String get miripTipJ37 => '少 = 小 + a long slanted stroke below.';

  @override
  String get miripTipJ38 =>
      'Same middle (袁). 遠: ⻌ (road = far) at the bottom left. 園: a box 囗 around it (garden).';

  @override
  String get miripTipJ39 =>
      'Same body (日 on a vertical). 東: legs ノ㇏ below. 車: a long flat line below.';

  @override
  String get miripTipJ40 => 'Same top (雨 rain). Bottom: 雪 ヨ, 電 申 with a tail.';

  @override
  String get miripTipJ41 =>
      'Same left and top. Bottom right: 旅 bends like 衣, 族 is 矢 (arrow).';

  @override
  String get miripTipJ42 =>
      'Same right (主). Left: 住 イ (person = live), 注 氵 (water = pour).';

  @override
  String get miripTipJ43 => '洗 = 氵 (water) + 先: wash.';

  @override
  String get miripTipJ44 => '道 = 首 + ⻌ (road).';

  @override
  String get miripTipJ45 => '貸 = 代 + 貝 (money) below: lend.';

  @override
  String get miripTipJ46 => '暑 = 日 (sun) on top + 者: hot.';

  @override
  String get miripTipJ47 =>
      'Same right. Left: 帰 two short strokes, 婦 女 (woman).';

  @override
  String get miripTipJ48 =>
      'Same right (斗). Left: 料 米 (rice), 科 禾 (grain plant).';

  @override
  String get miripTipJ49 => 'Same right (阝). Left: 部 立 + 口, 都 者.';

  @override
  String get miripTipJ50 => '校 = 木 (wood) + 交: school.';
}
