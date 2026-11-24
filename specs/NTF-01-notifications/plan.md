# NTF-01: plan

Spec: ./spec.md (Approved)
Status: Approved

## Approach

One pure planner in `features/notifications/domain/` turns the phone's state (cycle, day
records, sessions, settings, now) into the exact list of notifications to come: SET-01's
workout reminders, the next streak nudge, and next Monday's report, each moved out of quiet
hours and capped. A scheduler provider re-runs it on any change (as SET-01's reminder
scheduler does today, which it replaces) and hands the list to one local notifier and to a
phone-only log. The centre is that log, shown once each entry's time has passed.

## Files

| Path | New / changed | Purpose |
|---|---|---|
| `lib/features/notifications/domain/notification_prefs.dart` | new | `NotificationPrefs`: per type on/off, nudge time, quiet hours (start, end, on); defaults (AC6) |
| `lib/features/notifications/domain/quiet_hours.dart` | new | `inQuiet`, `afterQuiet(at)`, midnight span, start = end is off (AC4, edges) |
| `lib/features/notifications/domain/week_report.dart` | new | `WeekReport` for a Mon–Sun week: done, planned, volume, change vs week before, PRs, streak, weight change (AC2, AC3) |
| `lib/features/notifications/domain/notification_planner.dart` | new | `planNotifications(...)` → `List<PlannedNotification>` (type, key, at, title, body, target): reminders, streak nudge, weekly report; quiet hours, ≤ 2 nudges a day, drop what no longer applies (AC1, AC2, AC4, AC5) |
| `lib/features/notifications/domain/notifier.dart` | new | port: `allowed`, `request`, `replaceAll(list)`, `cancelAll`, `openSettings` |
| `lib/features/notifications/domain/notification_log.dart` | new | port: `sync(planned, now)`, `watchCentre(now)`, `watchUnread(now)`, `markAllRead(now)` (AC7) |
| `lib/features/notifications/data/local_notifier.dart` | new | flutter_local_notifications: one Android channel per type, ids per type block, serial replace (from `LocalWorkoutReminder`) |
| `lib/features/notifications/data/drift_notification_log.dart` | new | log table: upsert planned, delete future ones no longer planned, prune > 30 days (AC7) |
| `lib/features/notifications/data/drift_notification_prefs.dart` | new | prefs in `app_meta`, phone only |
| `lib/features/notifications/data/providers.dart` | new | prefs, log, notifier, `notificationScheduler` (replaces `reminderScheduler`), centre and unread streams, `weekReportProvider(weekStart)` |
| `lib/features/notifications/presentation/notifications_settings_screen.dart` | new | screen 23 sub-page: four switches, nudge time, quiet hours, blocked notice (AC6, AC8) |
| `lib/features/notifications/presentation/centre_screen.dart` | new | screen 21: entries, "New" + dot, empty state, blocked notice; marks read on open (AC7, AC8) |
| `lib/features/notifications/presentation/bell_button.dart` | new | Home app-bar bell with unread count in its label (AC7) |
| `lib/features/notifications/presentation/week_report_screen.dart` | new | screen 22: one week, swipe to the previous ones (AC3) |
| `lib/features/settings/data/local_workout_reminder.dart`, `domain/workout_reminder.dart` | removed | folded into the notifier; `reminderDays` and `ReminderPref` stay |
| `lib/features/settings/data/providers.dart` | changed | drop `reminderScheduler`, `buildReminders` moves to the planner |
| `lib/features/settings/presentation/profile_screen.dart` | changed | "Workout reminder" row becomes "Notifications" (summary of what's on) |
| `lib/features/logger/data/local_rest_alarm.dart` + its provider | changed | no notification when the rest timer type is off; in-app timer unchanged (AC6) |
| `lib/features/home/presentation/home_screen.dart` | changed | bell in the app bar |
| `lib/features/progress/presentation/progress_screen.dart` | changed | "This week" link to the report (AC3) |
| `lib/app/router.dart`, `lib/main.dart` | changed | `/notifications`, `/profile/notifications`, `/report/:week`; tap payload routing; scheduler listened at start |
| `lib/data/local/app_database.dart` | changed | `NotificationLog` table, schema 17 |
| `lib/app/l10n/app_en.arb` | changed | strings |

## Data

- `notification_log` (phone only, not synced, wiped on sign-out by `LocalDataWiper`'s
  default): `key` text PK (`<type>:<yyyy-mm-dd>`), `type`, `at` (UTC), `title`, `body`,
  `target` (route), `readAt` nullable. Migration 16 → 17 creates it.
- `app_meta` keys: `notif.reminder.*` (existing SET-01 keys kept), `notif.streak.on`,
  `notif.streak.minutes`, `notif.weekly.on`, `notif.rest.on`, `notif.quiet.on`,
  `notif.quiet.start`, `notif.quiet.end`. Defaults: streak, weekly, rest, quiet hours on;
  19:00; 22:00–06:00.
- No Firestore change; `NotificationPrefs` in architecture.md marked phone only.

## Key decisions

- **One planner, one replace (AC4, AC5, AC9).** Every scheduled notification comes from
  `planNotifications`, so quiet hours and the daily cap apply to all of them in one place and
  are unit-tested without a plugin. Times are fixed UTC instants (as SET-01); a resume or
  time-zone change re-runs the planner.
- **Streak nudge, which day (AC1).** Only the next open training day gets one, with the
  streak it would protect: today's streak plus the rest days before it. Days after an open
  training day are unknown (it may be missed), so they wait for the next run.
- **Weekly report text (AC2).** Planned for next Monday from the week so far plus its
  still-planned days; data only changes while the app is open, which re-plans it. A week with
  nothing planned and nothing done gets none.
- **Quiet hours (AC4).** A nudge moved past the end of its own day is dropped (it no longer
  applies); the weekly report moves; the rest timer never goes through the planner.
- **Cap (AC5).** Reminder first, then the streak nudge; anything beyond 2 a day is dropped.
  By construction there are at most 2; the planner still enforces it.
- **Centre = log of planned entries whose time has passed (AC7, AC8).** Local notifications
  can't report delivery, so the planner's list is the record. A re-plan deletes future
  entries no longer planned and never touches past ones. Blocked notifications still log.
- **Permission (AC8).** Asked when a type is turned on in Notifications settings or from
  the centre's notice; never at launch.
- **Report screen (AC3)** reuses PRG-01/PRG-02 rules (`weeklyVolume`, `dayHistory`,
  `cycleStreak`) via `weekReport`; body weight change is the first vs last snapshot of the week.

## Packages

- None new: flutter_local_notifications, timezone, app_settings already in use.

## Error handling

- Plugin failures in replace are swallowed and retried on the next change (as SET-01).
- Log writes are in a Drift transaction with nothing else; a failed write leaves the previous
  plan, retried next run.

## Test strategy

| AC | Test file | Kind |
|---|---|---|
| AC1, AC4, AC5, edges | `test/features/notifications/domain/notification_planner_test.dart` | unit |
| AC4, edges | `test/features/notifications/domain/quiet_hours_test.dart` | unit |
| AC2, AC3 | `test/features/notifications/domain/week_report_test.dart` | unit |
| AC7, AC8 | `test/features/notifications/data/drift_notification_log_test.dart` | unit |
| AC6, AC9 | `test/features/notifications/data/notification_scheduler_test.dart` (fake notifier: re-plans on prefs, day record, resume) | unit |
| AC6, AC8 | `test/features/notifications/presentation/notifications_settings_screen_test.dart` | widget |
| AC7, AC8 | `test/features/notifications/presentation/centre_screen_test.dart` (+ bell) | widget |
| AC3 | `test/features/notifications/presentation/week_report_screen_test.dart` | widget |
| SET-01 AC8–AC10 | existing reminder tests moved onto the planner and fake notifier | unit / widget |

## Risks

- Folding SET-01's reminder into the planner touches tested code; its tests move with it.
- A phone not opened for over a week gets no further weekly reports or nudges (only the next
  of each is planned); acceptable, noted in the spec's spirit of "data changes only in-app".
- Android exact alarms may be denied; inexact ones can land minutes late (as SET-01).
- Manual check needed on a phone: nudge, quiet-hours delay, report tap opens screen 22.
