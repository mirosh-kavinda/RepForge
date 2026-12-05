# NTF-01: tasks

Plan: ./plan.md · One commit `NTF-01: …` after T12 (no per-task commits).

- [x] T1 `NotificationLog` table, schema 17 + migration; `DriftNotificationLog` (sync planned, centre, unread, mark read, prune 30 days); prefs in `app_meta` — test: `test/features/notifications/data/drift_notification_log_test.dart`, prefs round-trip (AC6, AC7)
- [x] T2 (parallel) Quiet hours: `afterQuiet`, midnight span, start = end off — test: `test/features/notifications/domain/quiet_hours_test.dart` (AC4, edges)
- [x] T3 (parallel) `weekReport` for a Mon–Sun week: done / planned, volume and change, PRs, streak, weight change — test: `test/features/notifications/domain/week_report_test.dart` (AC2, AC3)
- [x] T4 `planNotifications`: reminders (from SET-01 `buildReminders`), next streak nudge with projected streak, next Monday's report, quiet hours, cap of 2, drop what no longer applies — test: `test/features/notifications/domain/notification_planner_test.dart` (AC1, AC2, AC4, AC5, edges)
- [x] T5 `Notifier` port + `LocalNotifier` (channel per type, id blocks, serial replace); remove `LocalWorkoutReminder` — test: analyze; fake notifier in `test/features/notifications/fake_notifier.dart`
- [x] T6 `notificationScheduler` replaces `reminderScheduler`: re-plans on prefs, cycle, day records, sessions, resume; writes log; SET-01 tests moved — test: `test/features/notifications/data/notification_scheduler_test.dart` (AC1, AC2, AC6, AC9; SET-01 AC8)
- [x] T7 Rest timer type off → no rest notification, in-app timer unchanged — test: rest alarm / rest bar test "AC6 rest timer off" (AC6)
- [x] T8 Notifications settings screen + Settings row; permission ask, blocked notice — test: `test/features/notifications/presentation/notifications_settings_screen_test.dart` (AC6, AC8)
- [x] T9 Centre screen + Home bell with unread count; open marks read; entry tap routes — test: `test/features/notifications/presentation/centre_screen_test.dart` (AC7, AC8)
- [x] T10 Weekly report screen (swipe weeks), route `/report/:week`, Progress link, notification tap payload — test: `test/features/notifications/presentation/week_report_screen_test.dart` (AC3)
- [x] T11 Sign-out cancels scheduled notifications and clears the centre; docs/architecture.md (NotificationPrefs phone only, notifications section) — test: scheduler test "edge sign-out" (edges)
- [ ] T12 Run spec-reviewer against spec.md; fix gaps; set NTF-01 Done (manual: nudge, quiet-hours delay, report tap on a phone) — reviewed; gaps fixed (no-cycle weekly report, rest alerts off mid-rest, quiet-hours hint, skip/move/rest-today and cap tests, no body data in text, tabular figures, centre permission re-check); AC9 time-zone wording amended in the spec; Done waits on the manual phone check
- [x] Fix (2026-12-05, N1 and N6 of the usability review): first weigh-in shows the weight;
      planned at a rolling cycle's pace from its first day (AC3 amended); reviewed, fixed: pace
      only from the active cycle's own first day, halves round down, spoken first weight;
      untested by hand: owner checks the report and Home's week stat on the phone
- [x] Fix (2026-12-05, N11 of the usability review): the settings screen is titled "Notification settings"; untested by hand
- [x] Fix (2026-12-05, review round 3 R12, AC1 wording): the streak nudge reads "<workout> day not done yet", apart from a left-open workout; the centre keeps sent items by design (AC7); test strings follow; si/ta drafts already say "remaining"; untested by hand
