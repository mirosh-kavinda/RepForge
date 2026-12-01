# Architecture

Feature-first Clean Architecture with an offline-first data layer. The UI never waits on the
network; Firebase is the backup and cross-device copy.

```
presentation (screens, widgets, Riverpod controllers)
        │
domain   (entities, use cases, repository interfaces)  ← pure Dart
        │
data     (repository impls) ──► local: Drift (SQLite + FTS5)  ──► outbox
                                         ▲                         │
                              pull on sign-in / resume / 6 h       ▼
                                  remote: Firestore + Storage ◄── sync engine (workmanager)
```

Every write lands in Drift and adds an outbox row **in the same transaction**. The sync engine
pushes outbox rows when online and pulls remote changes on sign-in, app resume and every 6 h.
The outbox table exists from FND-03; the sync engine that drains it ships in SYN-01 (P3).

## Packages

| Concern | Package |
|---|---|
| State + DI | flutter_riverpod, riverpod_generator |
| Navigation | go_router (bottom-nav shell: Home, Schedule, Library, Progress, Profile) |
| Local DB | drift (SQLite) with FTS5 |
| Models | freezed, json_serializable |
| Firebase | firebase_auth, cloud_firestore, firebase_storage, firebase_messaging, firebase_crashlytics, firebase_analytics, firebase_app_check |
| Notifications | flutter_local_notifications, timezone |
| Share sheet | share_plus (LOG-05 summary image, SYN-03 export zip) |
| Zip | archive (SYN-03 export) |
| Background | workmanager |
| Charts | fl_chart |
| Connectivity | connectivity_plus |
| Images / SVG | cached_network_image, flutter_svg |
| Camera / photos | camera (live preview for the ghost overlay), image (thumbnails), path_provider |
| Testing | flutter_test, mocktail, integration_test |

## Folder layout

```
lib/
  app/            app.dart, router, shell, widgets (app-wide), theme (brand tokens), l10n
  core/           result types, errors, utils
    metrics/      pure Dart formulas (FND-04)
  data/
    local/        drift database, DAOs, migrations
    remote/       firestore + storage data sources
    sync/         outbox, sync engine, conflict policy
  features/
    auth/ onboarding/ schedule/ workout/ logger/ library/
    body/ progress/ goals/ notifications/ settings/
    home/                      presentation only: composes other features' providers
      <feature>/domain/        entities, use_cases, repo interface
      <feature>/data/          repo implementation
      <feature>/presentation/  screens, widgets, controllers
assets/
  exercises/seed.json         built by tool/build_exercise_seed.dart
  illustrations/*.svg         recoloured from RfColors by lib/app/widgets/rf_art.dart
specs/            one folder per requirement ID
test/             mirrors lib/ ; acceptance tests named <ID>_test.dart
tool/             build scripts (exercise seed pipeline)
```

## Data model

Same entities locally (Drift) and in Firestore under `users/{uid}`. Every record: `id`
(UUID v7, made on device), `updatedAt`, `deletedAt` (soft delete), `syncState`.

| Entity | Firestore path | Key fields |
|---|---|---|
| UserProfile | users/{uid} | name, sex, birthYear, heightCm, units, activityLevel, goalType, timezone, defaultRestSec, barKgMetric / barKgImperial, platesMetric / platesImperial (kg) |
| Exercise (catalog) | catalog/exercises/{exId} (read-only) | name, primaryMuscles[], secondaryMuscles[], equipment, level, category, mechanic, force, instructions[], images[] |
| CustomExercise | users/{uid}/customExercises/{id} | same as Exercise |
| WorkoutTemplate | users/{uid}/templates/{id} | name, exercises[{exId, order, sets, repMin, repMax, targetKg, restSec, supersetGroup}] |
| Schedule | users/{uid}/schedules/{id} | name, mode (rolling/weekdays), cycle[{dayIndex, templateId or REST}], startDate, active |
| ScheduleDay | users/{uid}/scheduleDays/{id} (doc id settled in SYN-01) | cycleId, date, dayId (cycle row), dayIndex, status (done/missed/rest/planned/skipped/unplannedRest/moved), workoutId (when not the row's own), linkedDate (other date of a Move), sessionId (LOG-05) |
| WorkoutSession | users/{uid}/sessions/{id} | templateId, startedAt, endedAt, note, exercises[{…, note?, marks?}], sets[{exerciseId, setNo, kg, reps, seconds, isPr, kind (working / warmUp / drop), toFailure}] |
| BodySnapshot | users/{uid}/bodySnapshots/{id} | date, weightKg, waistCm, neckCm, hipCm, bodyFatPct, bmi, lbmKg, ffmi, bmr, tdee |
| PersonalRecord | users/{uid}/records/{exId} | bestE1rm, bestSet{kg, reps}, bestVolume, achievedAt |
| Goal | users/{uid}/goals/{id} | type (strength / bodyWeight), exerciseId?, startValue, targetValue (kg), deadline?, pinned, createdAt, achievedAt? |
| GoalCheckIn | users/{uid}/goalCheckIns/{id} | goalId, week (Monday), value?, projectedOn?, reason?, pace?, createdAt |
| NotificationPrefs | phone only (`app_meta` `notif.*`, NTF-01) | per-type on/off, streak nudge time, quiet hours; not synced |
| ProgressPhoto | phone only (`progress_photos` + files, BOD-02); not synced | date, takenAt, pose, fileName, thumbName |

Design choices:
- Sets are embedded in the session document; while a workout runs, sets live only in Drift.
  Locally (WKT-02, LOG-01): `workout_sessions` holds the workout with a JSON copy of its rows
  (ended_at null while in progress) and `session_sets` its sets. The first outbox row is the
  session's create on Finish, in the same transaction that marks the cycle day done.
- Rest timer (LOG-03): the running or paused rest is `workout_sessions.rest` (JSON end time or
  time left), local only. One local notification (`RestAlarm` port over
  flutter_local_notifications, scheduled in UTC) is replaced on every change and cancelled on
  Finish / Discard.
- Progress (PRG-01): `progress_rules.dart` builds chart series from finished sets and body
  snapshots for a range (e1RM and volume from `lib/core/metrics`); charts are `fl_chart`, each
  hidden from screen readers behind a text summary. The chosen exercise lives in `app_meta`.
- Settings (SET-01): units, default rest, bar and plates live on the synced profile (plates
  in kg, one list per unit system); theme and the workout reminder stay in `app_meta`. The
  plate solver works in the display unit. One `LocalNotifications` holds the plugin for the
  rest timer (id 3001) and reminders (4000–4013) so neither replaces the other's tap handler;
  `reminderScheduler` re-schedules the next 14 planned training days on every change.
- Goals (GOL-01): `goals` stores only what the user set; current value, progress, projection
  and pace are worked out on read (`goal_rules.dart`, with `bestE1rm` and `projectGoal`). A
  settler provider (listened on Home and Goals) writes `achievedAt` once data reaches the
  target; pinning clears the other pins in one transaction.
- Goal check-ins (GOL-02): `goal_check_ins` (synced, create only) holds one row per goal per
  local week, written by `goalCheckInRecorder` (listened in `main.dart`) on the first run on
  or after a Monday. Each freezes `goalStatus` as of that Sunday; missed weeks are never
  filled in. A week already recorded is skipped; a duplicate from another phone collapses to
  the earliest on read. Drift is worked out on read from the two latest (`check_in_rules`).
  A goal that became drifting gets one `goal` notification through the NTF-01 planner (key
  `goal:<goalId>:<week>`, ids 4300+), planned a minute after the check-in (or after now)
  until the log shows it; `notif.goal.on` turns it off. No check-ins while a restore is offered
  or running.
- Adherence (PRG-02): `adherence_rules.dart` reads every cycle's day records (no new table):
  one status per date up to today (the active cycle's wins on a shared date), today from its
  record or else its row (training = pending, rest = rest). Dates with no record are absent, so
  they neither count nor break a streak. Home's streak chip and the Progress card share it.
- Body Snapshot (BOD-01): `body_snapshots` stores the inputs and every result (JSON, from
  `lib/core/metrics` via `computeBodyResults`) together; one row per calendar day, replaced on
  re-save. Onboarding rows have no results and are worked out on view, never stored back.
- Custom exercises (EXL-03): `custom_exercises` (synced, soft delete). `exerciseCatalogProvider`
  returns a combined repository (catalog FTS + custom matched in Dart), so every screen sees
  both; `byId` also finds deleted custom ones so old workouts keep their names.
- Exercise pictures (EXL-02): only paths are in the catalog; the detail loads them from the
  pinned Free Exercise DB commit on GitHub and `cached_network_image` keeps them on disk, so
  a picture needs a connection once. The Library and the picker share one search path.
- Finish summary (LOG-05): built on device from the finished workout, the previous one of the
  same template (`workout_sessions_template_ended` index) and each exercise's last sets. The
  note is `workout_sessions.note`; it rides in the queued Finish create, and once that has
  synced each changed save is one outbox `update`. Share renders the summary card to a PNG behind a `SummaryShare` port.
  One Firestore write per finished workout (NFR-10), plus one per note change after it synced.
- Progress photos (BOD-02): phone only. `progress_photos` rows are written directly (never the
  outbox), so sync and restore never see them; the JPEG and a 320 px thumbnail live in app
  support `photos/`, which Android Auto Backup excludes. Files are written (tmp + rename) before
  the row; delete soft-deletes the row and removes both files; `LocalDataWiper` deletes the
  folder after the rows. The camera is a `PhotoCamera` port in `body/data/` (it hands back a
  preview widget) over `camera`; the ghost is the last photo of the pose at 35 % in the
  preview's own box, flipped on the front lens. Compare stats use the snapshot within 7 days.
  The plugin's temp copy of each shot is deleted after reading (leftovers swept per run and on
  sign-out); rows whose file is gone (database restored by the phone's backup) are hidden per run.
- Sets per muscle (PRG-03): nothing stored. `muscle_rules.dart` counts finished sets (1 per
  primary muscle, ½ per secondary) for a window of workout dates, rolls them into six groups
  and picks the focus tip; `muscleSetsInProvider(from, to)` looks muscles up through the
  combined catalog. One `MuscleSection` (bars, front/back `CustomPainter` figures, legend, one
  screen-reader summary) serves the Progress card (last 7 days) and the weekly report.
- Set types (LOG-04): `session_sets.kind` and `to_failure`; a set not logged yet keeps its
  chosen kind in its row's `marks`. Every stat builds metric sets through `forVolume` (warm-ups
  out) or `forStrength` (only working sets), so PRs, e1RM, goals and Ghost targets see working
  sets, and volume and sets per muscle add drop sets. Exercise notes live on the workout's row
  copy; "Last time" reads the latest finished workout with a note. Old backups default to
  working.
- Records and stats are derived on device; cached in Firestore only to speed up restore.
- `scheduleDays`: one per (cycle, date), since a cycle switched to today has its own today;
  indexed by date so a month is one range query. Passed dates are written as missed / rest.
- Weekday mode (SCH-03): `cycle[]` has exactly 7 rows stored Monday first, so row i is ISO
  weekday i + 1 whatever the locale; screens only rotate the order to the locale's first day.
- Day actions (SCH-04) are today's `scheduleDays` record: `planned` is a swap, Train today or
  moved-in workout not done yet; Undo steps back one state; a Move writes both dates at once.

## Sync rules

1. Write locally + outbox row `(entity, id, op)`.
2. Online: worker pushes outbox in batches ≤ 500, clears on success, exponential backoff on failure.
3. Pull on sign-in, resume, every 6 h: per collection, documents whose server-set
   `syncedAt` is at or after the last pull (per account). Never device time: a phone back
   after 30 days offline writes old `updatedAt` values that a device-time cursor would skip.
4. Conflicts: last-write-wins by `updatedAt`, except sessions (append-only, never overwritten).
5. Restore on a new phone (SYN-02) = the same pull, in order and in pages of 200: profile,
   cycles, templates, goals, custom exercises first (Home works), then schedule days,
   sessions, body snapshots. The cursor is (syncedAt in µs, doc id), saved per page, so a
   stop resumes without duplicates. Per account, `restore.<uid>` in `app_meta` is offered /
   restoring / done / fresh; pull waits while offered; push waits only until the first pull has looked for a backup. Start fresh moves
   every cursor past the backup. Stats are derived on the phone from the restored rows.
6. (SYN-01) Codecs in `lib/data/sync/sync_codecs.dart` turn each synced row into a document
   with Drift's JSON (dates as epoch ms, read back as UTC); `syncState` and LOG-03's running
   rest stay home. A session document embeds its sets (ordered by loggedAt, then id). Collections: `profile`, `bodySnapshots`,
   `workoutTemplates`, `cycles`, `scheduleDays`, `sessions`, `customExercises`, `goals`.
7. Push coalesces the outbox per (entity, id), sends in seq order in all-or-nothing batches,
   and deletes the outbox rows only after the commit; a row is marked synced only if its
   stored `updated_at` is unchanged. A batch the rules refuse is retried one document at a
   time and the refused one is set aside (`sync.setAside.<entity>.<id>`), so it can't block
   the queue. Pull applies a document only when it is newer than the local row (an unsent
   local change is never overwritten), skips one it can't read, and a failed pull never stops
   the push. A finished session on the phone takes only its note, effort and deletion from the cloud.
   Two phones' records for the same (cycle, date): the newer one keeps the key.
8. Runs only for `AuthUser.canBackUp`; guests queue from the first launch, so signing in
   uploads everything. With body backup off, snapshots stay queued and the profile goes up
   without sex, birth year, height and activity; turning it on re-queues the profile.
9. Status lives in `app_meta`: `sync.backedUpAt`, `sync.error`,
   `sync.pulledAt.<uid>.<collection>`. Firestore's own offline cache is off (Drift is the
   store); a commit times out after 30 s as offline. A run stops writing once the signed-in
   account changes. Rules make a finished session append-only (note, effort, deletion and
   `syncedAt` may change).

```
match /users/{uid} { allow read, write: if isOwner(uid); }
match /users/{uid}/{collection}/{id} {
  allow read, create, delete: if isOwner(uid);
  allow update: if isOwner(uid) && (collection != 'sessions' || not finished ||
    only note / updatedAt / deletedAt / syncedAt change);
}
match /users/{uid}/{collection}/{id}/{sub}/{rest=**} { allow read, write: if isOwner(uid); }
match /catalog/{document=**} {
  allow read: if request.auth != null;
  allow write: if false;
}
```

## Metrics (lib/core/metrics, FND-04)

w = weight kg, h = height cm, a = age years. All results are labelled as estimates.

- BMI = w / (h/100)²
- Body fat % (US Navy, cm) — male: 495 / (1.0324 − 0.19077·log10(waist − neck) + 0.15456·log10(h)) − 450;
  female: 495 / (1.29579 − 0.35004·log10(waist + hip − neck) + 0.22100·log10(h)) − 450
- LBM = w × (1 − BF%/100); FFMI = LBM / (h/100)²
- BMR Mifflin–St Jeor = 10w + 6.25h − 5a + s (s = +5 male, −161 female); Katch–McArdle = 370 + 21.6·LBM when BF known
- TDEE = BMR × activity (1.2 / 1.375 / 1.55 / 1.725 / 1.9); cut −20 %, maintain, lean bulk +10 %; protein 1.6–2.2 g/kg
- e1RM (Epley) = w × (1 + reps/30); sets > 12 reps excluded
- Volume = Σ weight × reps over working sets (warm-ups excluded)
- Adherence % = completed training days ÷ planned training days
- Cycle streak = walk back from today: done and rest extend it, skipped, unplanned rest and
  moved are neutral, a missed training day ends it; today not yet done never breaks it
  (FND-04 AC8). Best streak = the longest such run in all history (PRG-02)
- Goal projection = linear regression over last 4–8 weeks; finish = where the line meets target
- Ghost target = last set + 2.5 kg if all reps hit top of range, else same weight + 1 rep

## Notifications (NTF-01)

Local only (no FCM in MVP), scheduled on the phone, so they work offline.
- One pure planner (`features/notifications/domain/notification_planner.dart`) turns the
  cycle, day records, workouts, settings and the clock into every notification to come:
  SET-01 workout reminders (14 days), the next streak nudge (the next open training day,
  with today's streak plus the rest days before it), and next Monday 08:00's report of the
  week before. Quiet hours (default 22:00–06:00) delay them; a nudge pushed past its own day
  is dropped; at most 2 nudges a day. The rest timer (LOG-03) never goes through it.
- `notificationScheduler` re-runs the planner on any change (and on resume, for time zones)
  and replaces everything scheduled: one Android channel per type, fixed UTC instants.
  Signed out, it cancels all.
- The centre (screen 21) is a phone-only `notification_entries` table of what was planned;
  an entry shows once its time has passed (the phone can't report delivery), kept 30 days,
  wiped on sign-out. A re-plan replaces future entries and never touches past ones.
- Taps carry a route as payload (`/home`, `/report/<monday>`).

## Crash reports (NFR-09)

`lib/data/crash`: `CrashReporter` catches uncaught errors from before `runApp` and holds them until
the `app_meta` choice (`crash.reports`, kept through a wipe) is read. Reports carry the error's type
and stack only, never its message. Native collection is off until Dart turns it on.

## Data export (SYN-03)

`features/export` reads every live record straight from Drift (`DriftExportReader`; finished
workouts only, no soft-deleted rows, no phone-only state), then builds one CSV per kind plus
`repforge.json` (format version 1, values as stored) in a worker isolate and zips them to
`<temp>/exports/repforge-export-YYYY-MM-DD.zip`. The file is deleted once the share sheet
closes. A new synced table must be added to the reader and `exportFiles` by hand. Progress
photos, the notification log and app_meta are never exported.
