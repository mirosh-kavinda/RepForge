# UI-09: Waiting, not missed

Status: Approved (2026-12-05, delegated by the owner; from the screen ranking, F2 and F6)
Phase: P4 · Priority: v1.1 · Screens: 01 Home, 06 Progress

## Why

The rolling cycle promises "Miss a day? The cycle shifts forward, so nothing gets skipped", but
Home said "missed" twice in red and Progress opened with 27 % and a list of misses before any
lift ([ranking](../../docs/research/2026-12-05-screen-ranking.md)). A lifter coming back after a
break should see what is next and what they lifted, not a scolding.

## User stories

- As a lifter back after days off, Home tells me the workout waited for me, once, calmly.
- As a lifter, Progress shows my lifts first; my adherence is there below.

## Acceptance criteria

- **AC1** — Given today's training day carried over from missed days, then the Home card says
  "Waiting 1 day" or "Waiting <n> days" in secondary text, once, until today is done or
  skipped. (Replaces SCH-02 AC8's
  "Push · missed yesterday"; the card title already names the workout.)
- **AC2** — Given the Home strip and yesterday missed, then yesterday's tile reads its short weekday
  ("Fri") with the workout's name, in the plain tile style ("Yesterday" was cut off at 110 %). Done, skipped and rest tiles are as before.
- **AC3** — Given Progress on a phone, then the cards come in this order: strength, volume,
  adherence, body trends, sets per muscle, body. With two columns: strength, volume, adherence on
  the left.
- **AC4** — Given the weekly bars (adherence and volume), then the start date of each week shows
  under its bar, thinned (measured against the chart's width) so none overlap.
- **AC5** — Given any of it, then the numbers, the adherence rules and the missed-days list on
  Progress are unchanged.

## Edge cases

- Text at 200 %: the strip still stacks its tiles; week labels never overlap.
- Missed many days: "Waiting 12 days".
- A missed day before yesterday: the strip shows only yesterday, as now.

## Constraints

- NFR-06: status in words, not colour; tokens only. NFR-11: Sinhala and Tamil drafts.

## Non-goals

- Changing how missed days are recorded, counted or synced (SCH-02, PRG-02).
- The Calendar's missed colour.

## Data touched

- None.
