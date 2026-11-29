# UI-02: plan

Spec: ./spec.md
Status: Approved

## Approach

One `LeadingPose` widget placed in each existing row; a progress header above the logger's list.
No data or rule changes.

## Files

| Path | New / changed | Purpose |
|---|---|---|
| `lib/features/library/presentation/pose_art.dart` | changed | `LeadingPose` (AC1, edge) |
| library, picker, detail, template editor, summary | changed | poses (AC1, AC2) |
| `cycle_day_tile.dart`, onboarding `goal_card.dart` | changed | poses (AC3, AC4) |
| `lib/features/logger/presentation/workout_progress.dart` | new | time, count, bar (AC5) |
| `lib/features/logger/presentation/logger_screen.dart` | changed | AC1, AC5, AC6 |
| `summary_screen`, `week_report_screen` | changed | trophy (AC7) |
| `body_form_screen`, `profile_screen` | changed | AC8, AC9 |

## Key decisions

- Only the elapsed text has a ticking state, so a second never rebuilds the sets (NFR-01).
- Detail opens on the Navigator, not the Library tab's route, so Back returns to the workout (AC6).

## Test strategy

| AC | Test file | Kind |
|---|---|---|
| 1–9 | `test/features/ui02_screens_test.dart` | widget |
| 5 | `test/features/logger/presentation/workout_progress_test.dart` | widget |
