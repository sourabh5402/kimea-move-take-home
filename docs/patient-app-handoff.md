# Kimia Move RTM: patient app Flutter handoff

Nov 30, 2026 · sourabh

The patient app uses **one small set of semantic tokens**, defined in `lib/phone/kimia_theme.dart`. Build every screen from these names; never type a raw colour or size in a widget.

## How it's organised

Tokens follow Flutter's own theming, so stock widgets style themselves:

| Layer | Flutter home | How a widget reads it |
| --- | --- | --- |
| Colour roles | `ColorScheme` + `KimiaColors` (a `ThemeExtension`) | `context.kc.textPrimary` |
| Text roles | `TextTheme`, built from `KType` | `context.kt.bodyMedium`, or `KType.body` |
| Numbers | Same role, mono font | `KType.display.num` |
| Spacing, radius, elevation, motion | Const scales | `KSpace.lg`, `KRadius.xl`, `KMotion.base` |

Apply it once: `MaterialApp(theme: kimiaPhoneTheme())`. Raw hex values live only in `phone_tokens.dart`, as the palette these roles point at.

**Fonts:** Aleo for words, Atkinson Hyperlegible Mono for numbers and critical info. Both are bundled variable fonts in `assets/fonts/`.

## Colour

24 roles in six groups, plus the pain scale. Pick by what the thing *is*, not by the colour you want.

| Group | Role | Value | Use for |
| --- | --- | --- | --- |
| Surface | `surfacePage` | `#FBF8F3` | Screen and sheet background |
|  | `surfaceCard` | `#FFFFFF` | Cards, number buttons |
|  | `surfaceHero` | `#0F4C5C` | Result hero |
|  | `surfaceHeroCalm` | `#D3EBF0` | Pain hero before a score |
|  | `surfaceInverse` | `#16203B` | Toast, scrim (at 38%) |
| Text | `textPrimary` | `#16203B` | Headings, main text |
|  | `textSecondary` | `#4A5370` | Labels |
|  | `textMuted` | `#6B7189` | Hints, captions, meta |
|  | `textOnColor` | `#FFFFFF` | Text on hero, buttons, toast |
| Border | `borderSubtle` | `#ECE5DA` | Card edges, dividers |
|  | `borderDefault` | `#E2D9CB` | Number buttons, grab handle |
|  | `borderStrong` | `#CDBFAE` | Empty checkbox |
| Action | `actionPrimary` | `#1B6E85` | Buttons, links |
|  | `actionSoft` | `#E8F0F3` | "+ Add" chip |
|  | `actionDisabled` | `#E9E3D8` | Disabled button (label `textMuted`) |
|  | `accentOnHero` | `#7FD6E3` | Donut, Edit link, toast icon |
| Streak | `streak` | `#E8833A` | Flame, day nodes |
|  | `streakText` | `#C4621F` | "Today", badge chip |
|  | `streakSoft` | `#F0AE7E` | Done trail |
|  | `streakMuted` | `#C98A5E` | Trophy, next-day node |
| Confidence | `confidence` | `#D9962B` | Ticked checkbox |
|  | `confidenceText` | `#9A6412` | Count chip text |
|  | `confidenceSoft` | `#FCEFD6` | Count chip fill |
| Feedback | `success` | `#2F7A57` | "Session complete" check |

**Pain scale** `pain[0–10]`, one colour per score; text on it via `painOn(n)` (navy for 5–7, white otherwise). Hero tint = score colour mixed 84% toward `surfacePage`.

| 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `#3C8DD0` | `#3B7DD8` | `#2F94C4` | `#22A0A0` | `#4FAE6A` | `#E2B93B` | `#EBA132` | `#E8832E` | `#DE6A2E` | `#D04E33` | `#B9352F` |

## Typography

Nine roles replace the twenty one-off styles. Add `.num` to any role to set it in the mono font.

| Role (`KType`) | `TextTheme` slot | Size / weight | Use for |
| --- | --- | --- | --- |
| `display` | `displaySmall` | 34 / 600 | Pain score, donut count (`.num`) |
| `headline` | `headlineSmall` | 26 / 700 | Screen titles |
| `title` | `titleLarge` | 21 / 700 | Sheet title |
| `titleSmall` | `titleMedium` | 17 / 600 | Score word, number buttons (`.num`) |
| `button` | `labelLarge` | 16 / 600 | Every button label |
| `bodyStrong` | `bodyLarge` | 15 / 600 | Exercise names, list rows |
| `body` | `bodyMedium` | 14 / 400 | Hints, descriptions |
| `label` | `labelMedium` | 13 / 600 | Card labels, chips, text links |
| `caption` | `labelSmall` | 12 / 500 | Meta, week labels, small chips |

Line height is 1.3 (body 1.4, display 1.1). Large roles have slight negative tracking.

## Spacing, radius, elevation, motion

| Scale | Tokens | Notes |
| --- | --- | --- |
| `KSpace` | `xs` 4 · `sm` 8 · `md` 12 · `lg` 16 · `xl` 24 · `xxl` 32 | `screen` = 24, the side margin everywhere; 16 between cards |
| `KRadius` | `sm` 6 · `md` 10 · `lg` 14 · `xl` 16 · `sheet` 24 · `pill` | chips · tags · buttons · cards and number buttons · sheet · Back home |
| `KElevation` | `raised` · `overlay` · `sheet` | Streak card · toast · bottom sheet. Everything else is flat |
| `KMotion` | `fast` 200 ms · `base` 260 ms · `slow` 400 ms, one `ease` curve | Selection · toast and expand · screen change, sheet, hero tint. All become 0 with reduced motion |

## Components

Each component is a recipe of the tokens above.

| Component | Recipe | States |
| --- | --- | --- |
| Number button 0–10 | `surfaceCard`, `borderDefault`, `KRadius.xl`, 60 tall, `titleSmall.num`. 0 is full width with a `caption` "No pain" | Selected: fill `pain[n]`, text `painOn(n)`, ring 2 pt at 2.5 pt gap |
| Primary button | `actionPrimary`, `KRadius.lg`, 56 tall, `button` in `textOnColor` | Disabled: `actionDisabled` + `textMuted`, tap shows toast |
| Back home | `actionPrimary`, `KRadius.pill`, 46 tall, `button` | Pinned to the bottom |
| Toast | `surfaceInverse`, `KRadius.lg`, `overlay`, `label` in `textOnColor` | Drops in at the top, 2.6 s, `KMotion.base` |
| Card | `surfaceCard`, `borderSubtle`, `KRadius.xl`, `KSpace.md` padding | — |
| Chip | `actionSoft` or soft role colour, `KRadius.sm`, `caption`/`label` | — |
| Confidence list | Card + rows (`bodyStrong`, `caption` meta, `confidence` check) | Shows 2 rows, then See all / Show less; empty message |
| Bottom sheet | `surfacePage`, `KRadius.sheet` top, `sheet` shadow, scrim `surfaceInverse` 38% | Done → Save changes once edited; drag or scrim closes |
| Streak card | Peach glass over the hero, `raised`, `KRadius.xl`, `streak` roles | Today's node pops on arrival |

Screens: **Pain** opens with nothing selected and Continue disabled. **Result** scrolls as one page under a fixed Back home.
