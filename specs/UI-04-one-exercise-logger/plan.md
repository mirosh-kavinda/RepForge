# UI-04: plan

Spec: ./spec.md (Approved)
Status: Approved

## Approach

Both views are the same scroll view; in the one-exercise view the other cards are hidden but kept, so
steppers keep their values (AC7) and nothing is rebuilt differently between the two.

## Files

| Path | New / changed | Purpose |
|---|---|---|
| `lib/features/logger/domain/rest_timer.dart` | changed | `openingRow` (AC1) |
| `lib/features/logger/presentation/logger_screen.dart` | changed | view, toggle, current row (AC1, AC4–AC7) |
| `lib/features/logger/presentation/exercise_pager.dart` | new | position, Previous, Next (AC2) |
| `lib/app/l10n/app_en.arb` | changed | strings |

## Key decisions

- The scroll view is not lazy: a lazy list drops cards off screen, and their values (AC7). Workouts are
  short.
- The current exercise is a row id, so adding or removing others doesn't move it (AC5).

## Test strategy

| AC | Test file | Kind |
|---|---|---|
| 1, edges | `test/features/logger/domain/rest_timer_test.dart` | unit |
| 1–7 | `test/features/logger/presentation/one_exercise_test.dart` | widget |

## Risks

- Look and feel on a phone is not checked here.
