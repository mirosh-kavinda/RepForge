# UI-11: Forms say units and why Save is off; Body card buttons; tappable cycle days

Status: Approved (2026-12-05, delegated by the owner; from the usability review, N7, N8, N9)
Phase: P4 · Priority: v1.1 · Screens: 03 Schedule, 05 Body snapshot, 06 Progress, 19 New goal

## Why

Number fields showed no unit until typed in, so kg or lb was a guess; New goal's Save was grey
with no reason; the Progress Body card was one button holding two more, so a near miss opened
the history and a screen reader heard one button; cycle days on Schedule could not be tapped
([review](../../docs/research/2026-12-05-usability-whole-app.md)).

## Acceptance criteria

- **AC1** — Given the Body snapshot or goal form, then each number field's label carries its
  unit ("Weight (kg)", "Waist (cm)", "Target (lb)", "Target (%)"), before anything is typed.
- **AC2** — Given New or Edit goal with Save off, then a line above Save says why: "Pick a lift
  to save" for a strength goal with no lift, "Enter a target to save" with no target. Other
  reasons already show where they are (no weigh-in yet, the target's own error).
- **AC3** — Given the Progress Body card, then it is not itself a button: New snapshot, Progress
  photos and a third button, "Body snapshots", each stand alone and are read as three buttons.
- **AC4** — Given the active cycle on Schedule, then tapping any of its days opens that cycle in
  the cycle editor with that day's workout picker open (Change workout, or Make training day for
  a rest day), and each day is read as a button. Closing the picker leaves the editor open
  (amended 2026-12-05, review round 3 R8: the editor opened at the top, the tapped day lost).

## Edge cases

- Habit goals count workouts: the label reads "Target (workouts)".
- Units switched: labels follow at once.

## Constraints

- NFR-06: 48 dp, labels read out, 200 % text. New strings in en, with si and ta drafts.

## Non-goals

- New screens; editing one day on its own; other forms.

## Data touched

- None.
