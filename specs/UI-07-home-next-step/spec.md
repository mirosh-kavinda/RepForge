# UI-07: Home leads with one next step

Status: Approved (2026-12-04, delegated by the owner)
Phase: P4 · Priority: v1.1 · Screens: 01 Home, 15 Rest day

## Why

On a training day the Today card stacks up to four full-width buttons, and Start workout sits under the
whole exercise list, often below the fold. The one thing most people open Home for takes a scroll.

## User stories

- As a lifter arriving at the gym, I open the app and start today's workout without scrolling.
- As a lifter, I still find Mark done, Day actions and Undo, without them competing with Start.

## Acceptance criteria

- **AC1** — Given a training day not yet done or skipped, with a workout or one in progress, then
  Start workout (or Resume) comes right after the day's name and its notes, above the exercise list.
- **AC2** — Given that card, then Mark done and Day actions sit side by side in one row below the list,
  each half the width; Undo, when offered, stays a quiet button under them.
- **AC3** — Given a day that is done or skipped, or a rest day, then its buttons follow the same order:
  the one main action first, the others after, two side by side.
- **AC4** — Given text larger than 130 %, then buttons that would sit side by side stack, full width.
- **AC5** — Given any day state, then the same buttons are offered as before and do the same thing;
  only their order and width change.

## Edge cases

- A training day without a workout: Mark done is the main action and comes first.
- A past day shown read-only: only Resume, if a workout is in progress.
- Only one secondary button: it takes the full width.

## Constraints (NFRs that apply)

- NFR-06: 48 dp targets, 200 % text, semantics labels unchanged.

## Non-goals

- New actions, new text, a new card look, or changes to the rest of Home.

## Decisions

- The research plan of 2026-12-04 would rank screens by evidence; the owner chose to go ahead without
  it, and Home goes first as the daily entry point (delegated, recommended).

## Data touched

- None.
