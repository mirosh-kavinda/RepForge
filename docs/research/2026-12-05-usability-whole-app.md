# Usability review of the whole app (2026-12-05)

Follows the [screen ranking](2026-12-05-screen-ranking.md) of the same day, which covered the
five tabs. This pass walks every screen reachable on the owner's phone and the main tasks end to
end, after LOG-07, the PRG-03 fix and UI-09 shipped.

## Method

- **Walkthrough**: every reachable screen on a Galaxy Note10 (Android 12, dev build, owner's
  data), at 110 % text in dark, then Home and the logger at 200 % text in light. Nothing was
  saved; forms were opened and left.
- **Tasks**: start or resume today's workout; log a body snapshot; set a goal; read the weekly
  report; find a past workout; change today's workout; add a custom exercise; check backup.
- **Read out**: each screen's accessibility tree, as a screen reader gets it.
- **Code check**: each suspected bug traced to its cause and owning spec before listing.
- **Heuristics**: clear status, plain words, consistency, error prevention, recognition over
  recall, no dead ends; NFR-06 (200 % text, labels, status in words).

Score = reach × severity, as in the ranking: reach 3 daily, 2 weekly, 1 occasional; severity 3
wrong or misleading, 2 confusing or a dead end, 1 polish.

Not covered: Welcome, sign-in and onboarding (they need a sign-out), the camera, Delete account
past its first screen, and saving any form. One lifter's data.

## Status of the earlier findings

| # | Finding | Now |
|---|---|---|
| F1 | Workout left open resumes as if nothing happened | Fixed, LOG-07 |
| F2 | "Missed" on Home and a scolding Progress | Fixed, UI-09 |
| F3 | Sets per muscle counted a set more than once | Fixed, PRG-03 |
| F6 | Weekly bars without dates | Fixed, UI-09 |
| F4, F5, F8 | Home loading jump; big set cards and loud Finish; "0 kg → 0 kg" | Open (UI-10) |
| F7 | BMI hint "Add your height in Profile" is not a link | Open, worse: see N3 |
| F9, F10 | Schedule "ex" wrap; unlabelled units and theme switches | Open |

## New findings

| # | Screen | Finding | Cause / spec | R×S |
|---|---|---|---|---|
| N1 | Weekly report (22) | "Body weight: Not logged this week" when the week's only weigh-in has nothing before it to compare with. The owner did weigh in on Fri 4 Dec. | `week_report.dart`: no base, so no change, shown as not logged. NTF-01 | 6 |
| N2 | My workouts, cycle builder, swap (13, 18, 17) | Twelve workouts, three names twice each (Full Body, Legs, Lower); nothing says which the cycle uses, so the wrong "Legs" is easy to edit. | Likely: starters seed on a fresh install (local flag only), then restore brings the old copies. WKT-01 AC12, SYN-02 | 6 |
| N3 | Progress, Profile (06, 23) | Height (and sex, birth year) can only be set in onboarding. Skip it once and BMI, BMR and TDEE stay empty for good; the hint sends you to Profile, which has no such field. | ONB-01 only; no edit screen. BOD-01 | 6 |
| N4 | Home at 200 % text (01) | Greeting, streak chip and the stacked four-tile strip fill the first screen; Start / Resume is a full scroll down. Undoes UI-07 for large-text users. | `cycle_strip.dart` stacks above 130 %. UI-07 | 6 |
| N5 | Workout summary (16) | A workout logged in lb shows "4.54 kg × 5, 9.07 kg × 5, 11.34 kg × 5"; time reads "0:33 min" (33 s or 33 min?); opened from the calendar it has no back arrow, only Done. | LOG-05 | 4 |
| N6 | Weekly report, Home stat (22, 01) | "Workouts 2 of 7" and "2/7 days done": in a rolling cycle every waiting day counts as planned, so the week always reads out of 7. | Same root as F2. PRG-02, NTF-01 | 4 |
| N7 | Progress Body card (06) | The whole card is one button holding two more (New snapshot, Progress photos): a near miss opens the history, and a screen reader hears one button. | `body_card.dart`. BOD-01 | 4 |
| N8 | Schedule (03) | Cycle days can't be tapped; changing what a day trains means finding "My cycles" or "My workouts" at the bottom. | SCH-01 | 4 |
| N9 | Body snapshot, New goal (05, 19) | Number fields carry no unit (Weight, Waist, Target), so kg or lb is a guess; New goal's Save is grey with no reason, unlike Body snapshot's "Enter your weight to save". | BOD-01, GOL-01 | 3 |
| N10 | Weekly report (22) | "Focus next week" names Arms (2 sets) while Chest, Shoulders and Core got none. | By design, PRG-03 AC6; reads odd | 2 |
| N11 | Notifications (21) | The centre and its settings are both titled "Notifications". | NTF-01 | 1 |
| N12 | Profile (23) | The account card arrives after the rest and pushes Settings down. | AUTH-01 | 1 |
| N13 | Goals (07) | Empty state is "No goals yet" and a button: no word on what a goal does. | GOL-01 | 1 |

## What works

- The calendar reads out every day as date, workout and status; the day sheet links to its
  summary.
- The logger holds up at 200 % text in light; LOG-07's sheet and Home line read well.
- Photos say "Private to you. Kept on this phone only."; Backup says when and what.
- New exercise says what's missing ("Pick at least one main muscle") before Save.
- Light theme: no contrast problem seen on Home or the logger.

## Ranking of open work

| Rank | Slice (recommended) | Findings | Total |
|---|---|---|---|
| 1 | **UI-10** Home and logger polish, now with the 200 % Home fix | N4, F4, F5, F8 | 6 + 6 + 5 + 3 |
| 2 | **BOD-03** Edit height, sex and birth year in Profile; the BMI hint links there | N3, F7 | 6 + 3 |
| 3 | **WKT-03** No duplicate starters: seed only when nothing will be restored; mark workouts in use; merge exact duplicates once | N2 | 6 |
| 4 | **NTF-01 / PRG-02 fix** Report weight says what was logged; "planned" counts the cycle's days, not waiting days | N1, N6 | 6 + 4 |
| 5 | **LOG-05 fix** Summary weights rounded to the plate step, clear duration, back arrow | N5 | 4 |
| 6 | **UI-11** Forms say units and why Save is off; Body card without nested buttons; tappable cycle days | N9, N7, N8 | 3 + 4 + 4 |
| 7 | Small fixes in their own slices | F9, F10, N10–N13 | — |
