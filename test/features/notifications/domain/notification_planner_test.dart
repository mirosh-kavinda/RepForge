import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/app/router.dart';
import 'package:repforge/core/metrics/adherence.dart' as m;
import 'package:repforge/features/notifications/domain/notification_log.dart';
import 'package:repforge/features/notifications/domain/notification_planner.dart';
import 'package:repforge/features/notifications/domain/notification_prefs.dart';
import 'package:repforge/features/notifications/domain/week_report.dart';
import 'package:repforge/features/progress/domain/adherence_rules.dart';
import 'package:repforge/features/settings/domain/reminder_rules.dart';
import 'package:repforge/features/settings/domain/settings.dart';

// Tue 24 Nov 2026, 08:00 local.
final now = DateTime(2026, 11, 24, 8);
final today = DateTime.utc(2026, 11, 24);
DateTime d(int day) => DateTime.utc(2026, 11, day);

class Texts implements NotificationTexts {
  @override
  String reminderTitle(String? w) => '${w ?? 'Workout'} day today';
  @override
  String reminderBody() => 'planned';
  @override
  String streakTitle(String? w) => '${w ?? 'Workout'} day not done yet';
  @override
  String streakBody(int n) => 'keep $n';
  @override
  String weeklyTitle() => 'Your week';
  @override
  String weeklyBody(int done, int planned, int prs) => '$done/$planned, $prs';
  @override
  String goalTitle(String? lift) => 'Your ${lift ?? 'body-weight'} goal';
  @override
  String goalBody() => 'adjust';
}

DatedStatus st(int day, m.DayStatus s) =>
    (date: d(day), status: s, workoutId: null);

// Done 22, rest 23, today pending: a streak of 2.
final history = [
  st(21, m.DayStatus.missed),
  st(22, m.DayStatus.done),
  st(23, m.DayStatus.rest),
  st(24, m.DayStatus.pending),
];

final days = <ReminderDay>[
  (date: d(24), workoutId: 'push'),
  (date: d(26), workoutId: 'pull'),
];

WeekReport report({int done = 3, int planned = 4}) => WeekReport(
  start: d(16),
  done: done,
  planned: planned,
  volumeKg: 1000,
  volumeChangePct: null,
  prs: 2,
  streak: 2,
  weightChangeKg: null,
);

List<PlannedNotification> plan({
  DateTime? at,
  ReminderPref reminder = const ReminderPref(),
  NotificationPrefs prefs = const NotificationPrefs(),
  List<ReminderDay>? training,
  List<DatedStatus>? statuses,
  WeekReport? weekly,
  List<GoalAlert> goals = const [],
  Set<String> shown = const {},
}) => planNotifications(
  now: at ?? now,
  today: today,
  reminder: reminder,
  prefs: prefs,
  trainingDays: training ?? days,
  history: statuses ?? history,
  workoutNames: const {'push': 'Push', 'pull': 'Pull'},
  weekly: weekly,
  texts: Texts(),
  goalAlerts: goals,
  shown: shown,
);

String show(PlannedNotification p) =>
    '${p.type.name} ${p.at.month}/${p.at.day} '
    '${p.at.hour}:${p.at.minute.toString().padLeft(2, '0')} ${p.title}';

void main() {
  group('NTF-01 planner', () {
    test('AC1 one nudge, on the next open training day, with its streak', () {
      final out = plan();
      expect(out.map(show), ['streak 11/24 19:00 Push day not done yet']);
      expect(out.single.body, 'keep 2');
      expect(out.single.target, Routes.home);
      expect(out.single.key, 'streak:2026-11-24');
    });

    test('AC1 the next open day later: rest days before it extend it', () {
      // Today done, so the next open day is Thursday; Wed is rest.
      final out = plan(
        training: [(date: d(26), workoutId: 'pull')],
        statuses: [...history.take(3), st(24, m.DayStatus.done)],
      );
      expect(out.map(show), ['streak 11/26 19:00 Pull day not done yet']);
      // 22, 23, 24 and Wednesday's rest.
      expect(out.single.body, 'keep 4');
    });

    test('AC1 no streak, no nudge; no open day, no nudge', () {
      expect(
        plan(
          statuses: [st(23, m.DayStatus.missed), st(24, m.DayStatus.pending)],
        ),
        isEmpty,
      );
      expect(plan(training: const []), isEmpty);
    });

    test('AC1 past the nudge time today: nothing until the next run', () {
      expect(plan(at: DateTime(2026, 11, 24, 19, 30)), isEmpty);
    });

    test('AC6 streak nudges off', () {
      expect(plan(prefs: const NotificationPrefs(streakOn: false)), isEmpty);
    });

    test('SET-01 AC8 reminders on each planned day still to come', () {
      final out = plan(
        reminder: const ReminderPref(on: true, minutes: 18 * 60),
        prefs: const NotificationPrefs(streakOn: false),
      );
      expect(out.map(show), [
        'reminder 11/24 18:00 Push day today',
        'reminder 11/26 18:00 Pull day today',
      ]);
    });

    test('AC4 inside quiet hours: moved to the end, same day', () {
      final out = plan(
        reminder: const ReminderPref(on: true, minutes: 5 * 60),
        prefs: const NotificationPrefs(streakOn: false),
        at: DateTime(2026, 11, 24, 4),
      );
      expect(out.map(show).first, 'reminder 11/24 6:00 Push day today');
    });

    test('AC4 a nudge pushed into the next day is dropped', () {
      final out = plan(prefs: const NotificationPrefs(streakMinutes: 23 * 60));
      expect(out, isEmpty);
      final off = plan(
        prefs: const NotificationPrefs(streakMinutes: 23 * 60, quietOn: false),
      );
      expect(off.map(show), ['streak 11/24 23:00 Push day not done yet']);
    });

    test('AC5 at most 2 nudges a day: reminder and streak', () {
      final out = plan(reminder: const ReminderPref(on: true, minutes: 9 * 60));
      final today = out.where((p) => p.day == d(24)).map((p) => p.type);
      expect(today, [NotificationType.reminder, NotificationType.streak]);
      expect(out.where((p) => p.day == d(24)).length, lessThanOrEqualTo(2));
    });

    test('AC5 the Monday report is not one of the 2 nudges', () {
      final monday = DateTime(2026, 11, 30, 7);
      final out = planNotifications(
        now: monday,
        today: d(30),
        reminder: const ReminderPref(on: true, minutes: 9 * 60),
        prefs: const NotificationPrefs(),
        trainingDays: [(date: d(30), workoutId: 'push')],
        history: history,
        workoutNames: const {'push': 'Push'},
        weekly: report(),
        texts: Texts(),
      );
      expect(out.map((p) => p.type), [
        NotificationType.weekly,
        NotificationType.reminder,
        NotificationType.streak,
      ]);
    });

    test('NFR-04 no body data in the weekly text', () {
      final out = plan(
        prefs: const NotificationPrefs(streakOn: false),
        weekly: WeekReport(
          start: d(16),
          done: 3,
          planned: 4,
          volumeKg: 1000,
          volumeChangePct: null,
          prs: 2,
          streak: 2,
          weightChangeKg: -1.5,
        ),
      );
      final text = '${out.single.title} ${out.single.body}';
      expect(text, isNot(contains('1.5')));
      expect(text, isNot(contains('kg')));
    });

    test('AC2 the report: next Monday 08:00, about the week before', () {
      final out = plan(
        prefs: const NotificationPrefs(streakOn: false),
        weekly: report(),
      );
      expect(out.map(show), ['weekly 11/30 8:00 Your week']);
      expect(out.single.body, '3/4, 2');
      expect(out.single.target, Routes.report(d(16)));
      expect(out.single.key, 'weekly:2026-11-23');
    });

    test('AC2 empty week or weekly off: none', () {
      expect(
        plan(
          prefs: const NotificationPrefs(streakOn: false),
          weekly: report(done: 0, planned: 0),
        ),
        isEmpty,
      );
      expect(
        plan(
          prefs: const NotificationPrefs(streakOn: false, weeklyOn: false),
          weekly: report(),
        ),
        isEmpty,
      );
    });

    test('AC2 which Monday, and which week it sums up', () {
      expect(
        nextReportAt(DateTime(2026, 11, 30, 7)),
        DateTime(2026, 11, 30, 8),
      );
      expect(nextReportAt(DateTime(2026, 11, 30, 8)), DateTime(2026, 12, 7, 8));
      expect(
        nextReportAt(DateTime(2026, 11, 29, 22)),
        DateTime(2026, 11, 30, 8),
      );
      expect(reportedWeek(now), d(23));
      expect(reportedWeek(DateTime(2026, 11, 30, 7)), d(23));
    });

    test('AC4 a report time in quiet hours waits for them to end', () {
      final out = plan(
        prefs: const NotificationPrefs(
          streakOn: false,
          quietStart: 22 * 60,
          quietEnd: 9 * 60,
        ),
        weekly: report(),
      );
      expect(out.map(show), ['weekly 11/30 9:00 Your week']);
    });

    test('targets match the router', () {
      expect(homeTarget, Routes.home);
      expect(goalsTarget, Routes.goals);
      expect(reportTarget(d(16)), Routes.report(d(18)));
    });
  });

  group('GOL-02 goal alerts', () {
    GoalAlert alert(String id, DateTime at, {String? lift}) =>
        GoalAlert(goalId: id, week: d(16), checkedAt: at, lift: lift);

    List<PlannedNotification> goals(List<PlannedNotification> all) => [
      for (final p in all)
        if (p.type == NotificationType.goal) p,
    ];

    test('AC6 one per drifting goal, just after the check-in, opens Goals', () {
      final out = goals(
        plan(
          goals: [
            alert('a', now, lift: 'Bench Press'),
            alert('b', now),
          ],
        ),
      );
      expect(
        [for (final p in out) p.title],
        ['Your Bench Press goal', 'Your body-weight goal'],
      );
      expect(out.first.at, now.add(goalAlertDelay));
      expect(out.first.target, goalsTarget);
      expect(out.first.body, 'adjust');
      // One per goal per week, even with several on one day.
      expect(
        {for (final p in out) p.key},
        {'goal:a:2026-11-16', 'goal:b:2026-11-16'},
      );
    });

    test('AC6 quiet hours delay it; outside the daily nudge cap', () {
      final late = DateTime(2026, 11, 23, 23);
      final out = goals(plan(at: late, goals: [alert('a', late)]));
      expect(out.single.at, DateTime(2026, 11, 24, 6));
    });

    test('AC6 planned late: still sent, just after now', () {
      final later = now.add(const Duration(minutes: 5));
      final out = goals(plan(at: later, goals: [alert('a', now)]));
      expect(out.single.at, later.add(goalAlertDelay));
    });

    test('AC6 once shown it is not planned again', () {
      final out = goals(
        plan(
          at: now.add(const Duration(hours: 2)),
          goals: [alert('a', now), alert('b', now)],
          shown: {'goal:a:2026-11-16'},
        ),
      );
      expect([for (final p in out) p.subject], ['b']);
    });

    test('AC6 not counted in the daily cap of two nudges', () {
      final out = plan(
        reminder: const ReminderPref(on: true, minutes: 18 * 60),
        goals: [alert('a', now)],
      );
      final today = [
        for (final p in out)
          if (p.at.day == 24) p.type,
      ];
      expect(today, [
        NotificationType.goal,
        NotificationType.reminder,
        NotificationType.streak,
      ]);
    });

    test('AC7 goal alerts off: none', () {
      final out = goals(
        plan(
          prefs: const NotificationPrefs(goalOn: false),
          goals: [alert('a', now)],
        ),
      );
      expect(out, isEmpty);
    });
  });
}
