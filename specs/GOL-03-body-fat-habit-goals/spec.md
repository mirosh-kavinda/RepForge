# GOL-03: Body-fat and habit goals

Status: Approved (decision by the owner, 2026-11-30: Body Snapshot estimate; completed workouts)
Phase: P3 · Priority: v1.1 · Screens: 07, 19

## Why

Not every goal is a lift or a weight on the scale.

## Acceptance criteria

- **AC1** — Given New goal, then I choose Strength, Body weight, Body fat or Workouts done.
- **AC2** — Given Body fat, then the current value is the latest snapshot's body fat as Progress charts
  it (the estimate, else the scale reading), in %, one decimal. With none it says what is needed.
- **AC3** — Given a body-fat target, then it can be above or below the current value and is under 100 %.
- **AC4** — Given Workouts done, then the target is a whole number of workouts; it starts at 0 and counts
  each workout finished after the goal was set.
- **AC5** — Given either, then progress, projection, pace, deadline, pin, check-ins, drift, achieved and
  the Home card work as for other goals, in their own unit.
- **AC6** — Given an export, then kilogram columns are empty for these goals and their check-ins, and
  start_value, target_value and value columns hold the number.

## Edge cases

- Workouts done before the goal was set don't count; a workout in progress counts once finished.
- No workouts for a while: the projection moves later.
- Changing the type in the form clears the target.

## Constraints

- NFR-02. NFR-04: never in analytics. NFR-06. Formulas only from `lib/core/metrics`.

## Non-goals

- Weekly targets, planned-day adherence as a goal, per-workout-type habits.
