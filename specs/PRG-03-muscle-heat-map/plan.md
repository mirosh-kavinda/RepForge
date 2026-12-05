# PRG-03: plan

Spec: ./spec.md (must be Approved)
Status: Approved

## Approach

Nothing new is stored. Pure rules in `progress/domain/muscle_rules.dart` turn finished sets
plus each exercise's primary / secondary muscles into sets per muscle and per group, the four
heat steps, the order of the bars, the screen-reader summary and the focus tip. One provider
family reads the sets for a date window and looks up muscles through the combined catalog
(custom and deleted custom included). One `MuscleSection` widget (bars, front and back figures
drawn with a `CustomPainter`, legend) is used by the Progress card and the Weekly report.

## Files

| Path | New / changed | Purpose |
|---|---|---|
| `lib/features/progress/domain/muscle_rules.dart` | new | `MuscleGroup` (6, AC2 order), `groupOf`, `muscleSets` (AC1, edges), `groupSets`, `displaySets` (½ up), `heatStep` (AC5), `rankedGroups` (AC4), `muscleSummary` parts (AC5), `focusTip` (AC6) |
| `lib/features/progress/data/providers.dart` | changed | `muscleSetsProvider(from, to)`: finished sets in [from, to) + muscles by exercise id (AC1, AC3, AC8) |
| `lib/features/progress/presentation/muscle_section.dart` | new | heading, empty state, bars with "under 10", figures, legend, summary semantics, optional tip (AC3–AC7, NFR-06) |
| `lib/features/progress/presentation/body_figure.dart` | new | front and back figures: one shape per muscle, filled by step, outlined (AC5) |
| `lib/features/progress/presentation/progress_screen.dart` | changed | "Sets per muscle · last 7 days" card after adherence (AC3) |
| `lib/features/notifications/presentation/week_report_screen.dart` | changed | section + focus tip for the report week (AC3, AC6) |
| `lib/app/l10n/app_en.arb` | changed | group names, headings, legend, summary, tip, empty states |
| `docs/architecture.md` | changed | PRG-03 note |

## Data

- None stored. Reads `finishedSetsSince` (session `date`, the day it was started for, as volume
  and the report) and the exercise catalog / custom exercises via `exerciseCatalogProvider.byId`.

## Key decisions

- **Counting (AC1, edges).** Per set: +1 each primary muscle, +½ each secondary muscle not
  also primary. Unknown exercise (not found) or no muscles: counts nowhere. Neck belongs to no
  group but still counts for the (absent) neck shape, so it is simply not drawn.
- **Groups (AC2).** Fixed map Muscle → group in AC2 order; group sets = sum of its muscles.
  `displaySets(x)` = `(x + 0.5).floor()` style round half up, used for bars, summary and tip;
  the heat step uses the unrounded value.
- **Windows (AC3).** Progress: [today − 6, today + 1). Report: [Monday, Monday + 7).
- **Order (AC4).** Rounded sets descending, ties by AC2 order. Bar length on one scale,
  the larger of 10 and the top group; past 10 a mark taller than the bar shows 10 (amended
  2026-12-05). "under 10" text when rounded < 10.
- **Heat steps (AC5).** 0 → none, < 5 → light, < 10 → medium, ≥ 10 → full, per muscle.
  Colours from existing tokens: none `border`, light `actionTint`, medium = lerp(actionTint,
  actionFill, ½), full `actionFill`; every shape outlined in `textMuted` so shapes meet 3:1 in
  both themes whatever the fill; steps get darker / stronger in order. Legend shows the four
  swatches with their words.
- **Summary (AC5).** Figures excluded from semantics; one label: "Most trained: Back 18 sets,
  Chest 16. Not trained: Core." — top two trained groups, then untrained groups (omitted when
  none).
- **Tip (AC6).** Report only. Among groups with rounded sets > 0 and < 10, the one with the
  fewest (ties by AC2 order); add = 10 − sets. All trained ≥ 10 → the "Every trained group"
  line. Nothing trained → no tip (AC7).
- **Loading (NFR-01).** The card keeps its last value while reloading (no spinner flash); first
  load shows nothing until data arrives, like the other Progress cards.

## Packages

- None new (figures are drawn with `CustomPainter`).

## Error handling

- A failed read shows the empty state text, never a wrong number.

## Test strategy

| AC | Test file | Kind |
|---|---|---|
| AC1, AC2, AC4–AC6, edges | `test/features/progress/domain/muscle_rules_test.dart` | unit |
| AC1, AC3 window, custom / deleted | `test/features/progress/data/muscle_sets_provider_test.dart` | unit (fakes) |
| AC3–AC5, AC7, NFR-06 | `test/features/progress/presentation/muscle_section_test.dart` | widget |
| AC3 Progress card | `progress_screen_test.dart` "PRG-03 …" | widget |
| AC3, AC6, AC7 report, swipe weeks | `week_report_screen_test.dart` "PRG-03 …" | widget |
| NFR-06 contrast | `muscle_section_test.dart` "outline 3:1, steps ordered" both themes | unit |

## Risks

- Hand-drawn figure shapes are simple, like the design canvas; refining art is later work.
- Light theme `actionFill` on white is under 3:1 as a fill; the outline carries the shape and
  the legend and numbers carry the meaning, so colour is never the only signal.

## Build notes

- Heat "none" is the card surface (not `border`): in the dark theme `border` stood out more
  than the light step. With surface, each step contrasts more with the card than the one
  before, in both themes (tested); the `textMuted` outline keeps every shape at 3:1.
- The Progress card sits after the charts, before the Body card, so PRG-01's charts keep the
  top of the screen.

## Review follow-ups

- `finishedSetsSince` takes `before:`, so a report week reads only that week (NFR-01); tested in
  the Drift repository and the provider.
- Tests added: a workout in progress counts nothing; one crossing midnight counts on the day it
  was started for; bars stack under names at 200 %. Deleted custom exercises: covered by
  `combined_catalog_test` ("AC7 deleted … still by id"), the lookup this provider uses.
- Spec amended: AC7 says "no sets that count toward a group" (a neck-only week reads as empty);
  NFR-06 states the contrast as built (outlined shapes at 3:1, steps in order, words too).
- Number column has a 32 dp floor that grows; legend reads "5 to under 10" and wraps;
  figure height is `RfSize.bodyFigureMaxHeight`.

