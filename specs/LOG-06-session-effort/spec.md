# LOG-06: Session effort

Status: Approved (decision by the owner, 2026-11-30: 1–5, optional)
Phase: P3 · Priority: v1.1 · Screens: 16

## Why

How hard a workout felt explains numbers that sets and weight alone don't.

## Acceptance criteria

- **AC1** — Given a finished workout's summary, then "How hard was it?" offers 1 Very easy, 2 Easy,
  3 Moderate, 4 Hard, 5 All out. None is chosen to begin with.
- **AC2** — Given a choice, when I tap it again, then it is cleared. Done works with none chosen.
- **AC3** — Given I leave the summary or the app goes to the background, then the choice is saved with
  the note, in one write; opening the summary again shows it and it can be changed.
- **AC4** — Given no network, then it works; it is backed up, restored and follows to another phone with
  its workout. Nothing else of a finished workout can change.
- **AC5** — Given an export, then workouts.csv has an effort column (1–5 or empty) and the JSON has it.

## Edge cases

- Workouts from before this slice have no effort.
- A value outside 1–5 from the cloud shows as none chosen.
- Saving fails: it says so and the summary stays open.

## Constraints

- NFR-04: rules stay owner-only; never in analytics or the share image. NFR-06. NFR-10: one write.

## Non-goals

- Trends or charts of effort, effort per set, changing targets because of it.
