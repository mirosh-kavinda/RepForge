# UI-01: plan

Spec: ./spec.md
Status: Approved

## Approach

Export the canvas art to SVGs and recolour with a `ColorMapper`. Compose Home from small widgets
over existing providers; no new tables or queries.

## Files

| Path | New / changed | Purpose |
|---|---|---|
| `assets/illustrations/*.svg` | new | 15 poses, heroes, logo, trophy, body outline (AC1) |
| `lib/app/widgets/rf_art.dart` | new | `RfArt`, `RfPose`, token mapper (AC1) |
| `lib/features/library/{domain/pose,presentation/pose_art}.dart` | new | exercise → pose (AC2) |
| `lib/features/schedule/domain/calendar.dart` | changed | `buildDays`, shared by month and strip (AC4) |
| `lib/features/home/presentation/*` | new | header, strip, plan, stats, rest tips (AC3–AC7) |
| `lib/features/logger/{domain,data}` | changed | `prCount`, `watchFinishedVersion` (AC5, AC6) |
| `rf_button`, `rf_theme`, `rf_scales`, `set_row` | changed | shared fixes (AC9–AC11) |
| `lib/core/clock.dart` | changed | `HourOfDay` (AC3) |
| `today_card`, `home_screen`, `welcome_screen`, `sign_in_screen` | changed | AC3–AC8 |

## Key decisions

- SVG colours are the dark token values, used as keys. `#0E0F13` stands for `onSolid`, because dark
  `bg` and `onSolid` share a value (AC1).
- The strip uses the calendar's day rules, so it can't disagree with Schedule (AC4).
- Targets come from LOG-02 `targets()`; done / planned from NTF-01's weekly report (AC5, AC6).
- The heading keeps SCH-02's "Day n of m · name"; the canvas splits it over two lines.

## Packages

- flutter_svg — named by docs/design.md.

## Test strategy

| AC | Test file | Kind |
|---|---|---|
| 1 | `test/app/widgets/rf_art_test.dart` | unit, widget |
| 2 | `test/features/library/domain/pose_test.dart` | unit |
| 3–8 | `test/features/home/presentation/home_screen_test.dart` | widget |
| 9 | `test/app/widgets/rf_button_test.dart` | widget |
| 10 | `test/app/theme/rf_theme_ui01_test.dart` | unit |
| 11 | `test/features/logger/presentation/logger_screen_test.dart` | widget |
