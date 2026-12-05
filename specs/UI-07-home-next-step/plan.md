# UI-07: plan

Spec: ./spec.md (Approved)
Status: Approved (2026-12-04, delegated by the owner)

## Key decisions

- `TodayCard` builds a `primary` button (Resume, Start, or none) and a list of secondary buttons; the
  rules that decide which buttons exist are kept as they were (AC5).
- Order on a training day: heading, notes (swapped, missed), done/skipped line, primary, plan list,
  secondary row, Undo, next (AC1–AC3).
- A local `group` helper lays out secondary buttons: a row of equal halves, or a stacked column above
  130 % text, the threshold Home already uses (AC2, AC4).
- Widget keys stay the same, so existing tests still find the buttons.

## Files

`lib/features/home/presentation/today_card.dart`, `docs/requirements.md`.

## Verification

Manual, by the owner: no automated tests are written for this slice.

## Risks

- Existing widget tests that scroll to a button by position, not by key, may need a different scroll.
