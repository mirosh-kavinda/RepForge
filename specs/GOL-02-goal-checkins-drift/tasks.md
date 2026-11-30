# GOL-02: tasks

Plan: ./plan.md · One commit `GOL-02: …` after T9 (no per-task commits).

- [x] T1 `goal_check_ins` table + index, schema 18 → 19; `GoalCheckIn` model; `GoalCheckInRepository` port + `DriftGoalCheckInRepository` (record in one transaction with outbox creates, watchFor newest first, watchAll, a week already there skipped, earliest kept per (goal, week)) + fake — test: `app_database_test.dart` "v18 -> v19", `test/features/goals/data/drift_goal_check_in_repository_test.dart` (AC1, AC9, AC10)
- [x] T2 `check_in_rules.dart`: checkInWeek, checkInFor (status as of Sunday), dueCheckIns (active, created before this Monday, last week only), drift (a) / (b), becameDrifting, changeSince — test: `test/features/goals/domain/check_in_rules_test.dart` (AC1, AC3, AC4, AC6, AC9, edges) (parallel with T1)
- [x] T3 Sync: `goalCheckIn` codec, `goalCheckIns` in restore — test: `test/data/sync/sync_codecs_test.dart` round trip + restore order (AC10)
- [x] T4 Providers: repository, `goalCheckIns`, `goalCheckInsOf`, `goalDriftOf`, `goalCheckInRecorder` (listened in `main.dart`), `goalsNewlyDrifting` — test: `test/features/goals/data/goal_check_in_recorder_test.dart` (AC1, AC6, AC9, AC11)
- [x] T5 Notifications: `NotificationType.goal` + key subject, `goalOn` pref (`notif.goal.on`), planner goal entries with quiet hours, notifier channel / ids 4300+, texts, scheduler maps `goalsNewlyDrifting` — test: `notification_planner_test.dart` "goal alerts", `notification_scheduler_test.dart`, `drift_notification_log_test.dart` prefs case (AC6, AC7)
- [x] T6 Goal check-ins screen + route; Check-ins row action — test: `goal_drift_test.dart` "AC2 …" (AC2)
- [x] T7 Goals row change-since line + `DriftBadge` on row and Home card; form `focus=deadline|target` — test: `goal_drift_test.dart` (AC3, AC5, AC8, AC9)
- [x] T8 "Goal alerts" switch in Notifications settings; NFR-06 pass (200 %, 48 dp, semantics, tabular figures); docs/architecture.md — test: `notifications_settings_screen_test.dart` "goal alerts", NFR-06 cases in `goal_drift_test.dart` (AC7)
- [x] T9 Run spec-reviewer against spec.md; fix gaps (no check-ins during a restore; alert planned until shown, also for the week before; tests for deleted goals, cap, shown keys); set GOL-02 Done
