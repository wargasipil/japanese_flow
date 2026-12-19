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
- Bottom bar (`lib/app_shell.dart`): exactly three items, current page | menu |
  account. New pages go in the menu (`pages` in `lib/main.dart`), not in the bar.

## Language

- Indonesian users first, English second. Every visible text lives in
  `lib/l10n/app_id.arb` and `app_en.arb` (Flutter `gen_l10n`; `app_en.arb` is
  the template), read with `AppLocalizations.of(context)`. No text literals in
  widgets, except language names (shown in their own language) and Japanese.
- The language follows the phone: English only when the phone prefers English
  to Indonesian, Indonesian for every other language (`resolveLocale` in
  `lib/settings.dart`). Akun has a switch: Indonesia / English / Sistem. The
  choice and the theme are kept with `shared_preferences`.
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
