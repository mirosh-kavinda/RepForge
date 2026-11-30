# GOL-02: plan

Spec: ./spec.md (Approved)
Status: Approved

## Approach

A new synced `goal_check_ins` table holds one row per goal per local week, written by a
recorder provider (like GOL-01's settler) that runs whenever the app process runs. Each row
freezes GOL-01's `goalStatus` as of the end of that Sunday. Drift is worked out on read by a
pure rule over the two latest check-ins. A new `goal` notification type goes through NTF-01's
planner, so quiet hours, the centre and the toggle work as for the other types.

## Files

| Path | New / changed | Purpose |
|---|---|---|
| `lib/data/local/app_database.dart` | changed | `GoalCheckIns` table + index on `goal_id`; schema 18 → 19 (AC10) |
| `lib/features/goals/domain/goal_check_in.dart` | new | `GoalCheckIn`: id, goalId, week (Monday), value?, projectedOn?, reason? (notEnoughData / notOnTrack), pace?, createdAt |
| `lib/features/goals/domain/goal_check_in_repository.dart` | new | port: `watchFor(goalId)` and `watchAll()` (per goal), newest first; `record(list)` skips weeks already there |
| `lib/features/goals/domain/check_in_rules.dart` | new | `checkInWeek(now)`, `dueCheckIns(goals, existing, histories, now)`, `checkInFor(goal, history, week)`, `drift(older, newer)` → `Drift?` (later N weeks / fell behind), `becameDrifting(checkIns)`, `changeSince(current, last)` (AC1, AC3, AC4, AC6, AC9, edges) |
| `lib/features/goals/data/drift_goal_check_in_repository.dart` | new | Drift + `SyncedWriter`, all of a run's rows in one transaction; duplicates for a (goal, week) collapse to the earliest on read (AC1, AC10) |
| `lib/features/goals/data/providers.dart` | changed | repository, `goalCheckIns`, `goalCheckInsOf(goalId)`, `goalDriftOf(goalId)`, `goalCheckInRecorder`, `goalsNewlyDrifting` (AC1–AC6) |
| `lib/features/goals/presentation/goals_screen.dart` | changed | row: change since last check-in, Drifting badge, Check-ins action (AC2, AC3, AC5) |
| `lib/features/goals/presentation/drift_badge.dart` | new | "Drifting" + reason in words + Adjust deadline / Edit target, 48 dp; shared by row and Home card (AC5) |
| `lib/features/goals/presentation/goal_card.dart` | changed | badge on Home's goal card (AC5) |
| `lib/features/goals/presentation/goal_check_ins_screen.dart` | new | list newest first: week, value in display unit, projected date or reason, pace (AC2) |
| `lib/features/goals/presentation/goal_form_screen.dart` | changed | `focus` (deadline / target): opens the date picker or focuses the target field (AC5, AC8) |
| `lib/features/goals/presentation/goal_text.dart` | changed | drift reason, change since, check-in wording |
| `lib/features/notifications/domain/notification_log.dart` | changed | `NotificationType.goal`; optional `subject` (goal id) in `key` (AC6) |
| `lib/features/notifications/domain/notification_prefs.dart` | changed | `goalOn` (default on) (AC7) |
| `lib/features/notifications/domain/notification_planner.dart` | changed | `goalAlerts` input → one `goal` entry each, quiet hours applied, outside the daily nudge cap (AC6) |
| `lib/features/notifications/data/drift_notification_prefs.dart` | changed | `notif.goal.on` |
| `lib/features/notifications/data/local_notifier.dart` | changed | `goal_alert` channel, ids 4300–4399 |
| `lib/features/notifications/data/l10n_notification_texts.dart` | changed | `goalTitle(liftName?)`, `goalBody()` |
| `lib/features/notifications/data/providers.dart` | changed | scheduler maps `goalsNewlyDrifting` to `GoalAlert`s (with the lift name) |
| `lib/features/notifications/presentation/centre_screen.dart` | changed | icon for goal alerts |
| `lib/features/settings/presentation/profile_screen.dart` | changed | Notifications row counts goal alerts (5 types) |
| `lib/features/notifications/presentation/notifications_settings_screen.dart` | changed | "Goal alerts" switch (AC7) |
| `lib/data/sync/sync_codecs.dart`, `lib/data/sync/restore.dart` | changed | `goalCheckIn` codec, `goalCheckIns` collection in restore (AC10) |
| `lib/main.dart` | changed | listen to `goalCheckInRecorder` at start (AC1) |
| `lib/app/router.dart` | changed | `/progress/goals/:id/check-ins`; `?focus=` on edit |
| `lib/app/l10n/app_en.arb` | changed | strings |
| `docs/architecture.md` | changed | GoalCheckIn entity row and design note |

## Data

- `goal_check_ins` (+ `SyncedTable`): goal_id, week (UTC midnight of the week's local
  Monday), value (kg, nullable: no data yet), projected_on (nullable), reason (text,
  nullable), pace (text, nullable), created_at. Index `goal_check_ins_goal (goal_id, week)`.
  Migration 18 → 19 creates both.
- Outbox entity `goalCheckIn`, op create only; Firestore `users/{uid}/goalCheckIns/{id}`
  (inside the existing owner rule). Restore lists it after `goals`. `LocalDataWiper` clears
  it by default.
- `app_meta` `notif.goal.on` (phone only, like the other notification prefs).

## Key decisions

- **What a check-in freezes (AC1).** `goalStatus(goal, history up to that Sunday, Sunday)`,
  so the row describes the week just ended, not Monday's data, and is the same whatever day
  the app first runs. Pace: On pace / Behind / Deadline passed / none, as GOL-01.
- **When (AC1, edges).** `goalCheckInRecorder` watches goals, their histories, `todayProvider`
  and the resume tick. For each active goal created before this local Monday with no
  check-in for last week, it records one. Only last week: missed weeks are never filled in.
  Listened in `main.dart`, so any run of the process (opened, or kept alive in the
  background) records it. Week = local Monday–Sunday from `weekStart`.
- **One per goal per week (AC1, NFR-10).** Checked before writing, written in one transaction;
  ids are UUID v7. Two phones offline in the same week can each make one; reads keep the
  earliest per (goal, week), so the history and drift never double count.
- **Drift (AC4, edges).** `drift(older, newer)`: (a) both projected and newer ≥ 14 days later
  → `later(weeks: days ~/ 7)`; else (b) older On pace and newer Behind → `fellBehind`.
  Drifting = the two latest check-ins meet a rule; recomputed on read, so it clears at the
  next check-in that doesn't (AC4) and survives edits until then (AC8).
- **Change since last check-in (AC3).** Live current value minus the latest check-in's value,
  compared at display precision: "+2.0 kg", "−0.6 kg" or "No change"; hidden when either is
  missing.
- **Alert (AC6).** `goalsNewlyDrifting`: active goals whose latest check-in is last week's
  (or the week before's, so a quiet-hours delay past Sunday midnight survives) and
  `becameDrifting` (latest pair drifts, the pair before didn't or there was none). Each is a
  planned `goal` notification at `afterQuiet(max(checkedAt, now) + 1 min)`, key
  `goal:<goalId>:<week>`, target Goals, title "Your Bench Press goal is drifting" / "Your
  body-weight goal is drifting", no numbers. It is planned until the log holds that key with
  its time passed (`shownKeys`), so a late planner run still sends it; one per goal per week.
- **Restore (AC1, AC10, review).** The recorder does nothing while a backup is offered or
  being restored: the history is partial then, and a frozen check-in would stay wrong.
- **Toggle (AC7).** `goalOn` only filters the planner; the recorder and badges ignore it.
- **Adjust buttons (AC5, AC8).** Push `goalEdit(id)` with `focus=deadline|target`; the form is
  GOL-01's, with its live projection.
- **Achieved / deleted (AC9).** The recorder and `goalAlerts` skip inactive goals; check-ins
  are never deleted with the goal, so Undo brings them back.
- **Offline (AC11).** All reads and writes are Drift; sync is the outbox as usual.

## Packages

- None new.

## Error handling

- A failed record is retried on the next run (the check-in is still missing). A failing
  history skips that goal for this run. The badge and change line hide on error; Goals still
  shows.

## Test strategy

| AC | Test file | Kind |
|---|---|---|
| AC1, AC3, AC4, AC6 (becameDrifting), AC9, edges | `test/features/goals/domain/check_in_rules_test.dart` | unit |
| AC1, AC10, schema | `test/features/goals/data/drift_goal_check_in_repository_test.dart`, `app_database_test.dart` "v18 -> v19" | unit |
| AC1, AC9 recorder | `test/features/goals/data/goal_check_in_recorder_test.dart` | unit |
| AC6, AC7 | `test/features/notifications/domain/notification_planner_test.dart` (goal alerts, quiet hours, toggle) | unit |
| AC6 | `test/features/notifications/data/notification_scheduler_test.dart` (fake notifier) | unit |
| AC10 | `test/data/sync/sync_codecs_test.dart` round trip, restore list | unit |
| AC2, AC3, AC5, AC8, AC9, NFR-06 | `test/features/goals/presentation/goal_drift_test.dart` (Goals row, check-ins screen, Home card, form focus) | widget |
| AC7 | `test/features/notifications/presentation/notifications_settings_screen_test.dart` | widget |

## Risks

- The app has no OS background task (SYN-01 syncs in process), so "in the background" means
  the process is alive; a phone that doesn't run the app on a week skips it, as the spec
  allows.
- An alert planned for quiet hours depends on the phone delivering a scheduled notification
  hours later (as the weekly report does). Manual check on a phone needed.
- Adding a fourth notification type touches NTF-01's planner and notifier; its tests extend.
