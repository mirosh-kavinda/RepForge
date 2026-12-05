# Roadmap and slice order

Solo developer, part-time. Durations are estimates; adjust as slices land.
Each slice runs the full loop (spec → plan → tasks → build → review) and ends in one PR.

## Phase 1 — Foundations (weeks 1–2)

| Order | Slice | Outcome |
|---|---|---|
| 1 | FND-01 Project bootstrap + CI | App runs on Android + iOS, folder layout, lints, CI green |
| 2 | FND-02 Theme + brand tokens | `RfColors` dark/light, type scale, RfButton/RfStepper/RfChip, theme mode System |
| 3 | FND-03 Local DB + exercise seed | Drift DB, base columns, outbox table, 870-exercise seed, FTS5 search < 100 ms |
| 4 | AUTH-01 Sign-in + guest | Google / Apple / email / guest; guest data migrates on first sign-in |

Exit: a signed-in or guest user lands on an empty Home shell with working bottom nav.

## Phase 2 — Core MVP (weeks 3–8)

| Week | Slices |
|---|---|
| 3 | FND-04 Metrics package · ONB-01 Onboarding (+ starter templates) |
| 4 | WKT-01 Template builder · SCH-01 Cycle builder |
| 5 | SCH-02 Rolling forward · SCH-03 Weekday mode · SCH-04 Day actions · SCH-05 Calendar |
| 6 | WKT-02 Start from Home · LOG-01 Two-tap logging · LOG-02 Ghost Set |
| 7 | LOG-03 Rest timer · LOG-05 Finish summary · EXL-02 Detail · EXL-03 Custom exercises |
| 8 | BOD-01 Body Snapshot · PRG-01/PRG-02 Progress + adherence · GOL-01 Goals · SET-01 Settings |

Exit: the full train-log-review loop works offline on a real phone for one week of use.

## Phase 3 — Sync + beta (weeks 9–10)

| Slices | Outcome |
|---|---|
| SYN-01 Outbox sync engine | Push/pull, backoff, conflict policy; 30-days-offline test passes |
| SYN-02 Restore | 2 years of data restored in < 30 s on 4G |
| NTF-01 Notifications | Reminders, rest-timer, streak, PR, weekly report; quiet hours |
| Beta | Closed beta with 20 users, Crashlytics clean, fixes + polish |

**Release gate — store release after beta sign-off:** all MVP rows `Done` in
[requirements.md](requirements.md), NFR-01/06/08 checks pass, no P1 crash in the last 7 beta days.

## Phase 4 — v1.1 (weeks 11–14)

BOD-02 Progress photos · PRG-03 Muscle heat map · GOL-02 Goal drift alerts · LOG-04 Advanced
sets · SYN-03 CSV/JSON export · UI-05 tablet layout.

## Next up (marked 2026-11-29)

Owner decided on 2026-11-30. Build in this order.

| # | Slice | Decision |
|---|---|---|
| 1 | Account deletion, DEL-01 (NFR-05; before release) | Built 2026-11-30, phone check open. At once, app only, type DELETE and sign in again |
| 2 | UI-04, logger: one exercise at a time with Next (02) | Built, hand check open. Yes, full list one tap away for supersets |
| 3 | LOG-06, session effort on the summary (16) | Built, hand check open; rules on dev (2026-12-05), prod before release. 1–5, optional |
| 4 | GOL-03, body-fat and habit goals (07, 19) | Built, hand check open. Both: body fat from the Body Snapshot estimate; habit counts completed workouts |

Dropped this round: library filters by level and compound / isolation (04).

Waiting on a phone or a real Firebase project, not on code:

- Open last task: AUTH-01, BOD-02, DEL-01, LOG-03, NTF-01, SET-01, SYN-01, SYN-02.
- UI-01 to UI-03: look and feel on a device; Sign in was never seen rendered.
- IMG-01: a seen picture shows in airplane mode; sign-out removes the account photo.
- DEL-01: also cut the network mid-erase, and close the app while the sign-in is being deleted.
- NFR-11: native speakers check the drafts in a `--dart-define=PREVIEW_LANGUAGES=true` build.
- UI-05: hand check on a tablet, and on a phone on its side.
- NFR-09: turn on Crashlytics in both projects; forced error in a release build; Play Data safety form.

## Next up (marked 2026-12-05, from review round 3)

Order from [research/2026-12-05-review-round-3.md](research/2026-12-05-review-round-3.md):
200 % text, the app's Dark setting and the screens the usability review did not walk;
delegated by the owner. The usability-review queue below is built.

All built 2026-12-05, each with its spec-reviewer pass (the small fixes in one pass), hand checks
open: the LOG-07, PRG-03, EXL-01, BOD-03, PRG-02 and SCH-01 / UI-11 fixes, and R9, R10, R12, R13.

| # | Slice | Findings |
|---|---|---|
| 1 | LOG-07 fix: Home on a done day shows a left-open workout as its own line (01) | R1 |
| 2 | PRG-03 fix: muscle bars measured against 10 sets (06, 22) | R2 |
| 3 | EXL-01 fix: Library keyboard on return, history above how-to, search label (09, 10) | R3, R7, R11 |
| 4 | BOD-03 fix: "check your height" when results are out of human range (06) | R4 |
| 5 | PRG-02 fix: missed days group a workout that waited (06) | R5 |
| 6 | SCH-01 fix: picker marks current and in-cycle workouts; a tapped day opens its actions (03, 17) | R6, R8 |
| 7 | Small fixes in their own slices | R9, R10, R12, R13 |

## Next up (marked 2026-12-05, from the usability review)

Order from [research/2026-12-05-usability-whole-app.md](research/2026-12-05-usability-whole-app.md),
which follows [the screen ranking](research/2026-12-05-screen-ranking.md); delegated by the owner.
Done from the first ranking: LOG-07, PRG-03 fix, UI-09.

All built 2026-12-05 (each with its spec-reviewer pass), hand checks open: UI-10, BOD-03, WKT-03,
the NTF-01 fix (N1, N6), the LOG-05 fix (N5), UI-11, and the small fixes F9, F10, N10–N13. Nothing
else is queued; every requirement row is Done or Building.

| # | Slice | Findings |
|---|---|---|
| 1 | UI-10, Home and logger polish, with Home's next step in view at 200 % text (01, 02) | N4, F4, F5, F8 |
| 2 | BOD-03, edit height, sex and birth year in Profile; BMI hint links there (06, 23) | N3, F7 |
| 3 | WKT-03, no duplicate starter workouts; workouts in use are marked (13, 18) | N2 |
| 4 | NTF-01 / PRG-02 fix: report weight wording; "planned" in a rolling cycle (01, 22) | N1, N6 |
| 5 | LOG-05 fix: summary weights, duration, back arrow (16) | N5 |
| 6 | UI-11, forms with units and a reason for Save; Body card; tappable cycle days (03, 05, 06, 19) | N7–N9 |
| 7 | Small fixes in their own slices | F9, F10, N10–N13 |

## Open questions (decide before the slice that needs it)

| Question | Blocks |
|---|---|
| ~~Free app or paid tier?~~ Decided 2026-11-24: free for now; revisit with BOD-02 (photos) | BOD-02 |
| Ghost Set step: fixed 2.5 kg or smallest plate the user owns (1.25)? | LOG-02 |
| Health Connect / Apple Health sync: v1.1 or later? | BOD-01 (data shape) |
| ~~Sinhala and Tamil translations at launch or after?~~ After (2026-12-01, delegated) | FND-01 (l10n setup is ready either way) |

## Notes

### NFR-01 cold-start baseline (FND-01, 2026-11-21)

Placeholder shell only (no DB, no Firebase). Profile APK, Samsung Galaxy Note10 (SM-N970F),
Android 12. `adb shell am start -W -S` after `am force-stop`, `TotalTime` in ms.

| Condition | Samples (ms) | Typical |
|---|---|---|
| First launches after a fresh install | 1303, 1287, 1300, 1319 (one outlier: 3260) | ~1.3 s |
| Steady state (later launches) | 478, 461, 459, 453, 455 | ~0.46 s |

`flutter run --profile --trace-startup`: engine enter → first frame rasterized 1063 ms
(framework init 77 ms, first frame built 96 ms).

Target is < 2 s. Re-measure the same way when FND-03 (Drift open + seed) and AUTH-01 (Firebase
init) land, since both add startup work. iOS not yet measured (needs a Mac).

### FND-03 device numbers (2026-11-21, Note10, Android 12)

| Measure | Result | Target |
|---|---|---|
| First-launch catalog import (876 exercises, debug build) | 495 ms, off the UI isolate | doesn't block first frame |
| Exercise search, 200 mixed queries (debug build) | p50 3.6 ms · p95 22.4 ms · max 27.7 ms | p95 < 100 ms |
| Cold start, first launch after install (profile, import running) | 1565 ms | < 2 s |
| Cold start, later launches (profile) | 487–528 ms (was ~460 ms before the DB) | < 2 s |

The search numbers came from an in-memory DB on a debug build. The integration test now opens a
file DB on a background isolate, like the app does; re-run it on a profile build next time a
device is attached.

### NFR-01 cold start, full app (2026-12-02, Note10, Android 12)

Dev flavor, profile APK, signed in with real data, lands on a loaded Home. Same method as above.

| Measure | Result | Target |
|---|---|---|
| Cold start, later launches (`TotalTime`) | 1715, 1670, 1663, 1729, 1623, 1664, 1674 ms (~1.67 s) | < 2 s |
| `--trace-startup` | framework init 196 ms · first frame built 211 ms · first frame rasterized 1157 ms | — |

Passes, with ~0.3 s headroom. Dart work is quick; most of the time is engine start and the
first raster. Re-measure if a slice adds startup work.
