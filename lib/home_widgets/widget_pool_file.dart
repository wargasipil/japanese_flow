import '../kana.dart';
import '../l10n/app_localizations.dart';
import '../lock/kana_pool.dart';
import '../lock/kana_words.dart';
import '../mirip/mirip_groups.dart';
import 'home_widget_kind.dart';

/// The pool file of one home-screen widget, `<filesDir>/widgets/<id>.json`.
/// Flutter is the single source of truth: it writes the kana of the
/// widget's groups with their words and meanings in the app's language, plus
/// the widget's texts from the ARB files. Kotlin (`WidgetPool.kt`) only reads
/// it and picks.
///
/// `{"v":1, "kind", "lang", "groups":[groupKey], "labels":{key: text},
/// "romaji":[every romaji of the tables], "kana":[{"k","r","s","o","w","wr","m"}]}`
/// with k = kana, r = romaji, s = `h`/`k` (its script), o = the same sound in
/// the other script, w / wr / m = example word, its romaji, its meaning.
/// The look-alike widgets (E, F) also get `"mirip":[{"id", "s", "kind",
/// "tip", "kana":[{"k","r"}]}]`: their groups, whose pictures are
/// `mirip/<light|dark>/<id>.png` and `<id>_<n>.png` ([MiripWidgetArt]).
Map<String, Object?> widgetPoolJson({
  required HomeWidgetKind kind,
  required Iterable<KanaGroup> groups,
  required AppLocalizations l,
  required KanaWords words,
}) {
  final fitted = kind.fitGroups(groups);
  return {
    'v': 1,
    'kind': kind.name,
    'lang': l.localeName,
    'groups': [
      for (final g in allKanaGroups)
        if (fitted.contains(g)) groupKey(g),
    ],
    'labels': widgetLabels(l),
    'romaji': allRomaji,
    if (kind.scripts)
      'mirip': [
        for (final entry in widgetMiripEntries(fitted))
          {
            'id': entry.id,
            's': entry.katakana ? 'k' : 'h',
            'kind': entry.group.kinds
                .map(l.miripKind)
                .join(' · ')
                .toLowerCase(),
            'tip': [for (final tip in entry.group.tips) tip(l)].join(' '),
            'kana': [
              for (final k in entry.group.kana)
                {'k': k.kana, 'r': romajiOf(k.kana) ?? ''},
            ],
          },
      ],
    'kana': [
      for (final kana in kanaPool(fitted))
        {
          'k': kana.kana,
          'r': kana.romaji,
          's': kana.script == KanaScript.hiragana ? 'h' : 'k',
          'o': kana.script == KanaScript.hiragana
              ? kana.katakana
              : kana.hiragana,
          ...?switch (words[kana.kana]) {
            final word? => {
              'w': word.word,
              'wr': word.reading,
              'm': word.meaning(l.localeName),
            },
            null => null,
          },
        },
    ],
  };
}

/// The texts on the widgets, by the keys `WidgetLabels.kt` reads. Messages
/// with values keep `{name}` placeholders; Kotlin fills them in.
Map<String, String> widgetLabels(AppLocalizations l) => {
  'hiragana': l.navHiragana,
  'katakana': l.navKatakana,
  'reveal': l.widgetReveal,
  'example': l.widgetExample,
  'write': l.widgetWrite,
  'more': l.widgetMore,
  'quizTitle': l.widgetQuizTitle,
  'quizAsk': l.widgetQuizAsk,
  'quizRight': l.widgetQuizRight,
  'quizWrong': l.widgetQuizWrong('{kana}', '{romaji}'),
  'quizNext': l.widgetQuizNext,
  'quizScore': l.widgetQuizScore('{right}', '{total}'),
  'pair': l.widgetPairName,
  'shuffle': l.widgetShuffle,
  'open': l.widgetOpen,
  'settings': l.widgetSettings,
  'miripName': l.widgetMiripName,
  'miripNext': l.widgetMiripNext,
  'miripOpen': l.widgetMiripOpen,
  'miripSetup': l.widgetMiripSetup,
  'tellApartName': l.widgetTellApartName,
  'tellApartAsk': l.widgetTellApartAsk('{romaji}'),
  'tellApartWhich': l.widgetTellApartWhich,
  'tellApartNext': l.widgetTellApartNext,
};

/// The look-alike groups of a widget with [groups] (Dasar groups standing
/// for their scripts): the Mirip tab's groups, without the dakuten card.
List<MiripEntry> widgetMiripEntries(Set<KanaGroup> groups) => [
  for (final script in KanaScript.values)
    if (groups.any((g) => g.script == script))
      ...miripEntries(katakana: script == KanaScript.katakana),
];

/// Every romaji of the three tables, once (じ and ぢ are both "ji"): the
/// quiz takes wrong choices from here when a widget's pool is tiny.
final List<String> allRomaji = [
  ...{
    for (final g in allKanaGroups)
      if (g.script == KanaScript.hiragana)
        for (final kana in kanaOfGroup(g)) kana.romaji,
  },
];
