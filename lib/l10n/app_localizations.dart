import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// The app's visible name; never translated.
  ///
  /// In en, this message translates to:
  /// **'Japanese Flow'**
  String get appName;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navHiragana.
  ///
  /// In en, this message translates to:
  /// **'Hiragana'**
  String get navHiragana;

  /// No description provided for @navKatakana.
  ///
  /// In en, this message translates to:
  /// **'Katakana'**
  String get navKatakana;

  /// No description provided for @groupKana.
  ///
  /// In en, this message translates to:
  /// **'Kana'**
  String get groupKana;

  /// No description provided for @navAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get navAccount;

  /// No description provided for @menuTooltip.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menuTooltip;

  /// No description provided for @themeTitle.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeTitle;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// Follow the phone's language (English, else Indonesian).
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @kanaBasic.
  ///
  /// In en, this message translates to:
  /// **'Basic'**
  String get kanaBasic;

  /// No description provided for @kanaDakuten.
  ///
  /// In en, this message translates to:
  /// **'Dakuten'**
  String get kanaDakuten;

  /// No description provided for @kanaCombined.
  ///
  /// In en, this message translates to:
  /// **'Combined'**
  String get kanaCombined;

  /// No description provided for @homeTagline.
  ///
  /// In en, this message translates to:
  /// **'Light the spark.\nKeep the flow.'**
  String get homeTagline;

  /// No description provided for @homeIntro.
  ///
  /// In en, this message translates to:
  /// **'Learn Japanese a little every day, from your first kana to reading and speaking with confidence.'**
  String get homeIntro;

  /// No description provided for @homeStart.
  ///
  /// In en, this message translates to:
  /// **'Start with Hiragana'**
  String get homeStart;

  /// No description provided for @homePath.
  ///
  /// In en, this message translates to:
  /// **'Your path'**
  String get homePath;

  /// No description provided for @pathHiraganaText.
  ///
  /// In en, this message translates to:
  /// **'The first script. 46 sounds every learner starts with.'**
  String get pathHiraganaText;

  /// コーヒー is joined with U+2060 WORD JOINER so it never breaks across lines; keep them.
  ///
  /// In en, this message translates to:
  /// **'For foreign words and names, like コ⁠ー⁠ヒ⁠ー (coffee).'**
  String get pathKatakanaText;

  /// No description provided for @pathWords.
  ///
  /// In en, this message translates to:
  /// **'Words & phrases'**
  String get pathWords;

  /// No description provided for @pathWordsText.
  ///
  /// In en, this message translates to:
  /// **'Everyday Japanese you can use right away.'**
  String get pathWordsText;

  /// No description provided for @pathKanji.
  ///
  /// In en, this message translates to:
  /// **'Kanji'**
  String get pathKanji;

  /// No description provided for @pathKanjiText.
  ///
  /// In en, this message translates to:
  /// **'The characters behind meaning, one at a time.'**
  String get pathKanjiText;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @closeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeTooltip;

  /// Under the kana in its sheet: the script name and how many strokes it has.
  ///
  /// In en, this message translates to:
  /// **'{script} · {count, plural, =1{1 stroke} other{{count} strokes}}'**
  String kanaStrokeInfo(String script, int count);

  /// No description provided for @kanaTabWrite.
  ///
  /// In en, this message translates to:
  /// **'How to write'**
  String get kanaTabWrite;

  /// No description provided for @kanaTabTrace.
  ///
  /// In en, this message translates to:
  /// **'Try writing'**
  String get kanaTabTrace;

  /// No description provided for @strokeProgress.
  ///
  /// In en, this message translates to:
  /// **'Stroke {n} of {total}'**
  String strokeProgress(int n, int total);

  /// No description provided for @playerPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get playerPlay;

  /// No description provided for @playerPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get playerPause;

  /// No description provided for @playerPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous stroke'**
  String get playerPrevious;

  /// No description provided for @playerNext.
  ///
  /// In en, this message translates to:
  /// **'Next stroke'**
  String get playerNext;

  /// No description provided for @playerSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get playerSpeed;

  /// No description provided for @traceHint.
  ///
  /// In en, this message translates to:
  /// **'Trace the faint shape with your finger.'**
  String get traceHint;

  /// No description provided for @traceUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo last stroke'**
  String get traceUndo;

  /// No description provided for @traceClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get traceClear;

  /// No description provided for @traceShowGuide.
  ///
  /// In en, this message translates to:
  /// **'Show the guide'**
  String get traceShowGuide;

  /// No description provided for @traceHideGuide.
  ///
  /// In en, this message translates to:
  /// **'Hide the guide'**
  String get traceHideGuide;

  /// No description provided for @lockTitle.
  ///
  /// In en, this message translates to:
  /// **'Kana on the lock screen'**
  String get lockTitle;

  /// No description provided for @lockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A new random kana each time the screen turns off'**
  String get lockSubtitle;

  /// No description provided for @lockPool.
  ///
  /// In en, this message translates to:
  /// **'{count} kana in the shuffle'**
  String lockPool(int count);

  /// No description provided for @lockStyleTitle.
  ///
  /// In en, this message translates to:
  /// **'Card style'**
  String get lockStyleTitle;

  /// No description provided for @lockStyleClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get lockStyleClassic;

  /// No description provided for @lockStyleStrokes.
  ///
  /// In en, this message translates to:
  /// **'Stroke order'**
  String get lockStyleStrokes;

  /// No description provided for @lockStylePair.
  ///
  /// In en, this message translates to:
  /// **'Pair'**
  String get lockStylePair;

  /// No description provided for @lockStylePoster.
  ///
  /// In en, this message translates to:
  /// **'Poster + word'**
  String get lockStylePoster;

  /// On the Urutan goresan lock card, shown in capitals.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 stroke} other{{count} strokes}}'**
  String lockStrokeCount(int count);

  /// No description provided for @lockPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing cards… {done}/{total}'**
  String lockPreparing(int done, int total);

  /// No description provided for @lockFailed.
  ///
  /// In en, this message translates to:
  /// **'The cards could not be prepared. Try turning it off and on again.'**
  String get lockFailed;

  /// No description provided for @lockGuideOpen.
  ///
  /// In en, this message translates to:
  /// **'Guide'**
  String get lockGuideOpen;

  /// No description provided for @lockGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'So the kana always shows'**
  String get lockGuideTitle;

  /// No description provided for @lockGuideMagazine.
  ///
  /// In en, this message translates to:
  /// **'Turn off your phone\'s lock-screen magazine (Oppo: Glance or Lock screen magazine, Xiaomi: Wallpaper carousel); it covers the kana card.'**
  String get lockGuideMagazine;

  /// No description provided for @lockGuideBattery.
  ///
  /// In en, this message translates to:
  /// **'Set this app\'s battery use to \"No restrictions\" so the kana keeps changing even when the phone sits idle for a long time.'**
  String get lockGuideBattery;

  /// No description provided for @lockGuideNotification.
  ///
  /// In en, this message translates to:
  /// **'It runs quietly in the background with no notification. Android lists it under Active apps.'**
  String get lockGuideNotification;

  /// No description provided for @lockOpenBattery.
  ///
  /// In en, this message translates to:
  /// **'Open battery settings'**
  String get lockOpenBattery;

  /// No description provided for @lockOpenAppSettings.
  ///
  /// In en, this message translates to:
  /// **'Open app info'**
  String get lockOpenAppSettings;

  /// No description provided for @lockGuideDone.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get lockGuideDone;

  /// No description provided for @lockKeepOne.
  ///
  /// In en, this message translates to:
  /// **'Keep at least one kana group.'**
  String get lockKeepOne;

  /// Licence credit for the stroke-order data; keep the name and licence.
  ///
  /// In en, this message translates to:
  /// **'Stroke data: KanjiVG (CC BY-SA 3.0)'**
  String get creditKanjiVG;

  /// No description provided for @lockTargetTitle.
  ///
  /// In en, this message translates to:
  /// **'Show on'**
  String get lockTargetTitle;

  /// No description provided for @lockTargetLock.
  ///
  /// In en, this message translates to:
  /// **'Lock screen'**
  String get lockTargetLock;

  /// No description provided for @lockTargetBoth.
  ///
  /// In en, this message translates to:
  /// **'Lock + home'**
  String get lockTargetBoth;

  /// No description provided for @lockTargetBothHint.
  ///
  /// In en, this message translates to:
  /// **'The home screen changes only while the screen is off. If you switch back to the lock screen only, the home screen keeps the last card until you pick another wallpaper.'**
  String get lockTargetBothHint;

  /// Akun card of the Android home-screen widgets. Every widget_* text also lives in android/app/src/main/res/values*/strings.xml (test/widget_strings_test.dart keeps them equal).
  ///
  /// In en, this message translates to:
  /// **'Home-screen widgets'**
  String get widgetsTitle;

  /// No description provided for @widgetsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Kana on your home screen, each widget with its own kana.'**
  String get widgetsSubtitle;

  /// No description provided for @widgetKanaName.
  ///
  /// In en, this message translates to:
  /// **'Kana'**
  String get widgetKanaName;

  /// No description provided for @widgetKanaDesc.
  ///
  /// In en, this message translates to:
  /// **'One kana, tap to see how it is read.'**
  String get widgetKanaDesc;

  /// No description provided for @widgetWordName.
  ///
  /// In en, this message translates to:
  /// **'Word'**
  String get widgetWordName;

  /// No description provided for @widgetWordDesc.
  ///
  /// In en, this message translates to:
  /// **'A kana with an example word and its meaning.'**
  String get widgetWordDesc;

  /// No description provided for @widgetQuizName.
  ///
  /// In en, this message translates to:
  /// **'Quiz'**
  String get widgetQuizName;

  /// No description provided for @widgetQuizDesc.
  ///
  /// In en, this message translates to:
  /// **'Guess how the kana is read, with a daily score.'**
  String get widgetQuizDesc;

  /// No description provided for @widgetPairName.
  ///
  /// In en, this message translates to:
  /// **'Pair'**
  String get widgetPairName;

  /// No description provided for @widgetPairDesc.
  ///
  /// In en, this message translates to:
  /// **'Hiragana and katakana of the same sound.'**
  String get widgetPairDesc;

  /// No description provided for @widgetSizeSmall.
  ///
  /// In en, this message translates to:
  /// **'2×2'**
  String get widgetSizeSmall;

  /// No description provided for @widgetSizeWide.
  ///
  /// In en, this message translates to:
  /// **'4×2'**
  String get widgetSizeWide;

  /// No description provided for @widgetSizePair.
  ///
  /// In en, this message translates to:
  /// **'4×1 or 2×2'**
  String get widgetSizePair;

  /// How many of this widget are on the home screen.
  ///
  /// In en, this message translates to:
  /// **'On home screen: {count}'**
  String widgetInstalled(int count);

  /// No description provided for @widgetAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to home screen'**
  String get widgetAdd;

  /// Title of the kana-groups screen of one widget.
  ///
  /// In en, this message translates to:
  /// **'{name} widget'**
  String widgetConfigTitle(String name);

  /// No description provided for @widgetConfigHint.
  ///
  /// In en, this message translates to:
  /// **'Pick the kana this widget shows.'**
  String get widgetConfigHint;

  /// No description provided for @widgetConfigPairHint.
  ///
  /// In en, this message translates to:
  /// **'Pick the kana tables. This widget always shows both the hiragana and the katakana.'**
  String get widgetConfigPairHint;

  /// No description provided for @widgetSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get widgetSave;

  /// No description provided for @widgetPinAsked.
  ///
  /// In en, this message translates to:
  /// **'Confirm in the window that opens to put the widget on your home screen.'**
  String get widgetPinAsked;

  /// No description provided for @widgetManualTitle.
  ///
  /// In en, this message translates to:
  /// **'Add it by hand'**
  String get widgetManualTitle;

  /// No description provided for @widgetManualSteps.
  ///
  /// In en, this message translates to:
  /// **'Your launcher cannot add widgets from an app. Long-press an empty spot on the home screen, choose Widgets, find Japanese Flow, then drag the {name} widget onto it.'**
  String widgetManualSteps(String name);

  /// No description provided for @widgetReveal.
  ///
  /// In en, this message translates to:
  /// **'Show reading'**
  String get widgetReveal;

  /// No description provided for @widgetExample.
  ///
  /// In en, this message translates to:
  /// **'Example word'**
  String get widgetExample;

  /// No description provided for @widgetWrite.
  ///
  /// In en, this message translates to:
  /// **'Write'**
  String get widgetWrite;

  /// No description provided for @widgetMore.
  ///
  /// In en, this message translates to:
  /// **'Another'**
  String get widgetMore;

  /// No description provided for @widgetQuizTitle.
  ///
  /// In en, this message translates to:
  /// **'Kana quiz'**
  String get widgetQuizTitle;

  /// No description provided for @widgetQuizAsk.
  ///
  /// In en, this message translates to:
  /// **'How is it read?'**
  String get widgetQuizAsk;

  /// No description provided for @widgetQuizRight.
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get widgetQuizRight;

  /// Quiz widget title after a wrong pick. Flutter writes it with the literal placeholders {kana} and {romaji}; Kotlin fills them in.
  ///
  /// In en, this message translates to:
  /// **'Almost! {kana} = {romaji}'**
  String widgetQuizWrong(String kana, String romaji);

  /// No description provided for @widgetQuizNext.
  ///
  /// In en, this message translates to:
  /// **'Next kana'**
  String get widgetQuizNext;

  /// Quiz widget footer, today's score. Written with the literal placeholders; Kotlin fills them in.
  ///
  /// In en, this message translates to:
  /// **'Today: {right} of {total} right'**
  String widgetQuizScore(String right, String total);

  /// No description provided for @widgetShuffle.
  ///
  /// In en, this message translates to:
  /// **'Another kana'**
  String get widgetShuffle;

  /// No description provided for @widgetOpen.
  ///
  /// In en, this message translates to:
  /// **'Open how to write'**
  String get widgetOpen;

  /// The gear on each home-screen widget (screen readers): opens that widget's kana setup.
  ///
  /// In en, this message translates to:
  /// **'Widget kana settings'**
  String get widgetSettings;

  /// Menu heading above Settings.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get groupApp;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// Settings section: lock screen and home-screen widgets.
  ///
  /// In en, this message translates to:
  /// **'Learning outside the app'**
  String get settingsOutside;

  /// Settings section: theme and language.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsLook;

  /// Settings row and page title for the lock-screen kana.
  ///
  /// In en, this message translates to:
  /// **'Lock screen'**
  String get settingsLock;

  /// No description provided for @settingsLockOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsLockOff;

  /// Value under the Lock screen row while it is on; style is the card style name.
  ///
  /// In en, this message translates to:
  /// **'On · {style} style'**
  String settingsLockOn(String style);

  /// Value under the Home-screen widgets row: how many widget kinds there are and how many are on the home screen.
  ///
  /// In en, this message translates to:
  /// **'{kinds} kinds · {count} placed'**
  String settingsWidgetsValue(int kinds, int count);

  /// No description provided for @settingsAboutRow.
  ///
  /// In en, this message translates to:
  /// **'About Japanese Flow'**
  String get settingsAboutRow;

  /// No description provided for @settingsAboutValue.
  ///
  /// In en, this message translates to:
  /// **'Version {version} · stroke data KanjiVG'**
  String settingsAboutValue(String version);

  /// Settings section and page title, and the card on the Account page.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String aboutVersion(String version);

  /// Link to the privacy policy web page (opens the browser).
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// Under the Settings row on the Account page: what is in Settings.
  ///
  /// In en, this message translates to:
  /// **'Lock screen, widgets, theme, language'**
  String get accountSettingsHint;

  /// Fourth tab of the Hiragana/Katakana pages: kana that look alike.
  ///
  /// In en, this message translates to:
  /// **'Look-alike'**
  String get kanaMirip;

  /// Top of the Look-alike tab, first sentence.
  ///
  /// In en, this message translates to:
  /// **'Look-alike kana are grouped.'**
  String get miripHintIntro;

  /// Top of the Look-alike tab: the accent color word, shown bold in that color before miripHintRest.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get miripHintBlue;

  /// Follows miripHintBlue.
  ///
  /// In en, this message translates to:
  /// **'= the added or different stroke.'**
  String get miripHintRest;

  /// Card label: one kana is another plus a stroke.
  ///
  /// In en, this message translates to:
  /// **'Added stroke'**
  String get miripKindAdded;

  /// Card label: same body, the blue part differs.
  ///
  /// In en, this message translates to:
  /// **'Same body, different here'**
  String get miripKindSameBody;

  /// Card label: one kana turned or mirrored is the other.
  ///
  /// In en, this message translates to:
  /// **'Turned / mirrored'**
  String get miripKindTurned;

  /// Card label: only the direction of the long stroke differs.
  ///
  /// In en, this message translates to:
  /// **'Stroke direction'**
  String get miripKindDirection;

  /// Screen readers: tapping a Look-alike card plays its drawing.
  ///
  /// In en, this message translates to:
  /// **'Tap to play'**
  String get miripPlayHint;

  /// Short label on the arrow between two look-alike kana: the added part.
  ///
  /// In en, this message translates to:
  /// **'+ slash'**
  String get miripPartStroke;

  /// No description provided for @miripPartLoop.
  ///
  /// In en, this message translates to:
  /// **'+ loop'**
  String get miripPartLoop;

  /// No description provided for @miripPartLine.
  ///
  /// In en, this message translates to:
  /// **'+ line'**
  String get miripPartLine;

  /// A vertical stroke on the left.
  ///
  /// In en, this message translates to:
  /// **'+ post'**
  String get miripPartPost;

  /// No description provided for @miripPartDot.
  ///
  /// In en, this message translates to:
  /// **'+ dot'**
  String get miripPartDot;

  /// A line added on top.
  ///
  /// In en, this message translates to:
  /// **'+ top'**
  String get miripPartTop;

  /// A line added in the middle.
  ///
  /// In en, this message translates to:
  /// **'+ middle'**
  String get miripPartMiddle;

  /// A flat line added.
  ///
  /// In en, this message translates to:
  /// **'+ flat'**
  String get miripPartFlat;

  /// Between two kana: the second is the first mirrored.
  ///
  /// In en, this message translates to:
  /// **'mirror'**
  String get miripPartMirror;

  /// Between two kana: the second is the first turned.
  ///
  /// In en, this message translates to:
  /// **'turn'**
  String get miripPartTurn;

  /// No description provided for @miripTipH1.
  ///
  /// In en, this message translates to:
  /// **'お has a dot at the top right, あ doesn\'t.'**
  String get miripTipH1;

  /// No description provided for @miripTipH2.
  ///
  /// In en, this message translates to:
  /// **'り: the right line is much longer.'**
  String get miripTipH2;

  /// No description provided for @miripTipH3.
  ///
  /// In en, this message translates to:
  /// **'に = こ + a post on the left.'**
  String get miripTipH3;

  /// No description provided for @miripTipH4.
  ///
  /// In en, this message translates to:
  /// **'The tops differ: う a dot, ら a slanted dash.'**
  String get miripTipH4;

  /// No description provided for @miripTipH5.
  ///
  /// In en, this message translates to:
  /// **'き = さ + a flat line. ち = さ mirrored.'**
  String get miripTipH5;

  /// No description provided for @miripTipH6.
  ///
  /// In en, this message translates to:
  /// **'へ = く turned.'**
  String get miripTipH6;

  /// No description provided for @miripTipH7.
  ///
  /// In en, this message translates to:
  /// **'ほ = は + a top line. ほ = ま + a post on the left.'**
  String get miripTipH7;

  /// No description provided for @miripTipH8.
  ///
  /// In en, this message translates to:
  /// **'つ = し turned.'**
  String get miripTipH8;

  /// No description provided for @miripTipH9.
  ///
  /// In en, this message translates to:
  /// **'む is like す, plus a tail and a dot.'**
  String get miripTipH9;

  /// No description provided for @miripTipH10.
  ///
  /// In en, this message translates to:
  /// **'Same left side. Right: た a small こ, な a dot + a loop.'**
  String get miripTipH10;

  /// No description provided for @miripTipH11.
  ///
  /// In en, this message translates to:
  /// **'め = の + a slash. ぬ = め + a small loop.'**
  String get miripTipH11;

  /// No description provided for @miripTipH12.
  ///
  /// In en, this message translates to:
  /// **'Same body. The right end: ね loops, れ kicks out, わ curves.'**
  String get miripTipH12;

  /// No description provided for @miripTipH13.
  ///
  /// In en, this message translates to:
  /// **'る = ろ + a loop at the bottom.'**
  String get miripTipH13;

  /// The kana pairs are joined by a no-break space (U+00A0) so a pair never splits across lines.
  ///
  /// In en, this message translates to:
  /// **'シ ン: the long stroke goes up from the bottom. ツ ソ: down from the top.'**
  String get miripTipK1;

  /// No description provided for @miripTipK2.
  ///
  /// In en, this message translates to:
  /// **'ア: a long leg to the bottom left. マ: its end turns into the middle. ム: a corner at the bottom left + a dot.'**
  String get miripTipK2;

  /// No description provided for @miripTipK3.
  ///
  /// In en, this message translates to:
  /// **'ウ = ワ + a dot on top.'**
  String get miripTipK3;

  /// No description provided for @miripTipK4.
  ///
  /// In en, this message translates to:
  /// **'From フ: a line on top = ラ, a line in the middle = ヲ.'**
  String get miripTipK4;

  /// No description provided for @miripTipK5.
  ///
  /// In en, this message translates to:
  /// **'タ = ク + a small line inside. ケ: the flat line sticks out to the right.'**
  String get miripTipK5;

  /// No description provided for @miripTipK6.
  ///
  /// In en, this message translates to:
  /// **'ロ = コ + a post on the left. ヨ = コ + a middle line. ユ: the bottom line sticks out.'**
  String get miripTipK6;

  /// No description provided for @miripTipK7.
  ///
  /// In en, this message translates to:
  /// **'メ and ナ both start from ノ.'**
  String get miripTipK7;

  /// No description provided for @miripTipK8.
  ///
  /// In en, this message translates to:
  /// **'ハ: two separate legs. ル: the right leg hooks up. レ: one stroke.'**
  String get miripTipK8;

  /// No description provided for @miripTipK9.
  ///
  /// In en, this message translates to:
  /// **'チ: slanted top. テ: flat top.'**
  String get miripTipK9;

  /// No description provided for @miripTipK10.
  ///
  /// In en, this message translates to:
  /// **'ヌ = ス + a slash through the middle.'**
  String get miripTipK10;

  /// No description provided for @miripTipK11.
  ///
  /// In en, this message translates to:
  /// **'Same middle. オ: one leg on the left. ホ: two dots at the sides.'**
  String get miripTipK11;

  /// Look-alike tab section: the kana that look like no other.
  ///
  /// In en, this message translates to:
  /// **'No look-alike ({count})'**
  String miripStandalone(int count);

  /// Look-alike tab section: ba vs pa.
  ///
  /// In en, this message translates to:
  /// **'Dakuten and handakuten'**
  String get miripMarks;

  /// No description provided for @miripMarksTip.
  ///
  /// In en, this message translates to:
  /// **'Two lines = b. Small circle = p.'**
  String get miripMarksTip;

  /// Under the dakuten card; the placeholders are the kana of the page's script.
  ///
  /// In en, this message translates to:
  /// **'{ji1}/{ji2} and {zu1}/{zu2} sound the same: ji and zu.'**
  String miripSameSound(String ji1, String ji2, String zu1, String zu2);

  /// Look-alike tab section: big vs small kana (ya / small ya).
  ///
  /// In en, this message translates to:
  /// **'Big and small'**
  String get miripSize;

  /// Under a small kana instead of its romaji.
  ///
  /// In en, this message translates to:
  /// **'small'**
  String get miripSmall;

  /// pair and word are Japanese (letters joined by U+2060 WORD JOINER in the data).
  ///
  /// In en, this message translates to:
  /// **'Small = joins the kana before it: {pair} = kya, {word} = {wordRomaji}.'**
  String miripSmallTip(String pair, String word, String wordRomaji);

  /// Look-alike tab section on the Hiragana page: hiragana that look like their katakana.
  ///
  /// In en, this message translates to:
  /// **'Look-alike in katakana'**
  String get miripLikeKatakana;

  /// Same section on the Katakana page.
  ///
  /// In en, this message translates to:
  /// **'Look-alike in hiragana'**
  String get miripLikeHiragana;

  /// No description provided for @lockStyleMirip.
  ///
  /// In en, this message translates to:
  /// **'Look-alike'**
  String get lockStyleMirip;

  /// The shuffle line of the lock-screen card when the style is Mirip: one card per look-alike group.
  ///
  /// In en, this message translates to:
  /// **'{count} groups in the shuffle'**
  String lockPoolGroups(int count);

  /// Small line at the bottom of a Mirip lock card, shown in capitals. script = Hiragana or Katakana.
  ///
  /// In en, this message translates to:
  /// **'Look-alike kana · {script}'**
  String lockMiripFooter(String script);

  /// No description provided for @widgetMiripName.
  ///
  /// In en, this message translates to:
  /// **'Look-alike kana'**
  String get widgetMiripName;

  /// No description provided for @widgetMiripDesc.
  ///
  /// In en, this message translates to:
  /// **'One group of look-alike kana, drawn to show the difference.'**
  String get widgetMiripDesc;

  /// No description provided for @widgetTellApartName.
  ///
  /// In en, this message translates to:
  /// **'Tell apart'**
  String get widgetTellApartName;

  /// No description provided for @widgetTellApartDesc.
  ///
  /// In en, this message translates to:
  /// **'Quiz: pick the right one among look-alike kana, with a daily score.'**
  String get widgetTellApartDesc;

  /// Look-alike widgets before the app wrote their file (rare).
  ///
  /// In en, this message translates to:
  /// **'Open the widget settings'**
  String get widgetMiripSetup;

  /// No description provided for @widgetMiripNext.
  ///
  /// In en, this message translates to:
  /// **'Another group'**
  String get widgetMiripNext;

  /// No description provided for @widgetMiripOpen.
  ///
  /// In en, this message translates to:
  /// **'Open in the Look-alike tab'**
  String get widgetMiripOpen;

  /// Tell-apart widget question. Written with the literal placeholder; Kotlin fills it in.
  ///
  /// In en, this message translates to:
  /// **'Which one is {romaji}?'**
  String widgetTellApartAsk(String romaji);

  /// Under the big romaji in the Tell-apart widget's left block.
  ///
  /// In en, this message translates to:
  /// **'which one?'**
  String get widgetTellApartWhich;

  /// No description provided for @widgetTellApartNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get widgetTellApartNext;

  /// No description provided for @widgetConfigScriptsHint.
  ///
  /// In en, this message translates to:
  /// **'Pick the script(s) whose look-alike groups this widget shows.'**
  String get widgetConfigScriptsHint;

  /// No description provided for @widgetMiripPool.
  ///
  /// In en, this message translates to:
  /// **'{count} look-alike groups'**
  String widgetMiripPool(int count);

  /// On the widget setup button while the look-alike drawings are drawn (first time, or a new language).
  ///
  /// In en, this message translates to:
  /// **'Preparing the pictures…'**
  String get widgetArtPreparing;

  /// The Tell-apart widget's question in the launcher's widget preview (Android string widget_tell_apart_sample).
  ///
  /// In en, this message translates to:
  /// **'Which one is ne?'**
  String get widgetTellApartSample;

  /// Menu heading above N5 Flashcard.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary'**
  String get groupVocab;

  /// Menu item and top bar of the N5 vocabulary deck.
  ///
  /// In en, this message translates to:
  /// **'N5 Flashcard'**
  String get navN5;

  /// Menu item: the N4 vocabulary flashcards (JTC list).
  ///
  /// In en, this message translates to:
  /// **'N4 Flashcard'**
  String get navN4;

  /// Menu item: the N3 vocabulary flashcards (JTC list).
  ///
  /// In en, this message translates to:
  /// **'N3 Flashcard'**
  String get navN3;

  /// Small tag after a new menu item, until it is used once.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get badgeNew;

  /// After the big number of known words on the N5 page: "312 / 690 hafal".
  ///
  /// In en, this message translates to:
  /// **'/ {total} known'**
  String n5ProgressOf(int total);

  /// Cards to study today: Belum cards plus Hafal cards whose review day has come.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 card waiting today} other{{count} cards waiting today}}'**
  String n5Waiting(int count);

  /// When no card waits today.
  ///
  /// In en, this message translates to:
  /// **'No cards waiting today'**
  String get n5WaitingNone;

  /// Heading above the card choices on the N5 page.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get n5SectionCards;

  /// Which writing the card front shows (Kana / Kanji).
  ///
  /// In en, this message translates to:
  /// **'Script on the front'**
  String get n5Front;

  /// Front shows the kana (default).
  ///
  /// In en, this message translates to:
  /// **'Kana'**
  String get n5FrontKana;

  /// Front shows the word with kanji.
  ///
  /// In en, this message translates to:
  /// **'Kanji'**
  String get n5FrontKanji;

  /// Which side asks.
  ///
  /// In en, this message translates to:
  /// **'Direction'**
  String get n5Direction;

  /// Front: Japanese, back: meaning (default).
  ///
  /// In en, this message translates to:
  /// **'JP → Meaning'**
  String get n5DirToMeaning;

  /// Front: meaning, back: Japanese.
  ///
  /// In en, this message translates to:
  /// **'Meaning → JP'**
  String get n5DirToJapanese;

  /// Order of a session.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get n5Order;

  /// Order choice (default): due, Not yet and random new words, the whole session shuffled.
  ///
  /// In en, this message translates to:
  /// **'Shuffle all'**
  String get n5OrderShuffle;

  /// Order choice: due and Not yet cards first in their order, then new words at random.
  ///
  /// In en, this message translates to:
  /// **'Reviews first, new words shuffled'**
  String get n5OrderReviewsFirst;

  /// Order choice: review cards first, then new words in list (kana) order. Was "Not yet first".
  ///
  /// In en, this message translates to:
  /// **'List order'**
  String get n5OrderNotYetFirst;

  /// One line under Shuffle all in the order sheet.
  ///
  /// In en, this message translates to:
  /// **'Review cards and new words, mixed at random.'**
  String get n5OrderShuffleHint;

  /// One line under Reviews first in the order sheet.
  ///
  /// In en, this message translates to:
  /// **'Due and Not yet cards first, then new words at random.'**
  String get n5OrderReviewsFirstHint;

  /// One line under List order in the order sheet. No-break spaces (U+00A0) inside (あ, い, う…) keep the example on one line.
  ///
  /// In en, this message translates to:
  /// **'Review cards first, then new words in kana order (あ, い, う…).'**
  String get n5OrderNotYetFirstHint;

  /// Title of the order sheet (tap the Order row).
  ///
  /// In en, this message translates to:
  /// **'Card order'**
  String get n5OrderSheetTitle;

  /// Under the order sheet title.
  ///
  /// In en, this message translates to:
  /// **'Applies from the next session.'**
  String get n5OrderSheetSubtitle;

  /// Small badge on the default order choice.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get n5OrderDefault;

  /// Heading above the topic chips.
  ///
  /// In en, this message translates to:
  /// **'Topics'**
  String get n5Topics;

  /// The chip for every word; also the session title then.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get n5TopicAll;

  /// Chip that shows the folded topics.
  ///
  /// In en, this message translates to:
  /// **'+ {count} more'**
  String n5TopicMore(int count);

  /// Chip that folds the topics again.
  ///
  /// In en, this message translates to:
  /// **'Fewer'**
  String get n5TopicLess;

  /// Topic: はい, どうぞ, もしもし.
  ///
  /// In en, this message translates to:
  /// **'Greetings & phrases'**
  String get n5TopicUngkapan;

  /// Topic.
  ///
  /// In en, this message translates to:
  /// **'Introductions & people'**
  String get n5TopicOrang;

  /// Topic.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get n5TopicKeluarga;

  /// Topic: body and health.
  ///
  /// In en, this message translates to:
  /// **'Body & health'**
  String get n5TopicTubuh;

  /// Topic.
  ///
  /// In en, this message translates to:
  /// **'Food & drink'**
  String get n5TopicMakanan;

  /// N5 Flashcard topic chip: Home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get n5TopicRumah;

  /// Topic.
  ///
  /// In en, this message translates to:
  /// **'Town & places'**
  String get n5TopicTempat;

  /// N5 Flashcard topic chip: Travel & directions.
  ///
  /// In en, this message translates to:
  /// **'Travel & directions'**
  String get n5TopicPerjalanan;

  /// N5 Flashcard topic chip: Shopping & money.
  ///
  /// In en, this message translates to:
  /// **'Shopping & money'**
  String get n5TopicBelanja;

  /// N5 Flashcard topic chip: School & study.
  ///
  /// In en, this message translates to:
  /// **'School & study'**
  String get n5TopicSekolah;

  /// N5 Flashcard topic chip: Work.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get n5TopicPekerjaan;

  /// N5 Flashcard topic chip: Hobbies & holidays.
  ///
  /// In en, this message translates to:
  /// **'Hobbies & holidays'**
  String get n5TopicHobi;

  /// N5 Flashcard topic chip: Clothes.
  ///
  /// In en, this message translates to:
  /// **'Clothes'**
  String get n5TopicPakaian;

  /// Topic.
  ///
  /// In en, this message translates to:
  /// **'Weather & nature'**
  String get n5TopicAlam;

  /// Topic: days, months, seasons, times.
  ///
  /// In en, this message translates to:
  /// **'Time & dates'**
  String get n5TopicWaktu;

  /// Topic: numbers and counting.
  ///
  /// In en, this message translates to:
  /// **'Numbers'**
  String get n5TopicAngka;

  /// Topic: objects, clothes, vehicles.
  ///
  /// In en, this message translates to:
  /// **'Things'**
  String get n5TopicBenda;

  /// Topic.
  ///
  /// In en, this message translates to:
  /// **'Verbs'**
  String get n5TopicKataKerja;

  /// Topic.
  ///
  /// In en, this message translates to:
  /// **'Adjectives'**
  String get n5TopicKataSifat;

  /// Topic: これ, あそこ, どこ, なに.
  ///
  /// In en, this message translates to:
  /// **'Pointing & question words'**
  String get n5TopicKataTunjuk;

  /// Topic: とても, もう, そして, でも.
  ///
  /// In en, this message translates to:
  /// **'Adverbs & others'**
  String get n5TopicKeterangan;

  /// N4 topic: 彼女, 先輩, 結婚, デート.
  ///
  /// In en, this message translates to:
  /// **'People & relationships'**
  String get n5TopicHubungan;

  /// N4 topic: 嬉しい, 悲しい, 心配.
  ///
  /// In en, this message translates to:
  /// **'Feelings'**
  String get n5TopicPerasaan;

  /// N4 topic: 相談, 約束, 予定, 贈り物.
  ///
  /// In en, this message translates to:
  /// **'Communication & plans'**
  String get n5TopicKomunikasi;

  /// N4 topic: from morning to night (起きる, ごみ, 洗濯).
  ///
  /// In en, this message translates to:
  /// **'Daily life'**
  String get n5TopicHarian;

  /// N4 topic: 新幹線, 事故, 信号.
  ///
  /// In en, this message translates to:
  /// **'Vehicles & traffic'**
  String get n5TopicKendaraan;

  /// N4 topic: 旅館, 予約, お正月.
  ///
  /// In en, this message translates to:
  /// **'Travel & holidays'**
  String get n5TopicWisata;

  /// N4 topic: 漫画, 試合, 選手.
  ///
  /// In en, this message translates to:
  /// **'Hobbies & sports'**
  String get n5TopicOlahraga;

  /// N4 topic: 経済, 政治, 情報, 放送.
  ///
  /// In en, this message translates to:
  /// **'World & news'**
  String get n5TopicDunia;

  /// N4 topic: 壊れる, 泥棒, 忘れ物.
  ///
  /// In en, this message translates to:
  /// **'Trouble & mishaps'**
  String get n5TopicMasalah;

  /// N3 topic: 素直, 派手, 印象, 第一印象.
  ///
  /// In en, this message translates to:
  /// **'Personality & looks'**
  String get n5TopicKepribadian;

  /// N3 topic: 面接, 履歴書, 応募, 正社員.
  ///
  /// In en, this message translates to:
  /// **'Job hunting'**
  String get n5TopicKarier;

  /// N3 topic: 保存, 削除, 添付, ダウンロード.
  ///
  /// In en, this message translates to:
  /// **'Computers & internet'**
  String get n5TopicKomputer;

  /// The solid button of the N5 page.
  ///
  /// In en, this message translates to:
  /// **'Start studying'**
  String get n5Start;

  /// When a topic has nothing to study today.
  ///
  /// In en, this message translates to:
  /// **'Every card in this topic is known for today. Come back tomorrow, or pick another topic.'**
  String get n5NothingToday;

  /// Hint at the bottom of the card front.
  ///
  /// In en, this message translates to:
  /// **'Tap the card to flip it'**
  String get n5TapToFlip;

  /// Button under the card front.
  ///
  /// In en, this message translates to:
  /// **'Flip card'**
  String get n5Flip;

  /// Small caps label above the word with kanji on the card back.
  ///
  /// In en, this message translates to:
  /// **'Kanji'**
  String get n5LabelKanji;

  /// Label above the kana line and romaji on the card back.
  ///
  /// In en, this message translates to:
  /// **'Kana · Romaji'**
  String get n5LabelKanaRomaji;

  /// Label above a word that is normally written in kana (これ, コーヒー).
  ///
  /// In en, this message translates to:
  /// **'Usually written in kana'**
  String get n5LabelKanaUsual;

  /// Label above the romaji of a kana-only word.
  ///
  /// In en, this message translates to:
  /// **'Romaji'**
  String get n5LabelRomaji;

  /// Label above the meaning.
  ///
  /// In en, this message translates to:
  /// **'Meaning'**
  String get n5LabelMeaning;

  /// Card back: label above the example sentence.
  ///
  /// In en, this message translates to:
  /// **'Example'**
  String get n5LabelExample;

  /// Card back: other readings/spellings of the word, e.g. "juga: し".
  ///
  /// In en, this message translates to:
  /// **'also: {alts}'**
  String n5AlsoRead(String alts);

  /// Tooltip of the small speaker next to the example sentence.
  ///
  /// In en, this message translates to:
  /// **'Listen to the example'**
  String get n5SpeakExample;

  /// Hint under the tappable kana/kanji on the card back.
  ///
  /// In en, this message translates to:
  /// **'Tap a letter to see how to write it'**
  String get n5TapLetters;

  /// Answer: not known yet, comes back in this session.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get n5NotYet;

  /// Answer: known, comes back after 1, 3, 7, 14, 30, 60 days.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get n5Known;

  /// Under Belum / Hafal.
  ///
  /// In en, this message translates to:
  /// **'Not yet: back in this session · Got it: back in {days, plural, =1{1 day} other{{days} days}}'**
  String n5AnswerHint(int days);

  /// Tooltip of the speaker button (Japanese voice of the phone).
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get n5Speak;

  /// Title of the sheet shown when the phone has no Japanese text-to-speech voice.
  ///
  /// In en, this message translates to:
  /// **'No Japanese voice on this phone yet'**
  String get n5VoiceTitle;

  /// Text of the voice sheet.
  ///
  /// In en, this message translates to:
  /// **'The speaker uses your phone\'s own Japanese voice, offline. Add it once:'**
  String get n5VoiceBody;

  /// Step 1 of adding a Japanese voice (Android; menu names vary by phone).
  ///
  /// In en, this message translates to:
  /// **'Open the phone\'s Settings › Additional settings / System › Languages & input › Text-to-speech output.'**
  String get n5VoiceStep1;

  /// Step 2 of adding a Japanese voice.
  ///
  /// In en, this message translates to:
  /// **'Pick Google\'s engine, tap its gear › Install voice data › Japanese (日本語) and download it.'**
  String get n5VoiceStep2;

  /// Step 3 of adding a Japanese voice.
  ///
  /// In en, this message translates to:
  /// **'Come back to the card and tap the speaker again.'**
  String get n5VoiceStep3;

  /// Closes the voice sheet.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get n5VoiceOk;

  /// Title at the end of a session.
  ///
  /// In en, this message translates to:
  /// **'Session done!'**
  String get n5DoneTitle;

  /// Words answered Hafal (last answer) and words that needed Belum at least once.
  ///
  /// In en, this message translates to:
  /// **'{known} known · {notYet} not yet'**
  String n5DoneSummary(int known, int notYet);

  /// Solid button at the end of a session.
  ///
  /// In en, this message translates to:
  /// **'Back to N5 Flashcard'**
  String get n5DoneBack;

  /// Starts another session.
  ///
  /// In en, this message translates to:
  /// **'Study more'**
  String get n5DoneAgain;

  /// Title next to a kanji in the writing sheet.
  ///
  /// In en, this message translates to:
  /// **'Kanji'**
  String get n5KanjiTitle;

  /// Under the kanji in the writing sheet: its strokes and the word it came from.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 stroke} other{{count} strokes}} · from {word}'**
  String n5KanjiInfo(int count, String word);

  /// Title of a small kana (っ = small tsu) in the writing sheet.
  ///
  /// In en, this message translates to:
  /// **'small {sound}'**
  String n5SmallKana(String sound);

  /// Credit line in Tentang.
  ///
  /// In en, this message translates to:
  /// **'N5 word list: Jonathan Waller\'s JLPT Resources, tanos.co.uk (CC BY)'**
  String get creditTanos;

  /// Credit line in Tentang.
  ///
  /// In en, this message translates to:
  /// **'Readings and English meanings: JMdict, EDRDG (CC BY-SA 4.0)'**
  String get creditJmdict;

  /// Tentang: credit for the JTC word lists and example sentences.
  ///
  /// In en, this message translates to:
  /// **'N5-N3 word lists: Japan Tech Career (japantechcareer.com)'**
  String get creditJtc;

  /// Tooltip of the ⋯ button on the N5 progress card.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get n5MoreActions;

  /// The one item of the ⋯ menu on the N5 progress card (danger color).
  ///
  /// In en, this message translates to:
  /// **'Reset progress…'**
  String get n5ResetMenu;

  /// Title of the reset dialog.
  ///
  /// In en, this message translates to:
  /// **'Reset progress?'**
  String get n5ResetTitle;

  /// Reset dialog text. Only flashcard progress is cleared; Tulisan/Arah/Urutan stay.
  ///
  /// In en, this message translates to:
  /// **'The chosen cards go back to Not yet and their review dates are cleared. Your card settings stay the same. This can\'t be undone.'**
  String get n5ResetBody;

  /// Reset option for the topic chosen on the page.
  ///
  /// In en, this message translates to:
  /// **'This topic: {topic}'**
  String n5ResetTopic(String topic);

  /// Reset option for the whole deck.
  ///
  /// In en, this message translates to:
  /// **'All cards'**
  String get n5ResetAll;

  /// Under a reset option: words in it, and how many are Hafal now.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 card} other{{count} cards}} · {known} known'**
  String n5ResetCounts(int count, int known);

  /// Reset dialog: close without changes.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get n5ResetCancel;

  /// Reset dialog: the red button that resets.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get n5ResetConfirm;

  /// Message after a reset. scope = a topic name or n5ResetScopeAll.
  ///
  /// In en, this message translates to:
  /// **'Progress reset for {scope} ({count, plural, =1{1 card} other{{count} cards}})'**
  String n5ResetDone(String scope, int count);

  /// The scope inside n5ResetDone when every card was reset (lower case, mid-sentence).
  ///
  /// In en, this message translates to:
  /// **'all cards'**
  String get n5ResetScopeAll;

  /// The muted line above Lanjutkan on the deck page; the current word follows after " · ".
  ///
  /// In en, this message translates to:
  /// **'Unfinished session: card {at} of {total}'**
  String n5ResumeLine(int at, int total);

  /// The solid button of the deck page when the level has an unfinished session: it opens the card left at.
  ///
  /// In en, this message translates to:
  /// **'Continue · {at}/{total}'**
  String n5Resume(int at, int total);

  /// The link under Lanjutkan: drops the unfinished session and starts a new set.
  ///
  /// In en, this message translates to:
  /// **'Start a new session'**
  String get n5NewSession;

  /// The writing sheet of a kanji opened from the Mirip tab (no word to name).
  ///
  /// In en, this message translates to:
  /// **'{count} strokes'**
  String n5LetterStrokes(int count);

  /// Under the current letter on a card of the writing sheet's Mirip tab.
  ///
  /// In en, this message translates to:
  /// **'this'**
  String get miripThis;

  /// The writing sheet's Mirip tab when the letter has no look-alike.
  ///
  /// In en, this message translates to:
  /// **'No letter in our list looks like {letter}.'**
  String miripSheetNone(String letter);

  /// The muted line under miripSheetNone.
  ///
  /// In en, this message translates to:
  /// **'The Look-alike tab stays; the number on it shows how many letters look alike.'**
  String get miripSheetNoneHint;

  /// Screen-reader label of the count on the Mirip tab.
  ///
  /// In en, this message translates to:
  /// **'{count} look-alike letters'**
  String miripSheetCount(int count);

  /// Tip of a hiragana/katakana look-alike pair in the writing sheet's Mirip tab.
  ///
  /// In en, this message translates to:
  /// **'{hiragana} (hiragana) and {katakana} (katakana) are both read {romaji}. Katakana is straighter and more angular.'**
  String miripCrossTip(String hiragana, String katakana, String romaji);

  /// Link word on a kanji Mirip card: a whole part (radical) is added.
  ///
  /// In en, this message translates to:
  /// **'+ part'**
  String get miripPartPart;

  /// Tip of the look-alike kanji card 末 / 未 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'末: the top line is longer. 未: the lower line is longer.'**
  String get miripTipJ1;

  /// Tip of the look-alike kanji card 土 / 士 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'土: the bottom line is longer. 士: the top line is longer.'**
  String get miripTipJ2;

  /// Tip of the look-alike kanji card 人 / 入 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'人: the left leg is the long one. 入: the right leg is long and starts at the top.'**
  String get miripTipJ3;

  /// Tip of the look-alike kanji card 目 / 日 / 白 / 百 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'日 + a line = 目. 日 + a dot on top = 白. 白 + a line on top = 百.'**
  String get miripTipJ4;

  /// Tip of the look-alike kanji card 白 / 自 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'Both have a dot on top. 白 has 1 line inside, 自 has 2.'**
  String get miripTipJ5;

  /// Tip of the look-alike kanji card 犬 / 大 / 太 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'大 + a dot at the top right = 犬. 大 + a dot below = 太.'**
  String get miripTipJ6;

  /// Tip of the look-alike kanji card 休 / 体 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'Same left (イ). Right: 休 = 木, 体 = 本 (a short line at the bottom).'**
  String get miripTipJ7;

  /// Tip of the look-alike kanji card 木 / 本 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'本 = 木 + a short line at the bottom.'**
  String get miripTipJ8;

  /// Tip of the look-alike kanji card 右 / 左 / 石 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'右: the ノ pokes up, 口 below. 左: 工 below. 石: the flat line is on top, 口 below.'**
  String get miripTipJ9;

  /// Tip of the look-alike kanji card 千 / 干 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'The first stroke: 千 slants, 干 is flat.'**
  String get miripTipJ10;

  /// Tip of the look-alike kanji card 力 / 万 / 方 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'力 + a top line = 万. 万 + a dot on top = 方.'**
  String get miripTipJ11;

  /// Tip of the look-alike kanji card 玉 / 主 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'The dot: 玉 at the bottom right, 主 on top.'**
  String get miripTipJ12;

  /// Tip of the look-alike kanji card 午 / 牛 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'The vertical: 牛 pokes through the top, 午 does not.'**
  String get miripTipJ13;

  /// Tip of the look-alike kanji card 天 / 夫 / 失 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'The slanted stroke: in 天 it starts under the top line, in 夫 it pokes above. 失 = 夫 + a small ノ at the top left.'**
  String get miripTipJ14;

  /// Tip of the look-alike kanji card 田 / 由 / 申 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'The middle line: 田 stays inside, 由 pokes out on top, 申 on top and bottom.'**
  String get miripTipJ15;

  /// Tip of the look-alike kanji card 待 / 持 / 特 / 時 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'Same right side (寺). Left: 待 彳 (going), 持 扌 (hand), 特 牛 (cow), 時 日 (sun).'**
  String get miripTipJ16;

  /// Tip of the look-alike kanji card 間 / 問 / 聞 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'Same gate 門. Inside: 間 日, 問 口 (mouth = ask), 聞 耳 (ear = hear).'**
  String get miripTipJ17;

  /// Tip of the look-alike kanji card 開 / 閉 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'Inside the gate: 開 (open) 开, 閉 (closed) 才.'**
  String get miripTipJ18;

  /// Tip of the look-alike kanji card 買 / 員 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'Same bottom (貝). Top: 買 罒, 員 口.'**
  String get miripTipJ19;

  /// Tip of the look-alike kanji card 読 / 続 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'Same right side (売). Left: 読 言 (words = read), 続 糸 (thread = continue).'**
  String get miripTipJ20;

  /// Tip of the look-alike kanji card 姉 / 妹 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'Same left (女). Right: 姉 市, 妹 未.'**
  String get miripTipJ21;

  /// Tip of the look-alike kanji card 晴 / 清 / 情 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'Same right (青). Left: 晴 日 (sunny), 清 氵 (water = pure), 情 忄 (heart = feeling).'**
  String get miripTipJ22;

  /// Tip of the look-alike kanji card 険 / 験 / 検 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'Same right. Left: 険 阝 (hill = danger), 験 馬 (horse = test), 検 木 (wood = inspect).'**
  String get miripTipJ23;

  /// Tip of the look-alike kanji card 識 / 職 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'Same right. Left: 識 言 (words = knowledge), 職 耳 (ear = job).'**
  String get miripTipJ24;

  /// Tip of the look-alike kanji card 輪 / 論 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'Same right. Left: 輪 車 (wheel = ring), 論 言 (words = argument).'**
  String get miripTipJ25;

  /// Tip of the look-alike kanji card 今 / 令 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'Same roof. Below: 今 = 一 + フ, 令 = 丶 + 卩 (with a vertical).'**
  String get miripTipJ26;

  /// Tip of the look-alike kanji card 鳥 / 島 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'Same top. Bottom: 鳥 4 dots (灬), 島 山 (mountain = island).'**
  String get miripTipJ27;

  /// Tip of the look-alike kanji card 母 / 毎 / 海 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'母 + ノ一 on top = 毎. 毎 + 氵 (water) = 海 (sea).'**
  String get miripTipJ28;

  /// Tip of the look-alike kanji card 夕 / 外 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'外 = 夕 + ト on the right.'**
  String get miripTipJ29;

  /// Tip of the look-alike kanji card 北 / 比 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'北: the halves face away from each other. 比: both halves face the same way.'**
  String get miripTipJ30;

  /// Tip of the look-alike kanji card 子 / 字 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'字 = 宀 (roof) + 子.'**
  String get miripTipJ31;

  /// Tip of the look-alike kanji card 新 / 親 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'Same left (立 + 木). Right: 新 斤 (axe), 親 見 (see).'**
  String get miripTipJ32;

  /// Tip of the look-alike kanji card 経 / 軽 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'Same right. Left: 経 糸 (thread), 軽 車 (vehicle = light).'**
  String get miripTipJ33;

  /// Tip of the look-alike kanji card 場 / 湯 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'Same right. Left: 場 土 (soil = place), 湯 氵 (water = hot water).'**
  String get miripTipJ34;

  /// Tip of the look-alike kanji card 飲 / 飯 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'Same left (飠 food). Right: 飲 欠 (drink), 飯 反 (rice, meal).'**
  String get miripTipJ35;

  /// Tip of the look-alike kanji card 九 / 丸 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'丸 = 九 + a dot.'**
  String get miripTipJ36;

  /// Tip of the look-alike kanji card 小 / 少 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'少 = 小 + a long slanted stroke below.'**
  String get miripTipJ37;

  /// Tip of the look-alike kanji card 遠 / 園 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'Same middle (袁). 遠: ⻌ (road = far) at the bottom left. 園: a box 囗 around it (garden).'**
  String get miripTipJ38;

  /// Tip of the look-alike kanji card 東 / 車 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'Same body (日 on a vertical). 東: legs ノ㇏ below. 車: a long flat line below.'**
  String get miripTipJ39;

  /// Tip of the look-alike kanji card 雪 / 電 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'Same top (雨 rain). Bottom: 雪 ヨ, 電 申 with a tail.'**
  String get miripTipJ40;

  /// Tip of the look-alike kanji card 旅 / 族 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'Same left and top. Bottom right: 旅 bends like 衣, 族 is 矢 (arrow).'**
  String get miripTipJ41;

  /// Tip of the look-alike kanji card 住 / 注 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'Same right (主). Left: 住 イ (person = live), 注 氵 (water = pour).'**
  String get miripTipJ42;

  /// Tip of the look-alike kanji card 先 / 洗 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'洗 = 氵 (water) + 先: wash.'**
  String get miripTipJ43;

  /// Tip of the look-alike kanji card 首 / 道 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'道 = 首 + ⻌ (road).'**
  String get miripTipJ44;

  /// Tip of the look-alike kanji card 代 / 貸 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'貸 = 代 + 貝 (money) below: lend.'**
  String get miripTipJ45;

  /// Tip of the look-alike kanji card 者 / 暑 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'暑 = 日 (sun) on top + 者: hot.'**
  String get miripTipJ46;

  /// Tip of the look-alike kanji card 帰 / 婦 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'Same right. Left: 帰 two short strokes, 婦 女 (woman).'**
  String get miripTipJ47;

  /// Tip of the look-alike kanji card 料 / 科 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'Same right (斗). Left: 料 米 (rice), 科 禾 (grain plant).'**
  String get miripTipJ48;

  /// Tip of the look-alike kanji card 部 / 都 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'Same right (阝). Left: 部 立 + 口, 都 者.'**
  String get miripTipJ49;

  /// Tip of the look-alike kanji card 交 / 校 (writing sheet, Mirip tab).
  ///
  /// In en, this message translates to:
  /// **'校 = 木 (wood) + 交: school.'**
  String get miripTipJ50;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
