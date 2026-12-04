# UI-08: Progress puts the change next to the number

Status: Approved (2026-12-04, delegated by the owner)
Phase: P4 · Priority: v1.1 · Screens: 06 Progress

## Why

"Beat your last set" is the product's promise, yet on Progress how much a lift or the body changed over
the range is a small grey line under each chart. The most motivating number is the least visible.

## User stories

- As a lifter, I open Progress and see at a glance whether my lift went up, and by how much.

## Acceptance criteria

- **AC1** — Given a strength chart with at least two points, then beside the latest value is a chip with
  an arrow and the signed change in this range ("+7.5 kg in this range").
- **AC2** — Given a strength change above zero, then the chip uses the success colours; given no change
  or a drop, it is neutral. The arrow (up, down, flat) and the sign carry the meaning, not colour alone.
- **AC3** — Given a body weight or body-fat trend, then its change shows as the same chip, always
  neutral, since whether up is good depends on the goal.
- **AC4** — Given text larger than the row allows, then the chip wraps under the number.
- **AC5** — Given a screen reader, then the chip is read as its text; the arrow is not read.

## Edge cases

- A change that rounds to zero reads "same in this range" with a flat arrow.
- Charts with fewer than two points show no chip, as before.

## Constraints (NFRs that apply)

- NFR-06: AA contrast, status never by colour alone, 200 % text.

## Non-goals

- Weekly volume: it has no "in this range" change today; adding one needs new text.
- New strings or translations.

## Decisions

- The chip replaces the grey change line it duplicates (delegated, recommended).

## Data touched

- None.
