# UI-10: Home and logger polish

Status: Approved (2026-12-05, delegated by the owner; from the usability review, N4, F4, F5, F8)
Phase: P4 · Priority: v1.1 · Screens: 01 Home, 02 Logger

## Why

At 200 % text Home's Start / Resume sat a full scroll down; while loading, Home's stat tiles
showed dashes at the top, then jumped; the logger showed every set as a full card, two per
screen, with a filled Finish beside a filled Log from set 0; a 0 kg set read "0 kg × 5 → 0 kg
× 6" ([review](../../docs/research/2026-12-05-usability-whole-app.md)).

## User stories

- As a lifter with large text, today's next step is on the first screen of Home.
- As a lifter mid-workout, I see the set I'm on, and the rest of the exercise at a glance.

## Acceptance criteria

- **AC1** — Given text above 130 %, then Home shows today's card before the cycle strip.
  Otherwise the order is as before.
- **AC2** — Given Home while today's plan or workouts are first loading, then the stats and goal are not
  shown yet, so nothing jumps when the plan arrives.
- **AC3** — Given an exercise in the logger, then only its first set not yet logged is open
  (steppers and Log). Each later pending set is one row: its name and target; tapping it opens
  it. Logged sets are as before.
- **AC4** — Given no set logged in the workout, then Finish is outlined, not filled; after the
  first set it is filled as before. It works the same either way.
- **AC5** — Given a set of 0 kg on an exercise that isn't bodyweight, then last time and target
  read in reps only ("5 reps → 6 reps", "Last: 5 reps"), on Home and in the logger.

## Edge cases

- Logging a set opens the next one; a set opened by hand stays open.
- All sets logged: no set is open; "Add set" works as before.
- A later set with no target shows last time, else what it will log as.
- AC5's wording is shared, so the summary and exercise detail read the same.
- Two columns on a tablet: AC1 applies too; the card and strip share the first column.

## Constraints

- NFR-06: rows ≥ 48 dp, each a button with its name and target read out. No new strings.

## Non-goals

- New set types, swipe gestures, or a different card look for logged sets.

## Data touched

- None.
