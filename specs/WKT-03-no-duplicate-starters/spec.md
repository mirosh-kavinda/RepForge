# WKT-03: No duplicate starter workouts; workouts in use are marked

Status: Approved (2026-12-05, delegated by the owner; from the usability review, N2)
Phase: P4 · Priority: v1.1 · Screens: 13 My workouts

## Why

My workouts listed twelve workouts with three names twice (Full Body, Legs, Lower), and nothing
said which one the cycle uses, so the wrong "Legs" was easy to edit. A new install seeds the
starter workouts, then a restore brings back the account's own copies
([review](../../docs/research/2026-12-05-usability-whole-app.md)).

## User stories

- As a lifter who restored my account, I see each starter workout once.
- As a lifter editing a workout, I can tell which ones my cycle uses.

## Acceptance criteria

- **AC1** — Given two or more workouts that still match the same starter exactly (name and
  rows; ids aside), then only one stays: the one in use, else the oldest. Copies in use are never
  removed.
- **AC2** — AC1 happens on its own when workouts load, and once a restore has finished (so its
  moved days and logged workouts count as in use), with no question asked; removals back up like
  a delete.
- **AC3** — Given My workouts, then each workout the active cycle uses shows "In <cycle name>",
  as text and read out with the workout.
- **AC4** — A workout the user made, renamed or edited is never removed by AC1, even if it
  shares a name.

## Edge cases

- Two copies both in use (cycle, a moved day or a logged workout): both stay.
- Two phones seeding at once: both keep the oldest, so they agree.
- Known limit: two phones that each put their own copy in use before they sync can each remove
  the other's. Rare (a fresh install on a second phone, used offline at once); not handled.
- No active cycle: no workout is marked.

## Constraints

- NFR-06: the mark is text, not colour alone. Strings in en, with si and ta drafts.

## Non-goals

- Merging workouts the user made; marks in the cycle builder or swap sheet.

## Data touched

- `workout_templates`: soft deletes of exact starter copies (synced).
