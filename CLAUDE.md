# Japanese Flow

Flutter app (Android, iOS, web, macOS, Windows, Linux). UI widgets come from
`package:material_ui/material_ui.dart`.

## Brand and theme

The look must stay consistent with our web brand, **San UI Kit**:

- Docs: https://wargasipil.github.io/san_ui_kit
- Repo: https://github.com/wargasipil/san_ui_kit
- Local copy, if present: `../../typescripts/packages/san_ui_kit`

The kit is React/Chakra, so it cannot be imported here: copy its values. The
source of truth is `src/theme/colors.ts`, and the rules are in
`docs/guidelines.md`. If this table and the kit differ, the kit wins; update
the table.

| Token | Light | Dark | Use |
| --- | --- | --- | --- |
| `brand.solid` | `#4f46e5` | `#5f60ef` | Main action fill, white text on it |
| `brand.fg` | `#4f46e5` | `#818cf8` | Links, selection |
| `brand.focusRing` | `#4f46e5` | `#818cf8` | Focus ring |
| `brand.subtle` | `#e0e7ff` | `#1e1b4b` | Soft brand background |
| `page` | `#fafafa` | `#09090b` | Page background |
| `surface` | `#ffffff` | `#18181b` | Cards |
| `ink` | `#18181b` | `#fafafa` | Text |
| `ink.muted` | `#52525b` | `#a1a1aa` | Secondary text |
| `border` | `#e4e4e7` | `#27272a` | Borders |
| `error` | `#b91c1c` | `#f87171` | Validation text |

- The colors live in `lib/theme.dart`; no hex values in widgets. Use
  `Theme.of(context).colorScheme`: `primary` is `brand.fg`, `brandSolid` (an
  extension) is `brand.solid`.
- Every screen works in light and dark mode.
- Brand indigo is for the main action, selection, links and focus, never a
  status. Status: green = success, red = error, orange = warning,
  blue = running or info.
- One solid brand button per view.
- System font only, no bundled or web fonts.
- UI icons are Lucide (`lucide_icons_flutter`), flat outline style. No filled or
  gradient icons, no emoji as icons. One exception: the Hiragana and Katakana
  pages use the letters あ and ア (`KanaIcon`).
- Bottom bar (`lib/app_shell.dart`, `lib/app_bottom_bar.dart`): exactly three
  items, current page | menu | account. New pages go in the menu (`pages` in
  `lib/app_home.dart`), not in the bar. Menu groups: Beranda, "Kana"
  (Hiragana, Katakana), "Kosakata" (N5 Flashcard, N4 Flashcard, N3 Flashcard), "Aplikasi" (Pengaturan).
  `MenuPage.badge` puts a small tag after a label ("Baru").
- A menu page can have sub-pages (`MenuPage.subPages`, `lib/sub_pages.dart`):
  the top bar shows the sub-page's title with a Back arrow, system Back and
  the arrow return to the page, the bottom bar keeps showing the menu page.
  Tapping the page's bar item or picking it in the menu shows its top again.
  `AppShell.open(context, 'settings', sub: 'theme')` opens a sub-page.

## Pengaturan and Akun

- Every setting lives in the menu page **Pengaturan** (`lib/settings_page/`,
  San's pick B: a short list, one page per topic). The list
  (`SettingsList`): "Belajar di luar aplikasi" = Layar kunci ("Mati" /
  "Aktif · gaya <style>") and Widget di beranda ("<n> jenis · terpasang <N>"),
  both Android only; "Tampilan" = Tema and Bahasa; "Tentang" = Tentang
  Japanese Flow ("Versi <v> · data goresan KanjiVG"). The values follow the
  settings live. Topics are `SettingsTopic` (their names are the sub-page
  ids); `SettingsNav` (kept by `AppHome`) says which page shows.
- Each topic page holds the card that used to be on Akun, unchanged:
  `LockScreenCard`, `WidgetsCard`, `ThemeCard`, `LanguageCard`, `AboutCard`.
  All of them stay alive in an `IndexedStack` while another shows, so the
  lock cards still redraw on a language change and a running redraw goes on
  after Back.
- **Akun** (San's pick a) is small: the Tentang card (`lib/about/`: name,
  version, KanjiVG credit, "Kebijakan privasi" opening the policy in the
  browser through `url_launcher`; no INTERNET permission needed) and a
  "Pengaturan" row that opens the menu page. Learning progress on Akun is a
  later feature.
- The version shown is `appVersion` in `lib/about/app_version.dart`; raise it
  with `version:` in pubspec.yaml (a test checks they match).

## Language

- Indonesian users first, English second. Every visible text lives in
  `lib/l10n/app_id.arb` and `app_en.arb` (Flutter `gen_l10n`; `app_en.arb` is
  the template), read with `AppLocalizations.of(context)`. No text literals in
  widgets, except language names (shown in their own language) and Japanese.
- The language follows the phone: English only when the phone prefers English
  to Indonesian, Indonesian for every other language (`resolveLocale` in
  `lib/settings.dart`). Pengaturan > Bahasa has a switch: Indonesia / English /
  Sistem. The choice and the theme are kept with `shared_preferences`.
- A Japanese word inside a sentence keeps its letters together with U+2060
  WORD JOINER between them (see `pathKatakanaText`), so it never breaks across
  lines.
- Brand line: id "Nyalakan apinya. Jaga alirannya.", en "Light the spark.
  Keep the flow." (the fire kanji 火 + Flow).

## App icon

- Concept: the fire kanji **火**.
- Kit rule: a dark rounded square with a white line drawing.
- Chosen: the **Brush** drawing, white and `#c7d2fe` on `#1e1b4b`. The master is
  `design/icon/app-icon.svg`; regenerate every platform's icon files from it when
  it changes. The other files in `design/icon/` are drafts that were not chosen.

## Name

The visible name is **Japanese Flow**. `japanese_flow` is only the Dart package
and build name.

App ID: `com.wargasipil.japanese_flow` on Android and Linux,
`com.wargasipil.japaneseFlow` on iOS and macOS (Apple allows no underscores).

## Previews

Give mockups and previews as local files in this project. Do not create online
artifacts.

- Preview build: `flutter build web --release --dart-define=JF_PREVIEW=true -o
  build/web_preview` (`lib/preview/`). The URL picks the screen:
  `?shot=write|trace|akun|menu|settings|settings-<lock|widgets|theme|language|about>|lock-<classic|strokes|pair|poster|mirip>|mirip|mirip-end|mirip-play|widget-config&theme=light|dark&lang=id|en`
  (`&kana=kya` for a lock card, `&group=k0` for lock-mirip; `&page=hiragana|katakana` and `&at=0.75`
  for the Mirip shots, `lib/preview/mirip_preview.dart`; `&kind=mirip|tellApart` for widget-config). It fakes the Android side. Screenshot with
  headless chromium and a fresh `--user-data-dir` each time (the snap profile
  and Flutter's service worker otherwise serve an older build).
- Lock cards as the phone makes them: `flutter test
  tool/render_lock_cards_test.dart --dart-define=OUT=<dir>` renders PNGs at the
  Oppo's 1080 x 2412 with the real off-screen renderer and the host's Noto Sans
  CJK (web previews may show tofu boxes for big kana while the web fallback
  font loads).

## Kana sheet

- Tapping a kana in the Hiragana/Katakana tables opens `showKanaSheet`
  (`lib/kana_sheet/`): the kana, romaji, "<script> · N goresan", and two tabs.
  - **Cara menulis**: stroke-order animation (`StrokePlayback` holds the state,
    `StrokePlayer` the ticker): done strokes `onSurface`, the current one
    `primary`, coming ones `outlineVariant`, numbers at each pen-down. Previous
    / Putar-Jeda (the one solid button) / next, speed chip 1x -> 0.5x -> 2x.
    Plays on open. A combined kana (きゃ) is its characters side by side.
  - **Coba tulis**: free tracing, no checking (San's choice): faint kana,
    dashed centre guides, undo / Hapus / show-hide the guide. The pad claims
    the pointer at once, so drawing never drags the sheet.
- Stroke data: `assets/kana_strokes.json` = `{kana: [svg path d, ...]}` from
  KanjiVG (CC BY-SA 3.0, `assets/KANJIVG-LICENSE.txt`), 148 kana, 109 x 109
  box, parsed by `lib/strokes/svg_path.dart` (M/L/C/S, absolute and relative).
  Keep the credit line "Data goresan: KanjiVG (CC BY-SA 3.0)" in Tentang (Akun
  and Pengaturan > Tentang).

## Mirip (look-alike kana)

- The 4th tab of the Hiragana and Katakana pages (`KanaTab.mirip` in
  `lib/kana_page.dart`, label "Mirip" / "Look-alike"), after the approved
  mockup (San's pick B). Code in `lib/mirip/`, made to be reused (lock-screen
  style, widgets):
  - Data: `mirip_groups.dart` (exports the model `mirip_group.dart` and the
    lists `mirip_hiragana.dart`, `mirip_katakana.dart`; `miripOf(katakana:)`,
    `miripCross`, the `MiripTexts` labels). A `MiripScript` = the groups,
    the 15 kana without a look-alike, the dakuten card, big/small pairs and
    the cross-script look-alikes.
  - Drawing: `MiripPainter` (one kana from the KanjiVG strokes; `MiripMark`
    = stroke index from 0 in writing order + `from` fraction (0 = whole
    stroke) + `arrow` head at its end, drawn in `primary` = brand.fg; the
    rest in `onSurface`). `MiripKanaView` = one kana + romaji (+ the turn
    ghost), `MiripLinkView` = arrow/turn/mirror icon + word, `MiripCard` =
    a whole group, `MiripTab` = the tab.
  - Animation: `MiripTimeline` turns a group into steps for the existing
    `StrokePlayback` (900 ms per step): every kana's body stroke by stroke,
    then the accent parts (one by one along the chain for "Tambah goresan",
    all kana together otherwise), then each turn (the kana on the left,
    in accent, rotates/flips into the one on the right and fades into it).
    Tapping a card plays it; tapping a kana opens its sheet.
- Kinds (`MiripKind`, the card label): `added` Tambah goresan (a chain with
  arrow links "+ coret"), `sameBody` Badan sama, beda di sini, `turned`
  Diputar / dicermin (`MiripLink(angle:, flip:)`: rotate clockwise, then
  mirror left-right), `direction` Arah goresan (marks with `arrow: true`).
  A card can have two kinds (き ← さ → ち).
- Add a group: a `MiripGroup` in the script's list with its kinds, rows of
  `MiripKana(kana, [MiripMark(...)])` and `MiripLink(MiripPart.x)` (a link
  always between two kana; `left: true` when the base is on the right), and
  a tip: new ARB keys `miripTip...` in both files (Indonesian first). Find
  the stroke index on a KanjiVG sheet (render the strokes numbered and
  look; do not guess), then run `flutter test test/mirip_test.dart`: every
  basic kana exactly once per script (groups + standalone = 46), every mark
  on a real stroke, dakuten marks = the strokes after the plain kana. Then
  look at it: `flutter test tool/render_mirip_test.dart
  --dart-define=OUT=<dir>` draws the whole tab (light/dark, id/en, both
  scripts, mid-animation frames) with Noto Sans CJK.
- The Lucide font in this package draws `flipVertical2` as the left|right
  mirror (two triangles at a vertical dashed line): that one is the mirror
  link's icon.
- Small kana (ゃ, っ, ッ) are text only: っ/ッ are not in the stroke data.
- **Kanji look-alikes** (1.4.1, the writing sheet's Mirip tab, mockup
  jf_write_mirip_1): `mirip_kanji.dart` = 50 hand-checked groups (112 kanji
  of the N5-N3 decks), kind `sameBody` (marks on the differing part) or
  `added` (a chain with links; `MiripPart.part` "+ bagian" for a whole
  radical), tips `miripTipJ1..50` in both ARB files. Reading + meaning
  under each kanji (`mirip_kanji_info.dart`, two lines "matsu" / "akhir"
  so a chain of four stays big). Generated by
  `python3 tool/mirip_kanji_gen.py` (the list, readings and tips live
  there; then `flutter gen-l10n`). Mark
  indices were read off numbered KanjiVG sheets of
  `assets/<level>/strokes.json`, then every card was looked at:
  `flutter test tool/render_n5_test.dart --dart-define=OUT=<dir>
  --dart-define=JFN8_ONLY=true` renders all 50 (`jfn8_kanji_*_pNN`, 4 a
  page, numbered J1..J50) besides the resume and sheet shots. 学 has no
  look-alike on purpose (the empty state). A kanji may be in two groups
  only of different kinds (白: 日→白→百 and 白/自); the test checks it.

## Lock screen (Android only)

- Pengaturan > "Layar kunci" (`lib/lock/`, hidden off Android): on/off,
  tick boxes Hiragana/Katakana x Dasar 46 / Dakuten 25 / Gabungan 33 (default
  Hiragana Dasar; the last ticked box stays on), "N kana dalam acakan", and the
  card style: Klasik (default), Urutan goresan, Pasangan, Poster + kata,
  Mirip (see "Mirip on the lock screen").
  Settings: `LockSettings` in shared_preferences (`lock_*` keys).
- Flutter draws the cards; Kotlin only shows them. `LockCard` is ONE widget for
  the Akun thumbnails and the PNGs (everything scales with the height). When on,
  every change of style, groups, language or screen size redraws all cards with
  `renderWidgetPng` (off screen, the phone's physical size) into
  `<filesDir>/lock_kana/cards.new`, swapped to `cards/` when done
  ("Menyiapkan kartu… n/N"). Card colors are `LockColors` in `lib/theme.dart`
  (wallpapers: one look in light and dark).
- `LockKanaService.kt`: a quiet foreground service (type `specialUse`, low
  importance notification "Kana di layar kunci aktif"). Its SCREEN_OFF
  receiver picks a purely random PNG (`CardPicker`, San's choice) and sets it
  with `WallpaperManager.setBitmap(..., FLAG_LOCK)`: lock screen only, the
  home wallpaper stays. No Flutter engine and no drawing in the service.
  `BootReceiver` restarts it after boot/update when on (flag in the native
  `lock_kana` prefs). Channel `com.wargasipil.japanese_flow/lock`:
  cardsFolder, start, stop, isRunning, requestNotifications,
  openBatterySettings, openAppSettings.
- First enable shows the guide sheet: turn off the lock-screen magazine
  (Oppo Glance, Xiaomi carousel), battery "No restrictions".
- Example words: `assets/kana_words.json`, one simple word per kana (all 148
  stroke characters and every combined kana), meanings in id and en; みゅ, ビョ
  and ピャ have no common word in their own script, so the word is in the other
  script and its meaning says so. Kotlin JVM test: `cd android && ./gradlew
  :app:testDebugUnitTest`.

## Mirip on the lock screen

- The 5th card style `LockStyle.mirip` (label "Mirip" / "Look-alike",
  mockup jf_mirip_lock_1, San's yes): ONE card per look-alike group, not per
  kana. `MiripLockCard` (`lib/lock/lock_card_mirip.dart`) on `LockColors.indigo`
  like Urutan goresan: the kind in capitals, the group drawn by `MiripStill`
  (`lib/mirip/mirip_still.dart`: the tab's drawing as a still picture with
  colors and link words passed in, no Theme/Localizations, so it renders off
  screen), the tip, and "HURUF MIRIP · HIRAGANA". Content sits a bit below
  the middle; the top stays free for Android's clock.
- Pool (`miripLockPool`, `lib/lock/mirip_lock_pool.dart`): a script's groups
  (13 hiragana / 11 katakana) when ANY of its boxes is ticked, plus its
  dakuten-vs-handakuten card when its Dakuten box is. Kana without a
  look-alike make no card. The shuffle line says "N kelompok dalam acakan"
  in this style (`KanaGroupsPicker.poolText`).
- Same pipeline as the other styles: `LockCardData.ofMirip(MiripCardText)`
  (texts resolved in the app's language), PNG ids `m_<group id>`, the render
  key starts with the style name, so switching style redraws. Kotlin is
  unchanged (random pick of a file).
- Group ids everywhere (lock files, widget files, links): `miripEntries()` in
  `mirip_groups.dart` = `h0`..`h12`, `k0`..`k10` in tab order, `h_marks` /
  `k_marks` for the dakuten card; `miripById(id)`.
- Look: `flutter test tool/render_mirip_extra_test.dart --dart-define=OUT=<dir>`
  renders Mirip cards at the Oppo's size with Noto Sans CJK, plus the widget
  pictures below.

## Widgets E/F (look-alike kana)

- San picked E and F of mockup jf_mirip_widget_1 (not G). Both 4x2, kinds
  `HomeWidgetKind.mirip` / `tellApart` (Kotlin `KanaWidgets.MIRIP` /
  `TELL_APART`, `MiripWidget` / `TellApartWidget` on `BaseMiripWidget`).
  - **E Huruf mirip** (`widget_mirip.xml`): "Huruf mirip · <kind>" + gear, the
    group's picture, light bulb + tip, round arrow = another group. Tapping
    the picture opens the app on that group's card in the Mirip tab (scrolled
    to and played), not the kana sheet.
  - **F Bedakan** (`widget_tell_apart.xml`): the romaji big in the brand block
    with "yang mana?", "Mana yang <romaji>?" (romaji in brand color), the
    group's kana as 2-4 chips (all of the group, at most 4, answer among them:
    `MiripPick.question`). A pick: right = green chip + check "Benar!", wrong
    = red x and "Hampir! ね = ne" (status colors, like Kuis); the block then
    shows the right kana's drawing with its difference, plus tip and
    "Berikutnya ->". Footer "Hari ini: X benar dari Y" (same `WidgetState`
    score as Kuis). The block opens the group in the Mirip tab too.
- Pool per widget instance: scripts only (Hiragana / Katakana / both; the
  Dasar group stands for a script, `HomeWidgetKind.scripts`), setup screen
  says "N kelompok huruf mirip". The pool file gets `"mirip":[{id, s, kind,
  tip, kana:[{k, r}]}]` (texts in the app language); Kotlin `MiripEntry`
  parses, `MiripPick` picks (never the same group twice in a row).
- Pictures: RemoteViews can't draw strokes, so `MiripWidgetArt`
  (`lib/home_widgets/mirip_widget_art.dart`) draws EVERY group of both
  scripts ahead into `<filesDir>/widgets/mirip/<light|dark>/`: `<id>.png`
  (E, the group on one line, 300x84 dp at 3x) and `<id>_<n>.png` (F, one
  kana, 120 dp at 3x): 172 PNGs, about a second on office-pdc. Redrawn when
  `mirip/key` (`v<version>|<lang>`) differs: the setup screen (button says
  "Menyiapkan gambar…"), "Tambah ke beranda" and `WidgetLanguageSync` (at
  start and on a language change, only when an E/F widget exists, then
  refresh). Kotlin `MiripArt` loads both themes and sets them with
  `RemoteViews.setIcon(light, dark)` on 12+ (follows a dark-mode switch
  without a redraw), the current theme before; bitmaps are recycled after
  `updateAppWidget`. Missing pictures: the kana as text.
- The picker preview of E is `res/drawable(-night)-nodpi/widget_mirip_sample.png`
  = the tool's `art_id/mirip/<light|dark>/h10.png` (の め ぬ); re-copy it when
  the picture style changes.
- Links: `WidgetIntents.openMirip` adds extra `jf_mirip=<group id>`;
  `KanaLink.mirip` -> `miripFocus` (`lib/mirip/mirip_focus.dart`) -> the
  kana page of that script switches to Mirip, `AppShell.open`s itself, and
  `MiripTab(focus:)` scrolls to the card and plays it.
- Tests: `test/mirip_lock_widgets_test.dart` (pool, style + render key,
  every card lays out, settings counts, pool files, all pictures + key,
  setup screen, link -> card plays), Kotlin `MiripPickTest`.

## Home-screen widgets (Android only)

- Six native widgets (E and F: see "Widgets E/F" above). A-D:
  (`android/.../widget/`, Kotlin `AppWidgetProvider` +
  RemoteViews XML in `res/layout/widget_*.xml`, no Flutter engine in the
  background), after the approved mockup (San: "I like all"):
  - **A Kana** 2x2 (`KanaWidget`): script label, shuffle (next kana), the kana
    big, the "Lihat bacaan" pill shows the romaji in brand color (per widget;
    tap the romaji to hide it again). Tap the kana: its sheet, Cara menulis.
  - **B Kata** 4x2 (`WordWidget`): the kana in a brand-subtle block, "Contoh
    kata" with the word, its romaji and meaning (`assets/kana_words.json`, in
    the app language). Tulis (outline) opens the sheet on Coba tulis, Lagi
    (the one solid button) = next kana.
  - **C Kuis** 4x2 (`QuizWidget`): "Bacanya apa?" and three romaji (the right
    one + two other readings from the widget's pool, from the full table when
    the pool is smaller). Right pick: green chip with a check, "Benar!"; wrong:
    red x on the pick, the right one green, "Hampir! ね = ne"; the third fades;
    then "Kana berikutnya ->". Footer "Hari ini: X benar dari Y" per widget,
    from local midnight (`WidgetState.dayKey`).
  - **D Pasangan** 4x1 strip / 2x2 square (`PairWidget`): hiragana | katakana
    | romaji, arrow = next. Android 12+ picks the layout from a size map
    (square from 100dp high); older Androids redraw on resize.
- Look: San UI Kit colors from `lib/theme.dart` copied into `res/values/colors.xml`
  (`widget_*`) and `values-night/` for dark. **Widgets follow the PHONE's dark
  mode**, not the app's Tema switch. Surface white / #18181b at 94%, corners
  `system_app_widget_background_radius` on 12+ (22dp before). Icons: Lucide
  SVGs as vector drawables (`ic_lucide_*`, white strokes tinted in the layout).
  Kana are TextViews with the system font (autoSize).
- **Each widget has its own kana pool** (San's pick): the setup screen (tick
  boxes Hiragana/Katakana x Dasar/Dakuten/Gabungan, `KanaGroupsPicker` shared
  with the lock card; Pasangan: tables only; at least one; Hiragana Dasar
  first) opens when the widget is added from the launcher
  (`android:configure`), from its long-press settings (`reconfigurable`,
  12+) and from the GEAR on every widget (`w_settings`,
  `WidgetIntents.settings`): Oppo ColorOS has no long-press settings, so the
  gear is the way there; keep it on every layout. It is `WidgetConfigActivity`, a FlutterActivity on the route
  `/widget-config?id=&kind=` (`main.dart` -> `WidgetConfigApp`), so it uses the
  app's theme and ARB texts. Back/close = cancel (the launcher drops a new
  widget).
- Data: Flutter is the single source. It writes `<filesDir>/widgets/<id>.json`
  (`widget_pool_file.dart`: kind, lang, groups, labels from the ARB files with
  `{kana}`-style placeholders, every romaji of the tables, and per kana
  k/r/s/o/w/wr/m). Kotlin (`WidgetPool.kt`) only reads it and picks
  (`KanaPick`: uniform, never the same kana twice in a row). A widget without
  a file uses Hiragana Dasar and the `widget_*` Android strings; those strings
  are copies of ARB texts, `test/widget_strings_test.dart` keeps them equal.
  State per widget id (kana, revealed, quiz, score) is in the `kana_widgets`
  prefs; `onDeleted` removes file and state.
- Language: `WidgetLanguageSync` (around the home) rewrites every file whose
  `lang` differs from the app's and redraws those widgets (also at start, for
  a phone-language change while the app was closed).
- When they change: tap next/Lagi/arrow; every screen-off while the
  lock-screen kana service runs (its receiver calls `KanaWidgets.advanceAll`:
  new kana, romaji hidden, new quiz question); `updatePeriodMillis` 30 min as
  the fallback.
- Pengaturan > "Widget di beranda" (`WidgetsCard`): the four widgets with a sample,
  size, description, "Terpasang: N" (counted again on resume) and "Tambah ke
  beranda" -> the same setup screen -> `requestPinAppWidget`. Pinned widgets
  get no configure screen, so Flutter writes `widgets/pending/<kind>_<t>.json`
  first and `WidgetPinReceiver` (the pin callback) renames it to `<id>.json`.
  No pin support: a sheet with the steps by hand.
- Widget taps open MainActivity with extras `jf_kana/jf_romaji/jf_katakana/jf_tab`
  (no data URI: Flutter would read it as a route). Cold start: Dart asks
  `initialLink`; running: `onNewIntent` -> `openKana` on the channel.
  `KanaLinkListener` closes open sheets and opens the kana sheet on that tab.
- Channel `com.wargasipil.japanese_flow/widgets`: folder, refresh, counts, pin,
  initialLink, configDone, configCancel; Kotlin -> Dart: openKana. Previews:
  `?shot=widgets` (the Pengaturan > Widget di beranda card) and `?shot=widget-config&kind=pair`.
- Tests: `test/home_widgets_test.dart` (pool files, setup screen, Akun card +
  pinning, deep links, language rewrite), Kotlin `widget/*Test.kt` (file
  parsing + fallback, picks, quiz choices, daily score, state per id). The
  RemoteViews layouts can only be seen on a phone (no emulator on office-pdc).

## Release (Google Play)

- Version: `pubspec.yaml` `version: name+code`; raise the code (`+N`) for EVERY
  upload to Play (Play refuses a code it has seen).
- Upload key: `~/.japanese_flow/key.properties` + `upload-keystore.jks`
  (PKCS12, alias `upload`), OUTSIDE the repo; `JF_KEY_PROPERTIES` can point
  elsewhere. `android/app/build.gradle.kts` signs release with it and falls
  back to the debug key with a Gradle warning when the file is missing (fine
  for a local install, refused by Play). Never commit key files (`.gitignore`).
  Play App Signing holds the real app-signing key.
- Build: `flutter build appbundle --release` (upload this) and `flutter build
  apk --release` (side-load). R8 on (Flutter default), native symbols in the
  bundle (`ndk.debugSymbolLevel = "SYMBOL_TABLE"`), `mapping.txt` in
  `build/app/outputs/mapping/release/` for Play's deobfuscation.
- Permissions stay Play-safe: no `INTERNET` (the Data safety form says no
  data collected), no `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` (the lock guide
  opens the battery settings list instead). Adding either means updating the
  Play declarations first. `LockKanaService` (specialUse) has a Play
  foreground-service declaration: keep it doing only the lock-screen card.
- Example words (`assets/kana_words.json`) feed the IARC rating answers (no
  alcohol, tobacco or drugs).

- Privacy policy: `docs/privacy.html` (GitHub Pages from /docs on main:
  https://wargasipil.github.io/japanese_flow/privacy.html, the Play listing link).
  Change it before shipping anything that collects data or uses the network.

## N5 Flashcard (Kosakata)

- Menu group **Kosakata** > **N5 Flashcard** (page id `n5`, Lucide `layers`,
  "Baru" tag until the first session: `N5Settings.seen`), after the approved
  mockups jf_n5_flashcard_1 and jf_n5_write_1 (San's picks). Code in
  `lib/n5/`; `N5Controller` (kept by `AppHome`) holds the deck, the progress
  and the page choices; `N5Services` (store, voice, clock, random) is
  injectable through `MainApp(n5Services:)` for tests and tools.
- Deck = N5 **vocabulary only** (`assets/n5/deck.json`, 1309 words since
  1.2.0, 21 topics, every word in exactly one). Word (学校, or the kana when
  JMdict says "usually written in kana"), kana, romaji (Hepburn with
  macrons: gakkō, ōkii; ei/ii stay: sensei), topic, English and Indonesian
  meaning, and (1122 cards) an example sentence with its Indonesian
  translation, plus other readings ("juga: し"). The meaning follows the
  app language (a card without English would show the Indonesian; N5 has
  none).
- **1.2.0 = our 690 + the JTC N5 list** (San's "a", "don't remove our
  wordlist"): see "Levels (N5, N4, N3)" below.
- Page: progress "48 / 1309 hafal" (last answer Hafal; the level's total) +
  "N kartu Belum
  menunggu hari ini" (Belum cards + Hafal cards due), then three choices
  kept in shared_preferences (`n5_*` keys): **Tulisan di depan** Kana
  (default) / Kanji, **Arah** Jepang -> Arti (default) / Arti -> Jepang,
  the **Urutan** row (see "Urutan" below), and the topic chips (Semua + the
  level's topics in the deck's order, "+ N lagi" folds all but the first 6). Mulai belajar is the one solid button, in a
  fixed footer with a top border; the page above scrolls (24 dp under the
  last chip row, so every chip is reachable).
- Study (`N5StudyPage`, a pushed route): the front flips on any tap
  (or Balik kartu). The back: KANJI line (kanji letters tappable), KANA ·
  ROMAJI line (every kana tappable, >= 44 dp targets, dotted underline;
  ー ～ 、 are not letters; a long phrase wraps, untappable kana are only
  as wide as the letter), "juga: …" (other readings), "Ketuk huruf untuk
  cara menulis", ARTI, then CONTOH (`N5Example`, 1.2.0): the example
  sentence (wraps; ①② parts on their own lines) with a small speaker that
  reads it, and below it, muted, the Indonesian translation in Indonesian
  mode only (English mode: the sentence only; the JTC lists have no
  English). A kana-only
  word shows "Biasa ditulis kana" and kana in both Tulisan modes. Belum /
  Hafal (solid) with "Belum: muncul lagi di sesi ini · Hafal: muncul lagi
  dalam N hari". The speaker reads the kana with the phone's ja-JP TTS
  (`flutter_tts`, offline); no Japanese voice -> `N5VoiceSheet` with the
  steps to install one. In Arti -> Jepang the front has no speaker.
- Spaced repetition (`n5_progress.dart`, pure Dart): Hafal -> next review
  after 1, 3, 7, 14, 30, 60 days (one step per Hafal in a row), Belum ->
  step 0 and it waits today; Belum in a session puts the card back 3 cards
  later. Session = up to 20: due reviews (oldest first), then Belum cards,
  then new words; the Urutan choice decides how new words are picked and
  whether the session is shuffled (below). Days are local
  midnights (`n5Day`). Saved as one JSON file per level, `n5_progress.json`
  (N4: `n4_progress.json`...) in the
  app documents dir (`path_provider`), written to `.tmp` and renamed
  (atomic); keys are `word|kana`, so the deck order may change.
- Writing sheet (`showLetterSheet`, `N5LetterSheet`): the kana sheet's
  StrokePlayer / TracePad for one letter + `N5LetterRow` (the word's kanji
  then kana, each once) to jump between letters. Tabs (`N5LetterTab`):
  Cara menulis | Coba tulis | **Mirip** (1.4.1) with a count chip of the
  other letters shown (none at 0). The Mirip tab (`N5LetterMirip`) shows
  `miripSheetEntries(letter)` (`lib/mirip/mirip_sheet.dart`, built once
  per letter): a kanji's groups from `miripKanji`; a kana's groups from
  its script's Mirip tab plus its dakuten/handakuten column (ば / ぱ), its
  big/small pair (や / ゃ) and its other-script look-alike (か / カ). Cards
  are `MiripCard`s with `current` (the letter on a brand-subtle block,
  "ini" under it), `caption` (kanji reading + meaning) and `onKana`: a tap
  on another letter opens ITS sheet on top (`word: null`: no letter row,
  header "<n> goresan"), a tap on the card or the letter itself plays it.
  No look-alike: "Tidak ada huruf yang mirip dengan 学 di daftar kami." Kanji header: "Kanji",
  "<n> goresan · dari 学校" (no meanings/readings: that is a later kanji
  deck). Strokes: `CharStrokes` merges `assets/kana_strokes.json` with
  every shipped level's `assets/<level>/strokes.json` (KanjiVG, CC BY-SA
  3.0; N5: 611 deck kanji + 々 + the small kana っゃゅょぁぃぅぇぉ and
  katakana; a harder level's file has only the letters no easier level
  has).
- Data (1.1, our 690): `python3 tool/n5/build_n5.py base` (sources in its docstring:
  Tanos N5 via github.com/stephenmk/yomitan-jlpt-vocab `original_data/n5.csv`
  with JMdict ids, since tanos.co.uk no longer resolves; old official 4級
  list from thbz.org; JMdict_e.gz; kanjivg-<date>.xml.gz; downloaded to
  `~/jfn5_data`) -> `tool/n5/n5_base.json` + `tool/n5/n5_crosscheck.md`
  (what was dropped, added from 4級, respelled, shown in kana). Topic hints,
  short English and the Indonesian meanings of our 690 live in
  `tool/n5/n5_meanings.tsv` (word, kana, topic, en, id, note; edit there).
  1.2.0: `python3 tool/n5/merge_n5.py` -> `tool/n5/n5_words.tsv` (every
  card) + `tool/n5/n5_merge_report.md`, then `python3 tool/n5/build_n5.py
  deck --level n5` -> `assets/n5/deck.json` + `assets/n5/strokes.json`
  (fails on a duplicate, a missing field, topic or stroke). See "Levels".
  Credits in Tentang: KanjiVG, Tanos (CC BY), Japan Tech Career (word lists
  N5-N3, japantechcareer.com), JMdict/EDRDG (CC BY-SA 4.0).
- Tests: `test/n5_deck_test.dart` (no duplicates, every field, our 690 kept
  exactly, examples split right, "juga", 21 topics + counts add up, strokes
  for every letter except ー ～ 、, romaji), `test/jlpt_levels_test.dart`
  (level assets and files, 1.1 progress counts on the merged deck, an old
  topic name is Semua, per-level progress/topic/"Baru" isolation with a
  small N4 deck), `test/n5_progress_test.dart`
  (intervals, reset, due counting over days, sessions, requeue, settings
  defaults + persistence), `test/letter_mirip_test.dart` (kanji data: strokes, marks, kinds, tips,
  readings; sheet entries; the Mirip tab for シ / 末 / 学, count, tap to
  play, another letter's sheet, English), `test/n5_page_test.dart` (menu, page, flip,
  Belum/Hafal, Tulisan/Arah, kana-only, letter + kanji sheets, voice sheet,
  language switch, example in id/en + its speaker, "juga", end of a
  session; `openN5(progress:)` seeds saved progress).
- Look: `flutter test tool/render_n5_test.dart --dart-define=OUT=<dir>`
  renders every screen (menu, deck, all topics, deck scrolled to the end, fronts, backs with
  examples (`n5_back`, `_juga`, `_phrase`, `_long`), reverse, sheets, voice,
  done) light/dark x id/en at 390 x 844 with Noto Sans CJK
  (`--dart-define=JTL5_ONLY=true`: only menu, deck, topics and backs). Flutter test
  draws text without a font family as boxes: the tool names the app bar
  font, and `StrokePlayer` passes the page font to the stroke numbers.
- Android: `<queries>` has the `TTS_SERVICE` intent (Android 11+ package
  visibility for flutter_tts). No new permission (no INTERNET).
- Not in this release (San): N5 lock-screen style, N5 widget, kanji deck,
  grammar.
- **Atur ulang progres** (1.1.1, mockup jf_n5_reset_1, San's "a"): a muted
  Lucide `ellipsis` button (40 dp) at the top right of the progress card
  (`N5ProgressMenu`, laid over the card's padding so the card keeps its
  height) opens a menu with one item, "Atur ulang progres…" in the theme's
  `error` color with `rotateCcw`. It opens `N5ResetDialog`
  (`showN5ResetDialog`): the text that only the chosen cards go back to
  Belum, radio options "Topik ini: <topic>" (default, only when a topic
  chip is chosen) and "Semua kartu", each "<n> kartu · <h> hafal"; Batal and
  a red filled "Atur ulang" (`error`/`onError`). Then
  `N5Controller.resetProgress(topic|null)`: `N5Progress.reset(words)` /
  `resetAll()` (all also drops keys of words no longer in the deck) on the
  one progress object every page and open session writes through, saved
  through the same queued atomic store write as the answers, so an open
  session can't bring old state back. Tulisan/Arah/Urutan/topic, the lock
  screen and widgets stay. The card updates at once and `n5ResetSnackBar`
  says "Progres <topic|semua kartu> diatur ulang (<n> kartu)" (floating
  above the footer). Tests: `test/n5_reset_test.dart`; renders
  `n5_reset_menu|dialog_all|dialog_topic|done_*` in `tool/render_n5_test.dart`.
- **Resume per level** (1.4.1, mockup jf_resume_1, San: "each N5 N4 and N3
  save last"): each level keeps its unfinished session in its own progress
  file (`N5Progress.savedSession` -> key `session`: topic, order, the queue
  of word keys with the current card first, answered, known, notYet; old
  versions ignore it), written with the answer in the same queued atomic
  save. `N5Controller.openSession` is restored on load unless finished,
  empty, or built for another topic/Urutan; words gone from the deck are
  dropped silently (`N5Session.fromJson`, `N5Deck.byKey`). The deck footer
  (`N5DeckFooter`) then shows the muted "Sesi belum selesai: kartu 7 dari 20
  · <current word as its front asks it>", the solid "Lanjutkan · 7/20"
  (key `n5-start`; opens the exact card, front side) and the link "Mulai
  sesi baru" (`dropSession` + a new set). Back keeps it; the last answer,
  a topic or Urutan change (Urutan is shared: every level's), and Atur
  ulang (topic or all) clear it. Answers are saved once per answer as
  before (`answer(word, known:, session:)` moves the session too). Tests:
  `test/n5_resume_test.dart`; renders `jfn8_deck_resume_n5|n3`,
  `jfn8_deck_no_session_n4`.
- **Urutan** (1.1.2, mockup jf_n5_order_1, San's "B"): a row at the bottom
  of the Kartu card (`N5OrderRow`: line above, "Urutan" left, the current
  choice right in `primary` with its Lucide icon + `chevronRight`) opens
  `showN5OrderSheet` ("Urutan kartu" / "Berlaku untuk sesi berikutnya."):
  three radio cards (`N5OrderOption`), a tap saves and closes. `N5Order`
  (stored names in `n5_order`, never rename them):
  - `shuffle` **Acak semua** (default when unset, badge "Bawaan"): due +
    Belum + random new words, the whole session shuffled.
  - `reviewsFirst` **Ulangan dulu, kata baru acak**: due (oldest first) and
    Belum cards in that order, then random new words.
  - `notYetFirst` **Urutan daftar**: the same reviews, then new words in
    list (kana) order. This was "Belum dulu" (the old default) before
    1.1.2, so phones that saved it keep list order.
  Labels/hints/icons: `n5_order_texts.dart` (`n5OrderChoices` = the sheet's
  order). Tests: `test/n5_order_test.dart` (default, old values, stored
  names, each order's session with a seeded Random, row + sheet id/en);
  `openN5` in `test/n5_page_test.dart` sets Urutan daftar so sessions are
  predictable (`order: null` = unset). Renders `n5_order_row|sheet|
  sheet_list_*` in `tool/render_n5_test.dart`. The hint's "(あ, い, う…)"
  has no-break spaces so it stays on one line.

## Levels (N5, N4, N3)

San's plan (2026-12-27): JLPT N5, N4 and N3 flashcards from the Japan Tech
Career (JTC) dictionaries he committed in `tool/n5/sources/`
(`n5|n4|n3_dictionary.json`: `{level, themes, words[{order, id, theme,
kana, kanji, romaji, meaning_id, example}]}`). Built in three cards: JTL5
(N5 merge + this infrastructure, 1.2.0+6), JTL4 (N4, 1.3.0+7), JTL3 (N3,
1.4.0+8). Each level commits locally; San pushes after N3.

- **One page widget for every level**: `JlptLevel` (`lib/n5/jlpt_level.dart`:
  n5, n4, n3; `shipped` = the levels in the menu, add a level there when its
  deck is built) gives the deck asset `assets/<level>/deck.json`, the
  strokes file `assets/<level>/strokes.json`, the progress file
  `<level>_progress.json` and the menu label. `AppHome` keeps one
  `N5Controller(level:)` per shipped level and adds one menu item each to
  Kosakata ("N5 Flashcard", "N4 Flashcard", "N3 Flashcard"; page ids
  `n5`/`n4`/`n3`, Lucide `layers`, "Baru" per level). The `N5*` classes
  are the flashcard module of all levels (the name stayed to keep the
  diff small).
- Per level: the progress file (`N5Services(stores:)` / `storeFor(level)`;
  N5 keeps `n5_progress.json` so 1.1 progress stays), the topic
  (`n5_topic`, `n4_topic`...; `N5Settings.topicOf/setTopic`, a saved topic
  the deck does not have is Semua), the "Baru" flag (`n5_seen`,
  `n4_seen`...), Atur ulang (topic or all of that level) and "N / total
  hafal". Shared app-wide: Tulisan, Arah, Urutan (`n5_front`,
  `n5_direction`, `n5_order`).
- Topics: `N5Topic` holds every topic id of every level (stored names,
  never rename); each deck lists its own in chip order (`topics` in the
  deck file), labels are `n5Topic<Name>` ARB keys. N4/N3 add their ids
  to the enum.
- Deck file: `{level, topics, words[{w, k, r, t, id, en?, x?, xi?, a?}]}`:
  word, kana, romaji, topic, Indonesian, English (missing = the app shows
  the Indonesian), example sentence + its Indonesian (①② parts on their
  own lines, `\n`), other readings ("juga").
- Shared JTC helpers: `tool/n5/jtc.py` (clean kana/kanji: `（する）/（な）`
  tails dropped, `（お）` kept as お, `・` alternatives -> "juga", "-"
  kanji = none, ～ mirrored into the kanji; `split_example` = the
  translation starts at the first bracket followed by Latin text;
  `clean_meaning` = lower-case except proper nouns (`PROPER`), half-width
  brackets; `JMdict` index + `english()` = the first sense's 1-3 glosses).
  Romaji are always generated from the kana (`romaji.py`; phrases spelled
  in `merge_n5.py` `ROMAJI`, particle は = wa).

### N5 merge (1.2.0, `tool/n5/merge_n5.py`)

- Our 690 stay EXACTLY (word, kana, romaji, en, id: the progress keys
  `word|kana`); a JTC row with the same kana + kanji (488) or the same
  kana in another spelling (17, checked by hand, listed in
  `tool/n5/n5_merge_report.md`) only adds its example and its other
  readings. Same kana but another word (れい 例/零, かみ 髪/紙, とまる
  泊/止, おく 億/置, かえる 変/帰) = new cards (`NOT_SAME`). JTC's own
  duplicates (22) are dropped (a different meaning of a new word is
  joined with "; "). 619 new words: JTC's Indonesian (tidied), romaji from
  the kana, English from JMdict, or by hand (`EN`, 154: phrases,
  counters, and where JMdict's first entry is another word, タイ "tie").
  JTC typos fixed in `SPELL`/`EX_FIX`/`XI_FIX` (作動 -> 茶道, 十に -> 十二,
  missing translations). Result 1309 cards, 1122 with an example, 0
  without English, 611 kanji with strokes (was 418).
- **21 N5 topics** (ids): ungkapan Salam & ungkapan, orang Perkenalan &
  orang, keluarga, tubuh Tubuh & kesehatan, makanan Makanan & minuman,
  rumah, tempat Kota & tempat, perjalanan Perjalanan & arah, belanja
  Belanja & uang (gifts, post, bank too), sekolah Sekolah & belajar,
  pekerjaan, hobi Hobi & liburan, pakaian, alam Cuaca & alam, waktu Waktu &
  tanggal, angka, benda, kataKerja, kataSifat, kataTunjuk Kata tunjuk &
  tanya, keterangan Kata keterangan & lainnya. Rule (San): a word that
  clearly belongs to a situation goes there (薬 -> tubuh, 着る -> pakaian,
  駅 and directions -> perjalanan), otherwise its word type (大きい ->
  kataSifat). Ours start from their 1.1 topic (`OLD_TOPIC`: kegiatan ->
  hobi, lainnya -> keterangan), JTC words from their JTC theme
  (`THEME_TOPIC`) unless JMdict's word type says verb/adjective/adverb/
  pronoun/expression; counters by their counter (時/分/日 -> waktu, 個/台/
  人/歳/階 -> angka); hand choices in `_TOPIC_LISTS`. 1.1's topic ids
  kegiatan and lainnya are gone (a saved one = Semua).

### N4 (1.3.0, `tool/n5/jtc_level.py --level n4`)

- **JTC data only** (San: "N4 and N3 decks = JTC data only, deduplicated"):
  `tool/n5/jtc_level.py` builds any JTC-only level from
  `tool/n5/sources/<level>_dictionary.json` and the level's settings file
  `tool/n5/<level>_config.py` (topics, theme mapping, hand moves, JTC
  fixes, hand English, phrase romaji) -> `tool/n5/<level>_words.tsv` +
  `<level>_report.md`; then `build_n5.py deck --level <level>` (its
  `level_topics` reads `<level>_config.TOPICS`). N3 adds
  `n3_config.py` and runs the same two commands (see "N3" below).
- Rules (same as the N5 merge): `jtc.clean_entry`, a trailing する/な
  dropped when JMdict knows the short word (訪問する -> 訪問; `KEEP_FORM`
  keeps 大きな/小さな), romaji generated from the kana (`ROMAJI` for
  phrases, particles を = o, は = wa), English = `EN` by hand or JMdict's
  first sense (lookup kanji + kana, then a JMdict spelling holding the JTC
  spelling's kanji: せんたく機 -> 洗濯機, then the kana), shown in kana when
  JMdict says "usually written in kana". JTC's own repeats (whole themes
  are listed twice) are one card; a different meaning is joined with "; ".
- Examples: about a third of the N4 list uses a second format, the
  sentence with readings in brackets (相手(あいて)) + a line break + the
  translation: `example_of` turns it into the N5 format and drops the
  readings (the card shows the sentence like the N5 ones).
- JTC fixes (`FIX` by row order): 名詞 -> 名刺 (kartu nama), 味か薄い ->
  味が薄い, お茶入れる -> お茶を入れる, しめ切 -> 締め切り, るす留守 -> 留守,
  知らせ (not しらせる), 離婚します -> 離婚, 110番 (kana ひゃくとおばん),
  しっかりとする/はっきりとする -> しっかり/はっきり, じゃま (no "juga: する");
  `ID_FIX`: 人口 "jumlah penduduk" (JTC had "pintu masuk").
- Result: 1076 JTC rows -> **913 cards** (163 repeats dropped), 910 with an
  example (国際結婚, 国際電話, 日本中 have none), 0 without English (69
  written by hand: phrases, and where JMdict's first entry is another word:
  おじ "grandfather", やかん "night", はる "spring"), 225 also in the N5
  deck (JTC lists them for N4 too; kept, N4 has its own progress). Strokes:
  `assets/n4/strokes.json` = 238 kanji no easier level has.
- **23 N4 topics** in chip order (JTC theme -> topic): keluarga (Keluarga),
  hubungan Orang & hubungan (Pacaran/Hubungan + people words: 先輩, 大人,
  女性...), perasaan Perasaan, komunikasi Komunikasi & janji (Komunikasi +
  Janji), tubuh (Badan + Penyakit), makanan (Masakan＆Makanan), rumah
  (Rumah + Ruangan), harian Kegiatan sehari-hari (Dari waktu pagi hingga
  malam), tempat (Tempat), kendaraan Kendaraan & lalu lintas (Kendaraan +
  Mengemudi), wisata Wisata & liburan (Wisata), belanja (Berbelanja),
  sekolah (Sekolah + Kampus + Belajar), pekerjaan (Pekerjaan), olahraga
  Hobi & olahraga (Hobi + Olahraga), pakaian (Fashion), alam (Cuaca +
  Alam), dunia Dunia & berita (Dunia + Berita), masalah Masalah & kejadian
  (Masalah), waktu (Waktu), then the word types kataKerja, kataSifat,
  keterangan (Adverbia + Konjugasi; Penampilan/Tampilan goes by word
  type). Shared ids keep their N5 label. Words that don't belong to their
  theme's situation (立つ in Rumah, 食べる in Penyakit, 赤ちゃん in Mengemudi)
  move by hand (`MOVE`) to another situation or their word type.
- App: `JlptLevel.shipped` gained n4, menu item "N4 Flashcard" (page id
  `n4`), progress `n4_progress.json`, topic `n4_topic`, "Baru" `n4_seen`.
  Tests: `test/n4_deck_test.dart` (deck integrity, topics, fixes, examples,
  strokes), `test/n4_page_test.dart` (menu -> N4 with its count, an N4
  session with the example in id/en and its own progress, an N4-only
  kanji's sheet). Renders: `flutter test tool/render_n5_test.dart
  --dart-define=OUT=<dir> --dart-define=JTL4_ONLY=true` (n4_deck,
  n4_deck_topics, n4_back, n4_back_parts, n4_back_juga, n4_back_long,
  n4_sheet_kanji).

### N3 (1.4.0, `tool/n5/jtc_level.py --level n3`)

- JTC data only, built like N4: `tool/n5/n3_config.py` + the same two
  commands (`jtc_level.py --level n3`, then `build_n5.py deck --level
  n3`). `example_of` also takes N3's third example format: the sentence, a
  line break, then the translation IN brackets (about half of N3).
- JTC fixes (`FIX` by row order): kana typos (れんない -> れんあい 恋愛,
  こどつみ -> こづつみ, ておくる -> みおくる 見送る, じゅっけんせい, ずうずうし,
  るすでんわ for 留守番電話, うらかえす, いっかいはらい), kana fields with kanji
  (あて名, 建つ, JR（ジェイアール）, ミーテｲング, 一人ひとり), 指しあげる ->
  差し上げる, 見方する -> 味方する (kept with する, `KEEP_FORM`), and the
  ～とする / ～な forms -> the word (うとうと, すっきり, にっこり, 生き生き,
  ぼんやり, たっぷり, しっかり, だんだん, けち, カウンセリング). `ID_FIX`: 明日
  "besok", full-width 、 in meanings, °C. `EX_FIX`: sentence typos
  (起こる -> 怒る, 降られて -> 振られて, 名詞 -> 名刺, 彼女の卒業して, 根は);
  `XI_FIX`: 18 sentences of the Komunikasi theme that JTC left without a
  translation (Indonesian written by us).
- Result: 1439 JTC rows -> **1377 cards** (62 repeats dropped), every card
  with an example and its Indonesian, 0 without English (68 written by
  hand: phrases, and where JMdict's first entry is another word: おい
  "hey" -> nephew, ほこり "pride" -> dust, かび, ほうき, あわ, もてる,
  オーバー, 上がる "to get nervous"), 51 also in the N5 deck (kept).
  Strokes: `assets/n3/strokes.json` = 308 kanji no easier level has.
- **24 N3 topics** in chip order (JTC theme -> topic). N3's themes are
  looser than N4's, so more words move by hand (`MOVE`): keluarga
  (Keluarga), hubungan Orang & hubungan (Komunikasi = love and friendship
  + Karakter = a person's profile), kepribadian **Kepribadian &
  penampilan** (new: Kepribadian + Citra Seseorang), perasaan (Perasaan +
  feelings from Kepribadian), tubuh (Tanda dan Gejala + Rumah Sakit's
  medical words + Hobi dan Tubuh's body words), makanan (Memasak + Alat
  Masak + Kebiasaan, which is eating), rumah (Rumah + Pekerjaan Rumah),
  tempat Kota & tempat (Kota + Kegiatan, which is town and post),
  kendaraan (Kereta Cepat Jepang + Bus), wisata (Wisata + Liburan),
  olahraga Hobi & olahraga (Hobi dan Tubuh + Wisata's sport words),
  belanja (Berbelanja + Uang dan Bank), sekolah (Sekolah & Belajar +
  Universitas Jepang), karier **Mencari kerja** (new: Usaha / Upaya =
  interviews, CV, internships), pekerjaan (Pekerjaan + Perusahaan),
  komputer **Komputer & internet** (new: the computer and e-mail words of
  Pekerjaan), pakaian (Fashion + Desain), alam (Cuaca + Rumah Sakit's
  nature words: 火山, 岩, 太陽), dunia (Media Massa + Masyarakat + Data),
  masalah (Peristiwa + Masalah), waktu (Waktu), then kataKerja, kataSifat,
  keterangan (adverbs and abstract nouns from every theme).
- App: `JlptLevel.shipped = [n5, n4, n3]`, menu item "N3 Flashcard" (page
  id `n3`), progress `n3_progress.json`, topic `n3_topic`, "Baru"
  `n3_seen`; new `N5Topic` ids kepribadian, karier, komputer (ARB
  `n5TopicKepribadian/Karier/Komputer`). Tests: `test/n3_deck_test.dart`,
  `test/n3_page_test.dart` (menu -> N3 with its count, a session on 曖昧
  with the example in id/en writing only N3's store and `n3_seen`, the
  N3-only kanji 曖's 17-stroke sheet). Renders: `flutter test
  tool/render_n5_test.dart --dart-define=OUT=<dir>
  --dart-define=JTL3_ONLY=true` (n5_menu, n3_deck, n3_deck_topics, n3_back,
  n3_back_karier, n3_back_juga, n3_back_long, n3_sheet_kanji).
