# UI-06: plan

Spec: ./spec.md (Approved)
Status: Approved (2026-12-04, delegated by the owner)

## Key decisions

- `ColorScheme.outline` moves from `border` to `textMuted`, so stock switches get a visible off state
  (AC1). `outlineVariant` stays `divider` for decorative lines.
- A `ProgressIndicatorThemeData` sets `actionInk` on a `divider` track, so bars without their own colour
  pass too (AC3). Measured: 6.5:1 dark, 4.2:1 light.
- Widgets that set `actionFill` for a bar, line, ring, dot or picked border switch to `actionInk`
  (AC2–AC5). Unpicked markers that use `border` switch to `textMuted` (AC2).

## Files

`rf_theme.dart`; onboarding `goal_card.dart`, `step_header.dart`; `starter_plan_cards.dart`;
`exercise_picker_screen.dart`; goals `goal_card.dart`, `goals_screen.dart`; `workout_progress.dart`;
`restoring_line.dart`; `progress_charts.dart`, `progress_sections.dart`; `centre_screen.dart`;
`docs/design.md`, `docs/requirements.md`.

## Verification

Manual, by the owner: no automated tests are written for this slice. Contrast pairs were computed from
the token values.

## Risks

- Outlined stock widgets that read `outline` get a stronger edge than before.
