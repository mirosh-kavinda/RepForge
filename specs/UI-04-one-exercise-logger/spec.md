# UI-04: One exercise at a time in the logger

Status: Approved (decision by the owner, 2026-11-30: one at a time with Next, full list one tap away)
Phase: P3 · Priority: MVP · Screens: 02

## Why

A long workout is a long scroll. Mid-set, only the exercise being done matters.

## User stories

- As a lifter, I see only the exercise I'm doing and move on with one tap.
- As a lifter doing a superset, I can see every exercise with one tap.

## Acceptance criteria

- **AC1** — Given the logger opens, then one exercise shows: the one the rest bar says is next, else the
  first with sets left, else the last.
- **AC2** — Given an exercise, then "Exercise 2 of 5" shows with Next and Previous; Next names the exercise
  it opens. The first has no Previous, the last no Next.
- **AC3** — Given a tap on Next or Previous, then that exercise shows from its top and its name is read
  out.
- **AC4** — Given the app bar, then one tap shows every exercise as before, and one tap goes back to the
  same exercise.
- **AC5** — Given I log, edit or delete a set, then the exercise shown doesn't change by itself.
- **AC6** — Given I add an exercise, then it shows. Given I swap one, then what replaces it shows.
- **AC7** — Given values I changed but haven't logged, then they are still there after Next and Previous,
  or after a look at the full list and back.

## Edge cases

- One exercise: no Next or Previous. No exercises: only Add exercise.
- The exercise shown is no longer in the workout: the nearest one shows.
- Finish, the rest bar and progress are the same in both views.

## Constraints (NFRs that apply)

- NFR-01 a set write stays < 50 ms. NFR-02. NFR-06: 48 dp, 200 % text, not by colour alone.

## Non-goals

- Moving on by itself after the last set; swiping; remembering the view for the next workout.

## Data touched

- None.
