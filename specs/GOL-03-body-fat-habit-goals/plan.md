# GOL-03: plan

Spec: ./spec.md (Approved)
Status: Approved

## Key decisions

- Two new `GoalType`s, `bodyFat` and `habit`; type is stored as text, so no schema change.
- A habit's history is its running count, one point per day, from 0 on the day it was set to today, so
  the shared rules give progress, projection and check-ins unchanged (AC5, edge).
- `goalHistory` takes `since` for habits only, so other goals still share one history per lift (AC4).
- `goalValue` takes the goal type and formats kg or lb, % or a whole number (AC5).
- The type choice is wrapping chips: four words don't fit one row at 200 % (NFR-06).

## Files

`goal.dart`, `goal_rules.dart`, goals `providers.dart`, `goal_text.dart`, `goal_form_screen.dart`,
`goals_screen.dart`, `goal_check_ins_screen.dart`, session repository (`finishedSince`),
`export_files.dart`, `app_en.arb`.

## Verification

Manual, by the owner (2026-11-30): no automated tests are written for this slice.

## Risks

- As body-weight goals already do, a body-fat goal and its check-ins are backed up even when body
  backup is off. Decide for both together.
- An older app version can't read the new types.
