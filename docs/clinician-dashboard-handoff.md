# Kimia Move RTM: clinician dashboard Flutter handoff

Dec 1, 2026 · sourabh

The clinician Home dashboard is built in Flutter web and reads every value from **one token file**, `lib/theme/tokens.dart`. Live: [kimia-move-rtm.vercel.app](https://kimia-move-rtm.vercel.app) (contrast-fixed: [/contrast/](https://kimia-move-rtm.vercel.app/contrast/)). Repo: [kimea-move-take-home](https://github.com/sourabh5402/kimea-move-take-home).

## How it's organised

| Layer | Flutter home | How a widget reads it |
| --- | --- | --- |
| Colour roles | `K` const class in `lib/theme/tokens.dart` | `K.navy`, `K.g6` |
| Text styles | `kt(size, weight, color, {mono, spacing, deco})` | `kt(13.5, 600, K.g9)` |
| Menus | `kMenuStyle()` in `lib/theme/menu_style.dart` | `MenuAnchor(style: kMenuStyle())` |
| Icons | `KIcon(name, size, color)`, Iconoir SVGs in `assets/icons/` | `KIcon('bell', size: 16)` |
| Shared state | `scope`, `tableFilters`, `FakeLoad` (ValueNotifiers) | `ValueListenableBuilder` |

Fonts: Plus Jakarta Sans (UI) and Fira Code (numbers, dates, MRNs), both variable; `kt()` sets the `wght` axis directly.

## Colour

Use the role, never raw hex. Values are the contrast-fixed set.

| Token | Hex | Role |
| --- | --- | --- |
| `K.shell` | #111C38 | Top bar and sidebar background |
| `K.shell2` | #1A2748 | Active nav item, hover on navy |
| `K.shellTx` / `shellTx2` | #AEB8D2 / #95A1C0 | Nav labels / nav icons |
| `K.accent` | #B9D7F4 | Add patient button, chip borders |
| `K.field` | #F5F5F5 | Top-bar search and scope fields |
| `K.pink` | #C92A5B | Bell badge |
| `K.navy` | #1B2E5E | Primary button, selected states, links |
| `K.g0` | #FFFFFF | Sheet, cards |
| `K.g1` / `g2` / `g3` / `g4` | #FAF7F1 / #F2EDE3 / #E6DFD2 / #CFC6B5 | Hover / dividers / borders / unchecked boxes |
| `K.g5` | #687083 | Muted text: counts, notes |
| `K.g6` / `g7` / `g9` | #646B80 / #434B63 / #16203B | Secondary / strong secondary / body text |
| `K.sandTint` | #FBF8F2 | Greeting bar, modal left pane |
| `K.chipBlue` | #EAF2FC | Active filter chip, selected row |
| `K.data` / `dataLight` | #7C8DE3 / #B9D7F4 | Completed / missed (missed gets a `K.data` outline) |
| `K.peach` | #BA845C | Days elapsed bar |
| `K.ok` / `okSoft` | #276B4E / #E3F3EA | Ready to bill, CPT done |
| `K.bad` / `badSoft` | #A9412E / #FCEAE5 | At risk, urgent alerts, flag bar |
| `K.sand` / `brown` | #F6EEDF / #7A5418 | CPT in progress pill |
| `K.notEligible` | #9C9282 | Not eligible dot and segment |
| `K.ringLine` | #8A8170 | Invited ring |

Row tints (inline in `patients_table.dart`): flagged #FEF6F4, flagged hover #FCEDE9, hover #F7F3EB.

## Status and data colours

One meaning per colour across cards, pills, chips and the table.

| State | Dot / bar | Pill (bg / text) | Glyph |
| --- | --- | --- | --- |
| Ready to bill / CPT complete | `K.ok` | `okSoft` / `ok` | check-circle |
| On track / CPT in progress | `K.data` | `sand` / `brown` | progress ring |
| At risk | `K.bad` | `badSoft` / `bad` | progress ring |
| CPT not started | — | `g1` / `g6`, `g3` border | 4% ring |
| Not eligible | `K.notEligible` | `g1` / `g6`, struck through | xmark-circle |
| Billed | `K.g5` | `g1` / `g6` | page |
| Onboarding: First session / Signed in / Invited | `data` / `dataLight` + `data` outline / `ringLine` ring | — | — |

Alerts: missed session, high pain and low mood use `K.bad` (look today); poor sleep, exercise trouble and app not opened use `K.data` (watch). Adherence bars: completed `K.data`, missed `K.dataLight` with a 1.5 px `K.data` outline.

## Typography

All text goes through `kt()`; line height is 1.25.

| Role | Call |
| --- | --- |
| Section title | `kt(17, 700, K.g9, spacing: -1)` |
| Headline number | `kt(32, 560, K.g9, mono: true, spacing: -4)` |
| Patient name | `kt(14, 700, K.g9)` |
| Body / labels | `kt(13.5, 500, K.g9)` |
| Secondary | `kt(13, 500, K.g6)` |
| Table header | `kt(12, 600, K.g6)` |
| MRN, dates, counts | `kt(11.5–13, 400–600, …, mono: true)` |
| Buttons | `kt(13.5, 600, …)` |

## Spacing and layout

Design width is 1440 × 900; below a 1192 px sheet the body scrolls sideways.

| Area | Value |
| --- | --- |
| Top bar | 70 high; collapse button at x 19, logo right of it; search + scope centred on the sheet |
| Sidebar | 236 wide, 72 collapsed (200 ms ease-out); items 40 high, 14 padding |
| Sheet | white, 20 radius, margin 0 / 12 / 16 |
| Greeting bar | 50 high, 32 side padding |
| Main padding | 20 top, 32 sides, 48 bottom; 28 gap around dividers |
| Overview | Adherence flex (chart 61 : list 39, gap 36) · divider · summary 376 wide |
| Chart | 300 tall plot, 30 px axis |
| Table rows | 72 high; columns from `ColumnDef.width`, spare width to the last column |
| Modals | 560 wide, up to 480 tall; left pane 196 |

## Radii, borders, shadows

| Element | Radius | Border | Shadow |
| --- | --- | --- | --- |
| Sheet | 20 | — | — |
| Modals, legend cards | 16 / 14 | `g3` | navy 18%, blur 48, y 20 (legend: blur 32, y 12) |
| Menus | 12 | `g3` | `kMenuStyle()`, elevation 8 |
| Buttons, fields, dropdowns | 12 | `g3` (primary: none) | — |
| CPT pills | 14 (28 high) | `g3` only when not started | — |
| Filter chips | 8 (28 high) | `accent` | — |
| Chart bars | 8 (30-day: 3) | `data` 1.5 on missed | — |
| Checkboxes | 5 (radio 8) | `g4` 1.5, navy when on | — |
| Dividers | — | 1 px `g3` (sections), `g2` (rows) | — |

Modal barrier: navy at 35%.

## Components

Each lives in the file named; states are rest → hover → selected unless noted.

| Component | File | States |
| --- | --- | --- |
| Scope menu (My patients) | `main.dart` `_ScopeMenu` | field → white; selected item `chipBlue` + navy check; switching runs the page skeleton |
| Alerts bell + panel | `main.dart` `_AlertsBell` | badge = alert count; unread rows navy bar + bold; read rows greyed |
| Range dropdown | `widgets/dropdown.dart` `KDropdown` | white → `g1`; open `g4` border |
| Caseload / RTM cards | `home/summary_column.dart` | legend row hover `g1`; selected `chipBlue` box; other segments fade to 30% |
| Adherence chart | `home/adherence_section.dart` | fl\_chart stacked bars; tooltip navy "5 of 8 completed" |
| CPT pill | `home/patients_table.dart` `CptPill` | six states (see Status) |
| Active days bar | `patients_table.dart` `ActiveDays` | 130 wide; 16-day tick at x 68 |
| Patient row | `patients_table.dart` `_PatientRow` | hover tint + bordered ⋮; flagged red bar + tint |
| Filter chip | `patients_table.dart` `_FilterChip` | × fills `accent` on hover; "Clear all" when 2+ |
| Info legend | `home/column_legends.dart` `InfoLegend` | hover ⓘ opens card after 120 ms |
| Columns / Filters modal | `home/table_options_modal.dart` | category click scrolls; scroll highlights category; reset button disabled when nothing to clear |
| Skeleton | `widgets/skeleton.dart` | `Loading(when: [...])` swaps content for bones |

## Motion and loading

| What | Duration | Curve |
| --- | --- | --- |
| Hover fills | 100–120 ms | linear |
| Sidebar collapse, top-bar recentre | 200 ms | easeOutCubic |
| Chart data change | 260 ms | easeOutCubic |
| Modal scroll-to-section | 320 ms | easeOutCubic |
| Scroll to table after a card click | 350 ms | easeOutCubic |
| Skeleton cross-fade | 180 ms | default |
| Skeleton shimmer sweep | 1.3 s loop | linear |
| Fake load: filters, columns | random 350–1100 ms | — |
| Fake load: scope switch | random 500–1400 ms | — |

Hover fades always go to a transparent copy of the same colour, never `Colors.transparent` (that flashes dark). Replace `FakeLoad` with real request state when the API lands.

## Contrast

The contrast-fixed tokens are WCAG 2.2 Level AA compliant: every text pair meets 4.5:1 (SC 1.4.3, Contrast Minimum) and every meaningful non-text mark meets 3:1 (SC 1.4.11, Non-text Contrast).

| Pair | Ratio |
| --- | --- |
| `g9` on white | 16.1 |
| `g6` on white / sand / row tint | 4.9–5.3 |
| `g5` on white / sand | 4.96 / 4.64 |
| White on `pink` badge | 5.3 |
| Navy on `chipBlue` | 11.6 |
| CPT pill text on its fill | 5.0–5.9 |
| `data` bars and icons on white | 3.1 |
| `peach` / `notEligible` / `ringLine` on white | 3.2 / 3.07 / 3.85 |

`dataLight` (1.49) is never used alone: it always carries a `data` outline.
