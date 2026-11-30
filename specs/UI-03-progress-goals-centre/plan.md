# UI-03: plan

Spec: ./spec.md
Status: Approved

## Approach

Recompose the existing widgets; no provider, repository or rule changes.

## Files

| Path (under `lib/features`) | Purpose |
|---|---|
| `progress/presentation/{progress_screen,progress_sections}.dart` | AC1, AC2 |
| `goals/presentation/goals_screen.dart` | AC3 |
| `notifications/domain/centre_groups.dart` (new) | grouping by date (AC4, edge) |
| `notifications/presentation/centre_screen.dart` | AC4, AC5 |
| `settings/presentation/backup_screen.dart` | AC6, AC7 |

## Key decisions

- Grouping is pure Dart on local dates, so it can be tested without widgets (AC4).
- The deadline line keeps its pace words, so the chip adds to it and nothing is lost (AC3).

## Test strategy

| AC | Test file | Kind |
|---|---|---|
| 1–3, 5–7 | `test/features/ui03_screens_test.dart` | widget |
| 4 | `test/features/notifications/domain/centre_groups_test.dart` + the above | unit, widget |
