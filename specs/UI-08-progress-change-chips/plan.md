# UI-08: plan

Spec: ./spec.md (Approved)
Status: Approved (2026-12-04, delegated by the owner)

## Key decisions

- A `ChangeChip` beside `signed` in `progress_charts.dart`: pill, tint fill, arrow icon, text from
  `changeOverRange(signed(...))` (AC1, AC5).
- `upIsGood` picks success colours for a rise; otherwise the neutral pair `bg` fill and `textPrimary`
  (AC2, AC3).
- Strength puts the latest value and the chip in a `Wrap`, so the chip drops under the number when it
  must (AC4); the old change lines in Strength and Body trends go.

## Files

`progress_charts.dart`, `progress_sections.dart`, `docs/requirements.md`.

## Verification

Manual, by the owner: no automated tests are written for this slice.

## Risks

- A widget test that finds the old change line by text still finds it, now inside the chip.
