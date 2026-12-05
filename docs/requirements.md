# Requirements index and traceability

Every requirement ID gets a spec folder `specs/<ID>-<slug>/` when its slice starts.
Update **Status** as a slice moves: `—` (not started) → `Spec` → `Planned` → `Building` → `Done`.

Phases: P1 Foundations (wk 1–2) · P2 Core MVP (wk 3–8) · P3 Sync + beta (wk 9–10) · P4 v1.1 (wk 11–14).
Screen numbers refer to the design canvas (see [design.md](design.md)).

## Foundation slices (engineering, no product ID in the source spec)

| ID | Slice | Phase | Status |
|---|---|---|---|
| FND-01 | Project bootstrap: Flutter app, folder layout, lint, CI | P1 | Done |
| FND-02 | Theme and brand tokens (`RfColors`, type, spacing, core widgets) | P1 | Done |
| FND-03 | Local database, outbox table, exercise catalog seed + FTS search | P1 | Done |
| FND-04 | Metrics package (BMI, BF %, LBM, FFMI, BMR, TDEE, e1RM, volume) | P2 | Done |

## Functional requirements

| ID | Requirement (short) | Priority | Phase | Screens | Status |
|---|---|---|---|---|---|
| AUTH-01 | Google / Apple / email sign-in, guest mode, guest data migrates | MVP | P1 | 09, 09b | Building |
| ONB-01 | 60-second onboarding (goal, level, units, sex, birth year, height, weight) | MVP | P2 | 08, 10–12 | Done |
| SCH-01 | Create rolling cycle of 1–14 days, each a template or Rest | MVP | P2 | 03, 12, 18 | Done |
| SCH-02 | Cycle rolls forward from last completed day | MVP | P2 | 01, 15 | Done |
| SCH-03 | Optional weekday-locked mode | MVP | P2 | 03 | Done |
| SCH-04 | Swap, skip, move a day; unplanned rest; history kept | MVP | P2 | 17 | Done |
| SCH-05 | Calendar + cycle view, month loads < 300 ms with 2 yrs data | MVP | P2 | 03 | Done |
| WKT-01 | Workout template builder (sets, rep range, target, rest, supersets) | MVP | P2 | 13 | Done |
| WKT-02 | Start today's workout in one tap from Home | MVP | P2 | 01 | Done |
| WKT-03 | No duplicate starter workouts after a restore; workouts in the active cycle are marked | v1.1 | P4 | 13 | Building |
| LOG-01 | Log a set in ≤ 2 taps, prefilled from ghost; steppers | MVP | P2 | 02 | Done |
| LOG-02 | Ghost Set + suggested target; PR badge when beaten | MVP | P2 | 02 | Done |
| LOG-03 | Auto rest timer, notification + vibration, survives lock | MVP | P2 | 02 | Building |
| LOG-04 | Warm-up / drop sets, failure flag, notes | v1.1 | P4 | 02 | Done |
| LOG-07 | A workout left open asks before it goes on (finish as it was, or start again) | v1.1 | P4 | 01, 02 | Building |
| LOG-06 | Session effort on the summary, 1–5, optional | v1.1 | P3 | 16 | Building |
| LOG-05 | Finish summary: duration, volume, PRs, vs last session | MVP | P2 | 16 | Done |
| EXL-01 | 800+ exercise library, search < 100 ms offline | MVP | P1 (data) / P2 (UI) | 04 | Done |
| EXL-02 | Exercise detail: instructions, muscles, equipment, images, offline | MVP | P2 | 14 | Done |
| EXL-03 | Custom exercises, synced | MVP | P2 | 04, 14 | Done |
| BOD-01 | Body Snapshot form, all derived metrics saved at once | MVP | P2 | 05 | Done |
| BOD-02 | Progress photos with camera, ghost outline, compare | v1.1 | P4 | 20, 25 | Building |
| BOD-03 | Edit height, sex and birth year in Profile; missing-detail hints open it | v1.1 | P4 | 06, 23 | Building |
| PRG-01 | Progress dashboard: e1RM, best set, volume, body trends | MVP | P2 | 06 | Done |
| PRG-02 | Adherence stats + cycle streak (rest never breaks it) | MVP | P2 | 01, 06 | Done |
| PRG-03 | 7-day muscle heat map | v1.1 | P4 | 06, 22 | Done |
| GOL-01 | Personal goals with projected finish date | MVP | P2 | 07, 19 | Done |
| GOL-02 | Goal check-ins and drift alerts | v1.1 | P4 | 07, 01, 21 | Done |
| GOL-03 | Body-fat and habit (workouts done) goals | v1.1 | P3 | 07, 19 | Building |
| NTF-01 | Local notifications (streak nudge, weekly report), centre, per-type toggles, quiet hours | MVP | P3 | 15, 21, 22 | Building |
| SYN-01 | Offline-first, sync to Firebase; no loss after 30 days offline | MVP | P3 | 24 | Building |
| SYN-02 | Restore on a new phone; 2 yrs data < 30 s on 4G | MVP | P3 | 24 | Building |
| SYN-03 | Export CSV / JSON | v1.1 | P4 | 23 | Done |
| SET-01 | Settings: units, theme, rest default, plate calculator, reminders | MVP | P2 | 23 | Building |

## Design parity slices

| ID | Slice | Phase | Screens | Status |
|---|---|---|---|---|
| UI-01 | Illustrations; Home and rest day to the canvas; shared control fixes | P3 | 01, 08, 09, 15 | Done |
| UI-02 | Art on every screen; logger progress; grouped settings | P3 | 02–05, 10, 13, 14, 16, 18, 22, 23 | Done |
| UI-03 | Progress, Goals, Notifications, Backup to the canvas | P3 | 06, 07, 21, 24 | Done |
| UI-04 | One exercise at a time in the logger, full list one tap away | P3 | 02 | Building |
| UI-05 | Tablet layout: side rail, readable width, two columns on Home and Progress | P4 | all | Building |
| UI-06 | Control and graphic contrast ≥ 3:1 in both themes ([spec](../specs/UI-06-contrast-hardening/spec.md)) | P4 | all | Building |
| UI-07 | Home leads with one next step: Start above the list, secondary actions side by side ([spec](../specs/UI-07-home-next-step/spec.md)) | P4 | 01, 15 | Building |
| UI-08 | Progress puts the change next to the number, as an arrow chip ([spec](../specs/UI-08-progress-change-chips/spec.md)) | P4 | 06 | Building |
| UI-09 | Waiting, not missed: one carried-over line on Home; Progress leads with lifts | P4 | 01, 06 | Building |
| UI-10 | Home and logger polish: steady loading, next set open, quieter Finish, no "0 kg" ghost | P4 | 01, 02 | Building |
| UI-11 | Forms say units and why Save is off; Body card buttons stand alone; cycle days open the editor | P4 | 03, 05, 06, 19 | Building |
| IMG-01 | Every network image cached; account photo cleared on sign-out | P3 | 09b, 14, 23 | Done |
| DEL-01 | Delete my account and data (NFR-05); see roadmap "Next up" | P3 | 23 | Building |

## Non-functional requirements

Each NFR is verified inside the slices that touch it (named in their spec's "Constraints").

| ID | Area | Requirement | Verified by |
|---|---|---|---|
| NFR-01 | Performance | Cold start < 2 s mid-range Android; 60 fps; set write < 50 ms | FND-01 perf check, LOG-01 |
| NFR-02 | Offline | 100 % of logging, schedules, library, stats offline | every slice |
| NFR-03 | Reliability | Every set written locally immediately; sync retries with backoff | LOG-01, SYN-01 |
| NFR-04 | Security | Rules: owner-only `users/{uid}/**`; App Check; no health data in analytics | AUTH-01, SYN-01 |
| NFR-05 | Privacy | Data export, account deletion (Firestore + Storage) | SET-01, SYN-03 |
| NFR-06 | Accessibility | 48 dp targets, 200 % text, semantics labels, AA contrast both themes | FND-02, every UI slice |
| NFR-07 | Platforms | Android 8+ / iOS 15+, phone first | FND-01 |
| NFR-08 | Quality | ≥ 80 % unit coverage domain + metrics; widget tests logger + scheduler; sync integration test | CI gate (FND-01) |
| NFR-09 | Observability | Crash reports, on with an off switch (Building). Performance and Analytics: later (owner, 2026-12-01) | [NFR-09](../specs/NFR-09-crash-reports/spec.md) |
| NFR-10 | Cost | Free quotas to ~5k MAU: one write per finished workout | LOG-05, SYN-01 |
| NFR-11 | Localisation | English first; Sinhala and Tamil drafts, off (Building) | [NFR-11](../specs/NFR-11-translations/spec.md) |
