# UI-01: Illustrations and Home to the canvas

Status: Approved (2026-11-29: owner asked for all UI work first, under the "keep going" flow)
Phase: P3 · Priority: MVP · Screens: 01, 15, 08, 09

## Why

The slices shipped function first. The illustration set was deferred by ONB-01, SCH-02 and FND-02,
and Home shows far less than the canvas.

## User stories

- As a lifter, I see my day, what I lifted last time and how I am doing the moment I open the app.
- As a new user, I see what RepForge is about from its art.

## Acceptance criteria

- **AC1** — Given either theme, when an illustration shows, then its colours come from the theme's
  tokens; it is decorative for screen readers.
- **AC2** — Given any exercise, then it maps to the nearest of the 15 poses (by name, else by
  category and main muscle).
- **AC3** — Given Home, then it opens with today's date and a greeting by the phone's time
  (morning 5–11, afternoon 12–16, evening otherwise) when opened or resumed, with the bell.
- **AC4** — Given an active cycle, then a strip shows its name and up to four days: yesterday (only
  if recorded), today, next, then; each in words, never colour only.
- **AC5** — Given a training day, then Today shows its pose, exercise count and estimated time, and
  its first three exercises with last time's first working set and today's target for it;
  "+ n more" for the rest. Never-done exercises show no last line.
- **AC6** — Given data, then three tiles show latest body weight (and change from the snapshot
  before), this week's done / planned days, and PR sets in the last 30 days. A tile opens its
  screen. With no value, a tile shows "–".
- **AC7** — Given a rest day, then Today shows the rest art and three recovery tips; the Body
  Snapshot tip opens the form and says how long ago the last one was.
- **AC8** — Given Welcome and Sign in, then they show their hero art, and Welcome the logo.
- **AC9** — Given a button is given a full width, then it fills it; otherwise it fits its label.
- **AC10** — Given either theme, then text buttons meet AA contrast, and text fields are filled
  boxes.
- **AC11** — Given the logger, then a set's weight and reps steppers share one line while they fit,
  else they stack.

## Edge cases

- Today done or skipped: Today keeps its pose and meta line but not the exercise rows.
- A finished or restored workout updates Home at once.
- Workout deleted, or no exercises: no rows, no meta line.
- Any Home section still loading or failing is hidden (tiles show "–") and never blocks the rest.
- Body weight in lb for imperial users; change never coloured as good or bad.
- Unplanned rest today: next shows the same workout (SCH-02, SCH-04 rules).

## Constraints (NFRs that apply)

- NFR-01 Home's first frame waits on nothing new. NFR-02 all offline.
- NFR-06: 48 dp, 200 % text, labels, light and dark.

## Non-goals

- Art on the other screens (UI-02). Changing the tabs (FND-01 AC6). Schedule rules.

## Data touched

- Read only: sessions, snapshots, day records, templates, catalog.
