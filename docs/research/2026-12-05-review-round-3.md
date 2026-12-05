# Review round 3: large text, dark theme, the screens not yet walked (2026-12-05)

Follows the [usability review](2026-12-05-usability-whole-app.md) and its fixes (UI-10, BOD-03,
WKT-03, the NTF-01 and LOG-05 fixes, UI-11, the small fixes), all built the same day. That review
checked only Home and the logger at 200 % text, and nothing in the app's own Dark setting.

## Method

- **Walkthrough**: Galaxy Note10 (Android 12, dev build, owner's data). Progress, Library and
  exercise detail at 200 % text; Library, exercise detail, Goals and the goal form, the
  notification centre, Backup, Export, Plates, Rest, the cycle editor and its workout picker at
  110 %; Home and Progress with Theme set to Dark in the app (set back to System after).
- **Read out**: each screen's accessibility tree. **Code check**: each suspected bug traced to
  its cause and spec before listing.
- Nothing was saved; Export's share sheet was cancelled.

Score = reach × severity, as before: reach 3 daily, 2 weekly, 1 occasional; severity 3 wrong or
misleading, 2 confusing or a dead end, 1 polish.

Not covered, as before: Welcome, sign-in and onboarding (they need a sign-out), the camera,
Delete account past its first screen. One lifter's data.

## The earlier fixes, by hand

All seen working on the phone: Home's card first at 200 %, compact set rows and a quiet Finish
(UI-10); About you and BMI (BOD-03); exact starter copies merged and "In PPL + Rest" (WKT-03);
"Workouts 3 of 5" and "first weigh-in" in the weekly report (NTF-01 fix); the summary's back
arrow, "1 min" and "4.5 kg" (LOG-05 fix); three Body buttons, unit labels, Save reasons, tappable
cycle days (UI-11); "6 ex", the Units and Theme captions, "Notification settings", the empty
Goals text. The boxes stay for the owner to tick.

## Findings

| # | Screen | Finding | Cause / spec | R×S |
|---|---|---|---|---|
| R1 | Home (01) | With today done and an older workout left open, the card shows "Done", "Resume workout · Open since Fri, 4 Dec 20:51" and "Undo" together. Both are "Push", so Resume reads as reopening today's workout. The calendar marks Fri 4 missed. | LOG-07 AC6 puts Resume on the card whatever today's state; the choices (finish, discard) only appear inside the logger. LOG-07 | 6 |
| R2 | Progress, Weekly report (06, 22) | Sets per muscle: Legs at 8 sets fills the whole bar while saying "under 10"; bars are scaled to the top group, not to the 10-set mark. | `muscle_section.dart`: `count.sets / max`. PRG-03 AC4 names no scale | 6 |
| R3 | Library (09, 10) | Search, close the keyboard, open an exercise, go back: the keyboard opens again and covers the tab bar, so a tap meant for a tab types instead. | Likely: the search field keeps focus across the route and Flutter restores it on return (no autofocus in the code). EXL-01 | 4 |
| R4 | Progress Body card (06) | Height 123 cm (likely a typo for 173) gives BMI 43.6 and FFMI 40.1 with no word that something may be off. | 123 cm is inside the accepted range; no plausibility hint. BOD-03 | 4 |
| R5 | Progress adherence (06) | Missed days lists "Pull · Missed" on Sat 28, Sun 29 and Mon 30 Nov: one workout that waited three days reads as three misses, against the rolling cycle's "nothing gets skipped". | By design, UI-09 AC5 kept the list unchanged. PRG-02 | 4 |
| R6 | Cycle editor picker (17) | "Pick a workout" lists Legs and Upper twice each, told apart only by counts, and does not mark the day's current workout or those in the cycle. | WKT-03 AC3 marks use on My workouts only. SCH-01 | 2 |
| R7 | Exercise detail (10) | "Your history" sits below all six how-to steps; the lifter's own numbers are the last thing on the page. | Section order. EXL-01 AC7 | 2 |
| R8 | Schedule (03) | Tapping a cycle day opens Edit cycle at the top; that day is not shown or opened, so the tap's intent is lost. | UI-11 opens the editor only. SCH-01 | 2 |
| R9 | Progress at 200 % (06) | Weekly volume's last date label ("30 Nov") runs past the card's right edge. | Likely: thinning measures label widths, not the last label's overhang past the bar. UI-09 AC4 | 2 |
| R10 | Progress Body card at 200 % (06) | "Body fat 8.0 %" breaks between "8.0" and "%". | `bodyPct` and similar use a plain space. NFR-06 | 2 |
| R11 | Library at 200 % (09) | The search label is cut to "Search name, muscle or ...". | Label in the outline at large text. EXL-01 | 2 |
| R12 | Notification centre (21) | "Legs day still open" stays after Legs was done that day; "still open" is also LOG-07's word for a left-open workout. | Likely: items are kept as sent. NTF-01 | 2 |
| R13 | Sets per muscle figures (06) | Labels read "Front" and "Back view". | `musclesRear` says "Back view" to avoid the Back group; Front was left plain. PRG-03 | 1 |

## What works

- Dark theme: Home and Progress read well; status chips keep their words.
- Goal form: "Now: 66.0 kg", "Enter a target to save", "Pick a lift to save".
- Edit cycle: Weekdays is off with its reason ("Weekday mode needs exactly 7 days"); day actions
  are clear buttons; leaving without changes asks nothing.
- Backup says when and what; Export says photos stay on the phone, and a cancelled share says
  nothing was lost.
- Plates and Rest: every control reads its value and unit.
- Progress at 200 % stacks cleanly apart from R9 and R10.

## Ranking of open work

| Rank | Slice (recommended) | Findings | Total |
|---|---|---|---|
| 1 | **LOG-07 fix** Home on a day already done: the left-open workout gets its own line with Finish / Discard, not the card's main button | R1 | 6 |
| 2 | **PRG-03 fix** Bars measured against 10 sets, with the mark shown | R2 | 6 |
| 3 | **EXL-01 fix** Library keyboard stays closed on return; history above how-to; full search label | R3, R7, R11 | 4 + 2 + 2 |
| 4 | **BOD-03 fix** "Check your height" when BMI or FFMI is out of human range | R4 | 4 |
| 5 | **PRG-02 fix** Missed days group a workout that waited ("Pull · waited 3 days") | R5 | 4 |
| 6 | **SCH-01 fix** Picker marks the current workout and those in the cycle; a tapped day opens its actions | R6, R8 | 2 + 2 |
| 7 | Small fixes in their own slices | R9, R10, R12, R13 | — |
