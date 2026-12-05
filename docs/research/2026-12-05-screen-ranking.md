# Screen ranking by evidence (2026-12-05)

The research plan of 2026-12-04, run before more redesign. Question: which screens cost the
lifter most, so the next slices go where they help most.

## Method

- **Use**: row counts (no values) from the owner's phone, dev build, 24 Nov – 5 Dec 2026.
- **Seen**: screenshots of each main screen on a Galaxy Note10, Android 12, text at 110 %, dark.
- **Read out**: the accessibility tree of each screen, as a screen reader gets it.
- **Spec check**: each finding compared with the slice spec that owns it.

Score = reach × severity. Reach: 3 daily loop (Home, logger), 2 weekly (Progress, Schedule),
1 occasional. Severity: 3 wrong or misleading, 2 confusing or a dead end, 1 polish.

Limits: one lifter, eleven days, light use; Body Snapshot, Goals, Summary and onboarding were
not walked through (no goals, one snapshot). Debug build, so load times read slow.

## What the use data says

| Measure | Count |
|---|---|
| Planned training days | 11: 3 done, 8 missed |
| Workouts started | 4: 3 finished (3, 3 and 6 sets), 1 left open since the day before |
| Sets logged | 12, all working sets |
| Body snapshots · photos · goals | 1 · 3 · 0 |
| Notifications | 2 (streak, weekly) |

The everyday case is a short session after missed days. Home's "missed" state is the state
most often seen, not the happy path.

## Findings

| # | Screen | Finding | Spec | R×S |
|---|---|---|---|---|
| F1 | Home → logger (01, 02) | A workout left open resumes as if nothing happened: the timer read 14:07:02, Finish would record a 14-hour session. No "finish it or start over" choice. | WKT-02 allows it; LOG-05 shows > 24 h | 9 |
| F2 | Home, Progress, Schedule (01, 06, 03) | Schedule promises "Miss a day? The cycle shifts forward, so nothing gets skipped", but every waiting day is "Missed": Home says it twice (MISSED chip and "missed yesterday"), Progress opens with 27 % and a list of misses before any lift. | SCH-02 AC8, PRG-02 AC6 | 9 |
| F3 | Progress, weekly report (06, 22) | Sets per muscle add up every muscle in a group: one squat set counts toward Legs more than once. "Legs 20 sets" from at most 12 sets logged, so the 10-set guidance reads met too early. | PRG-03 AC1–AC2 | 6 |
| F4 | Home (01) | While loading, the stat tiles show "–" at the top with nothing else; when the day card arrives they jump below it. | — | 6 |
| F5 | Logger (02) | Every set is a full card (steppers, Log), so two sets fit on screen; a filled Finish sits beside the filled Log from set 0. | UI-04 | 5 |
| F6 | Progress (06) | "Each week" bars have no week labels or values; the whole adherence card reads out as one long button. | PRG-02 | 4 |
| F7 | Progress (06) | "Add your height in Profile" under BMI is plain text, not a way there. | BOD-01 | 3 |
| F8 | Home, logger (01, 02) | A 0 kg set gives "last 0 kg × 5 → 0 kg × 6", which looks broken. | LOG-02 | 3 |
| F9 | Schedule (03) | At 110 % "· 6 ex" wraps and leaves "ex" alone on a line. | — | 2 |
| F10 | Profile (23) | The units and theme switches have no label saying what they set. | SET-01 | 1 |

Library (04) showed nothing to fix.

## Ranking

| Rank | Screen | Findings | Total |
|---|---|---|---|
| 1 | Logger, and Home's way into it (02, 01) | F1, F5, F8 | 17 |
| 2 | Home (01) | F2, F4 | 15 |
| 3 | Progress (06) | F3, F6, F7 (+ F2) | 13 |
| 4 | Schedule (03) | F9 (+ F2) | 2 |
| 5 | Profile (23) | F10 | 1 |
| 6 | Library (04) | — | 0 |

## Next slices (recommended, in order)

1. **LOG-07** A workout left open asks before it goes on: finish it as it was, or start again (F1).
2. **PRG-03 fix** Count a set once per muscle group (F3). Wrong numbers, small change.
3. **UI-09** "Waiting, not missed": one carried-over line on Home, Progress leads with lifts,
   adherence below (F2, F6).
4. **UI-10** Home and logger polish: steady loading layout, only the next set open, Finish
   outlined until a set is logged, no "0 kg" ghost text (F4, F5, F8).
5. Small fixes inside their own slices: F7 (BOD-01), F9, F10 (SET-01).
