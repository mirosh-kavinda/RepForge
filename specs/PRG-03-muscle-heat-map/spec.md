# PRG-03: 7-day muscle heat map

Status: Approved (amended at plan: midnight edge; in review: AC7 wording, NFR-06 contrast as built)
Phase: P4 · Priority: v1.1 · Screens: 06 Progress (Sets per muscle card), 22 Weekly report

## Why

A cycle can quietly skip a muscle group for weeks. Showing how many sets each group got,
on a body figure and in numbers, makes gaps easy to spot, and a short tip says what to add.

## User stories

- As a lifter, I see which muscles I trained in the last 7 days and how many sets each got.
- As a lifter, my weekly report shows the same for that week and names one group to work on.

## Acceptance criteria

- **AC1** — Given finished workouts, then each logged set counts 1 for each of its exercise's
  primary muscles and ½ for each secondary muscle (custom exercises too). Workouts in
  progress and discarded ones don't count.
- **AC2** — Given the counts, then muscles roll up into six groups: Chest (chest); Back
  (lats, middle back, lower back, traps); Shoulders (shoulders); Arms (biceps, triceps,
  forearms); Legs (quadriceps, hamstrings, glutes, calves, adductors, abductors); Core
  (abdominals). A set counts once per group: 1 when one of its primary muscles is in the
  group, else ½ when a secondary one is (amended 2026-12-05 after the screen ranking, F3:
  summing muscles counted one squat set toward Legs two or three times). The figures keep
  each muscle's own count. Totals show rounded to whole sets (½ rounds up).
- **AC3** — Given the Progress tab, then a "Sets per muscle · last 7 days" card covers today
  and the 6 days before. Given the Weekly report, then the same section covers that report's
  Monday–Sunday week.
- **AC4** — Given the section, then it lists all six groups, most sets first (ties in the
  order of AC2), each with its name, a bar and the number; a group under 10 sets also says
  "under 10" in words, not only by colour. Bars share one scale, the larger of 10 sets and the
  top group; when a group passes 10, a mark crosses each bar at 10, otherwise a bar's end is 10
  (amended 2026-12-05, review round 3 R2: scaled to
  the top group, 8 sets filled the bar beside "under 10").
- **AC5** — Given the section, then a front and a back body figure shade each muscle by its
  own sets in four steps: none (0), light (under 5), medium (5 to under 10), full (10+). A
  legend names the steps. Screen readers get one summary instead of the figures ("Most
  trained: Back 18 sets, Chest 16. Not trained: Core.").
- **AC6** — Given the Weekly report with at least one group trained and under 10 sets, then a
  "Focus next week" tip names the trained group furthest under 10: "Of the groups you
  trained, Shoulders got 8 sets, under 10. Add 2 sets next week." (wording amended 2026-12-05,
  usability review N10: without it, naming Arms beside untrained Chest read as a mistake) Given every trained group is at 10+, it says "Every
  trained group got 10+ sets." Untrained groups are never named in the tip.
- **AC7** — Given no finished sets in the window that count toward a group, then the section says "No sets in these
  7 days" (Progress) or "No sets this week" (report), the figures show all muscles as none,
  and there is no tip.
- **AC8** — Given no network, then all of the above works.

## Edge cases

- An exercise later deleted (custom) still counts by the muscles it had.
- An exercise with no muscles listed, or only neck: its sets count toward no group.
- A muscle listed as both primary and secondary for one exercise counts once, as primary.
- A workout that crosses midnight counts on the day it was started for, as volume and the
  weekly report already do.
- Swiping to an earlier week on the report shows that week's section and tip.
- Units don't matter: sets, not weight.

## Constraints (NFRs that apply)

- NFR-02: offline. NFR-01: Progress opens without waiting on this card (worked out from the
  phone's data, no extra loading state over 300 ms on two years of data).
- NFR-06: 48 dp, 200 % text (bars stack under names), numbers in tabular figures, status in
  words, the figures' summary as above; in both themes every muscle shape is outlined at 3:1
  or more and each shading step stands out more than the one before (the legend and numbers
  carry the meaning too, so colour is never the only signal).

## Non-goals

- A settable set target; exercise or day suggestions in the tip.
- Tapping a muscle to filter; history of past weeks on Progress (the report covers that).
- Warm-up sets (LOG-04 will exclude them when it lands); Share report.

## Data touched

- Read only: finished workouts and their sets, exercise catalog and custom exercises
  (primary / secondary muscles). Nothing new is stored.

## Open questions

- None.
