# LOG-07: A workout left open asks before it goes on

Status: Approved (2026-12-05, delegated by the owner; from the screen ranking, F1)
Phase: P4 · Priority: v1.1 · Screens: 01 Home, 02 Logger

## Why

A workout left open overnight resumed as if nothing happened: the timer read 14:07:02 and Finish
would have saved a 14-hour session ([ranking](../../docs/research/2026-12-05-screen-ranking.md)).
The lifter needs to close it as it really was, or carry on, by choice.

## User stories

- As a lifter who forgot to tap Finish, I can close that workout at the time of my last set, so
  its duration and day are right.
- As a lifter who opened a workout and never logged, I can drop it and start fresh.

## Acceptance criteria

- **AC1** — Given a workout in progress whose last set, or start when it has none, was 3 hours
  ago or more, then it is "left open".
- **AC2** — Given a left-open workout, when the logger opens, then a sheet says "This workout is
  still open" with when it started (weekday, date, time) and, when it has sets, the time of the last one.
- **AC3** — Given the sheet and a workout with sets, when I choose "Finish at <time of last
  set>", then it finishes as Finish does (summary, PRs, its day marked done), but ends at the
  last set's time.
- **AC4** — Given the sheet and a workout with no sets, when I choose "Discard it", then it is
  removed as Discard does and I am back on Home.
- **AC5** — Given the sheet, when I choose "Keep going" or close it, then nothing changes and
  the sheet does not come back until the logger is opened again.
- **AC6** — Given a left-open workout, then Home says under Resume "Open since <weekday, date, time>", and it
  appears once the 3 hours pass while Home is open or on return to the app.
- **AC7** — Given no network, then all of it works; the finished workout is backed up once.
- **AC8** — Given a left-open workout and today already done, skipped or a rest day, then Home
  does not show it as the card's main "Resume workout"; it shows its own line, "<workout> from
  <weekday, date, time> is still open", and a secondary "Finish or discard" button that opens it,
  where AC2's sheet offers the choices. With today still to do, AC6 is unchanged (amended
  2026-12-05, review round 3 R1: "Done", "Resume workout" and "Undo" together, both "Push", read
  as reopening today's workout).

## Edge cases

- Left open across midnight: the workout keeps the date it was started for.
- The last set is edited later: the time of logging counts, not of editing.
- A rest timer still set: finishing or discarding from the sheet cancels it, as now.
- The phone clock went back: a last set "in the future" is not left open.

## Constraints

- NFR-06: 48 dp targets, 200 % text, the sheet's choices are buttons with labels.
- NFR-10: one write per finished workout. NFR-11: Sinhala and Tamil drafts of new text.

## Non-goals

- Ending a left-open workout on its own, or a reminder notification about it.
- Changing the 3-hour line in Settings.

## Data touched

- workout_sessions.ended_at (set from the last set's logged_at); session_sets.logged_at read.
