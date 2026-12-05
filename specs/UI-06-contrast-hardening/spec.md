# UI-06: Control and graphic contrast

Status: Approved (2026-12-04, delegated by the owner)
Phase: P4 · Priority: v1.1 · Screens: all with switches, pickers, progress bars or charts

## Why

The accessibility audit of 2026-12-04 found every text colour passes AA, but some controls and graphics
are drawn in colours under 3:1 against what sits next to them. An off switch, an unpicked exercise or
an empty onboarding step can be hard to see, worst under gym lighting and in the light theme.

## User stories

- As a lifter with low vision or a phone in bright light, I can tell which options are on, off, picked
  or done, and how far along a bar is, in both themes.

## Acceptance criteria

- **AC1** — Given a switch that is off, in either theme, then its outline and thumb are at least 3:1
  against the surface behind them.
- **AC2** — Given an option I can pick (onboarding goal, starter plan, exercise in the picker, photo to
  compare), then the border or mark that shows it is picked is at least 3:1 against the surface behind
  it, and so is any empty circle or box that shows it is not, in both themes.
- **AC3** — Given a progress bar or ring (workout, goal, export, restore, onboarding steps), then the
  filled part is at least 3:1 against the empty track, in both themes.
- **AC4** — Given a Progress chart, then its bars and lines are at least 3:1 against the background and
  the bar track, in both themes.
- **AC5** — Given the unread marker in the notification centre, then it is at least 3:1 against its
  background in both themes.
- **AC6** — Given the dark theme, then every screen looks as before apart from these outlines and the
  slightly lighter orange of bars and lines.

## Edge cases

- Disabled controls keep Material's lower contrast: WCAG exempts inactive controls.
- Decorative card edges and dividers stay as they are: they carry no state.

## Constraints (NFRs that apply)

- NFR-06: AA contrast in both themes, status never by colour alone.

## Non-goals

- The body heatmap scale: its steps are a gradient and the muscle list beside it gives the numbers.
- The filled "today" cell in the month calendar: dark text on it needs the brighter orange.
- Material's `secondary` colour: no screen uses it.
- New colour tokens.

## Decisions

- Control outlines use the existing `textMuted` token (4.8–6.2:1), not a new one (delegated, recommended).
- Bars, lines, rings and picked markers use `actionInk` instead of `actionFill`; solid buttons with text
  keep `actionFill` (delegated, recommended).

## Data touched

- None.
