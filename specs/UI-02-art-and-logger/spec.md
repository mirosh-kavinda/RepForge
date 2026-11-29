# UI-02: Art on every screen and the logger's progress

Status: Approved (2026-11-29: owner asked for all UI work first, under the "keep going" flow)
Phase: P3 · Priority: MVP · Screens: 02–05, 10, 13, 14, 16, 18, 22, 23

## Why

UI-01 made the illustration set. These screens are still text-only, so lists are hard to scan, and
the logger doesn't say how far through the workout you are.

## User stories

- As a lifter, I recognise exercises by their pose without reading every name.
- As a lifter mid-workout, I see how long I've trained and how much is left.

## Acceptance criteria

- **AC1** — Given an exercise in the library, picker, workout editor, logger or summary, then its
  pose shows beside its name.
- **AC2** — Given exercise detail with no pictures, then its pose shows instead.
- **AC3** — Given a cycle day (Schedule, cycle editor) with a workout, then its first exercise's
  pose shows; a rest day shows the stretch pose.
- **AC4** — Given onboarding's goal choices, then each shows its pose.
- **AC5** — Given the logger, then a line shows time since start (each second), the sets logged of
  those planned, and a bar of the same; read out as one label, without the running time.
- **AC6** — Given the logger, then an exercise shows its sets and target ("3 × 8–12"), and its name
  opens its detail to read, without Edit, Delete or Add; going back returns to the workout.
- **AC7** — Given a summary with PRs, or a report of a week with every planned day done, then the
  trophy shows.
- **AC8** — Given Body Snapshot, then the measuring outline shows above the tape fields.
- **AC9** — Given Profile, then its rows are grouped in cards under Training and App.

## Edge cases

- The clock set back during a workout: time shows 0:00, never negative.
- Sets count as the rows shown, so added sets and last time's warm-ups count too.
- Selecting rows in the workout editor: the pose gives way to the checkbox.
- Above 130 % text: poses in rows give way to the text.

## Constraints (NFRs that apply)

- NFR-01: only the time text redraws each second. NFR-06 as UI-01.

## Non-goals

- Session effort rating (screen 16), body-fat and habit goals (19), account deletion (23), library
  level and compound filters (04): each changes data or rules, so each needs its own spec.

## Data touched

- Read only.
