import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/app/router.dart';
import 'package:repforge/core/clock.dart';
import 'package:repforge/features/auth/domain/auth_user.dart';
import 'package:repforge/features/logger/domain/workout_session.dart';
import 'package:repforge/features/notifications/data/providers.dart';
import 'package:repforge/features/notifications/domain/notification_log.dart';
import 'package:repforge/features/notifications/domain/notification_prefs.dart';
import 'package:repforge/features/schedule/domain/cycle.dart';
import 'package:repforge/features/schedule/domain/day_record.dart';
import 'package:repforge/features/settings/data/providers.dart';
import 'package:repforge/features/settings/domain/settings.dart';
import 'package:repforge/features/workout/domain/workout_template.dart';

import '../../../helpers/app_overrides.dart';
import '../../auth/fake_auth_repository.dart';
import '../../logger/fake_session_repository.dart';
import '../../schedule/fake_cycle_repository.dart';
import '../../schedule/fake_day_record_repository.dart';
import '../../settings/fake_settings_repository.dart';
import '../../workout/fakes.dart';
import '../fake_notifier.dart';
import '../notification_fakes.dart';

DateTime d(int day) => DateTime.utc(2026, 11, day);

// Push, Rest from Mon 16 Nov; today is Tue 24 (row Push).
final cycle = Cycle(
  id: 'c',
  name: 'Two',
  days: const [
    CycleDay(id: 'a', workoutId: 'push'),
    CycleDay(id: 'off'),
  ],
  isActive: true,
  startDate: d(16),
  startDayIndex: 0,
);

DayRecord rec(int day, DayStatus s) => DayRecord(
  id: 'r$day',
  cycleId: 'c',
  date: d(day),
  dayId: day.isEven ? 'a' : 'off',
  dayIndex: day.isEven ? 0 : 1,
  status: s,
);

// Last week 3 of 4 done; missed on the 20th, so a streak of 3 (21–23)
// coming into today.
List<DayRecord> history() => [
  rec(16, DayStatus.done),
  rec(17, DayStatus.rest),
  rec(18, DayStatus.done),
  rec(19, DayStatus.rest),
  rec(20, DayStatus.missed),
  rec(21, DayStatus.rest),
  rec(22, DayStatus.done),
  rec(23, DayStatus.rest),
];

Future<void> settle() async {
  for (var i = 0; i < 12; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

String show(PlannedNotification p) =>
    '${p.type.name} ${p.at.month}/${p.at.day} ${p.at.hour}:00 ${p.title}';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeNotifier notifier;
  late FakeSettingsRepository settings;
  late FakeNotificationPrefs prefs;
  late FakeNotificationLog log;
  late FakeDayRecordRepository days;
  late FakeCycleRepository cycles;
  late FakeSessionRepository sessions;
  late FakeAuthRepository auth;

  ProviderContainer start({
    int hour = 8,
    List<Cycle>? list,
    List<DayRecord>? records,
    ReminderPref reminder = const ReminderPref(on: true, minutes: 18 * 60),
    NotificationPrefs notif = const NotificationPrefs(),
  }) {
    notifier = FakeNotifier();
    auth = FakeAuthRepository(
      user: const AuthUser(
        uid: 'u1',
        kind: AuthKind.account,
        providers: {SignInProvider.google},
      ),
    );
    settings = FakeSettingsRepository(reminder: reminder);
    prefs = FakeNotificationPrefs(notif);
    log = FakeNotificationLog();
    days = FakeDayRecordRepository(records ?? history());
    sessions = FakeSessionRepository(days: days)
      ..finishedList.add(
        WorkoutSession(
          id: 's22',
          name: 'Push',
          exercises: const [],
          date: d(22),
          startedAt: d(22),
          endedAt: d(22),
          sets: const [
            LoggedSet(
              id: 'x',
              rowId: 'r',
              exerciseId: 'bench',
              setNo: 1,
              kg: 100,
              reps: 5,
              isPr: true,
            ),
          ],
        ),
      );
    final container = ProviderContainer(
      overrides: [
        ...signedInOverrides(
          auth: auth,
          cycles: cycles = FakeCycleRepository(list ?? [cycle]),
          days: days,
          sessions: sessions,
          templates: FakeTemplateRepository([
            const WorkoutTemplate(id: 'push', name: 'Push', exercises: []),
          ]),
          settings: settings,
          reminder: notifier,
          notificationPrefs: prefs,
          notificationLog: log,
        ),
        clockProvider.overrideWithValue(() => DateTime(2026, 11, 24, hour)),
      ],
    );
    addTearDown(container.dispose);
    container.listen(notificationSchedulerProvider, (_, _) {});
    return container;
  }

  group('NTF-01 scheduler', () {
    test('AC1 AC2 tonight\'s nudge and Monday\'s report, logged', () async {
      start(reminder: const ReminderPref());
      await settle();
      expect(notifier.scheduled.map(show), [
        'streak 11/24 19:00 Push day still open',
        'weekly 11/30 8:00 Your week',
      ]);
      expect(
        notifier.of(NotificationType.streak).single.body,
        'Keep your 3-day streak going.',
      );
      // This week so far: Push on 24, 26, 28 still to come.
      expect(
        notifier.of(NotificationType.weekly).single.body,
        'Last week: 0 of 3 workouts, no PRs',
      );
      expect(
        notifier.of(NotificationType.weekly).single.target,
        Routes.report(d(23)),
      );
      expect(log.synced, notifier.scheduled);
    });

    test('AC1 finishing today moves the nudge to the next open day', () async {
      start(reminder: const ReminderPref());
      await settle();
      await days.markDone(cycleId: 'c', date: d(24), dayId: 'a', dayIndex: 0);
      await settle();
      final nudge = notifier.of(NotificationType.streak).single;
      expect(show(nudge), 'streak 11/26 19:00 Push day still open');
      // 21–24 and Wednesday's rest.
      expect(nudge.body, 'Keep your 5-day streak going.');
    });

    for (final (name, act) in <(String, Future<void> Function())>[
      (
        'Skip',
        () => days.skip(cycleId: 'c', date: d(24), dayId: 'a', dayIndex: 0),
      ),
      (
        'Rest today',
        () =>
            days.restToday(cycleId: 'c', date: d(24), dayId: 'a', dayIndex: 0),
      ),
      (
        'Move',
        () => days.move(
          cycleId: 'c',
          date: d(24),
          dayId: 'a',
          dayIndex: 0,
          workoutId: 'push',
          to: d(25),
          toDayId: 'off',
          toDayIndex: 1,
        ),
      ),
    ]) {
      test("edge $name today drops tonight's nudge", () async {
        start(reminder: const ReminderPref());
        await settle();
        expect(notifier.of(NotificationType.streak).single.day, d(24));
        await act();
        await settle();
        expect(
          notifier.of(NotificationType.streak).where((p) => p.day == d(24)),
          isEmpty,
        );
      });
    }

    test('AC1 no streak to keep: no nudge', () async {
      start(
        reminder: const ReminderPref(),
        records: [rec(22, DayStatus.missed)],
      );
      await settle();
      expect(notifier.of(NotificationType.streak), isEmpty);
    });

    test('AC6 a setting change re-plans at once', () async {
      start(reminder: const ReminderPref());
      await settle();
      await prefs.save(
        const NotificationPrefs(streakMinutes: 20 * 60, weeklyOn: false),
      );
      await settle();
      expect(notifier.scheduled.map(show), [
        'streak 11/24 20:00 Push day still open',
      ]);
      await prefs.save(
        const NotificationPrefs(streakOn: false, weeklyOn: false),
      );
      await settle();
      expect(notifier.scheduled, isEmpty);
    });

    test('AC9 a resume re-plans (time zone may have changed)', () async {
      final c = start();
      await settle();
      final before = notifier.replaced;
      c.read(resumeTickProvider.notifier).state++;
      await settle();
      expect(notifier.replaced, greaterThan(before));
    });

    test('SET-01 AC8 reminders on training days at the time', () async {
      start(notif: const NotificationPrefs(streakOn: false, weeklyOn: false));
      await settle();
      final r = notifier.of(NotificationType.reminder);
      expect(r, hasLength(7));
      expect(r.first.at, DateTime(2026, 11, 24, 18));
      expect(r.first.title, 'Push day today');
      expect(r[1].at, DateTime(2026, 11, 26, 18));
    });

    test('SET-01 AC8 past the time today; turning off clears', () async {
      start(
        hour: 19,
        notif: const NotificationPrefs(streakOn: false, weeklyOn: false),
      );
      await settle();
      expect(
        notifier.of(NotificationType.reminder).first.at,
        DateTime(2026, 11, 26, 18),
      );
      await settings.setReminder(const ReminderPref(minutes: 18 * 60));
      await settle();
      expect(notifier.scheduled, isEmpty);
    });

    test('SET-01 edge a cycle edit re-plans', () async {
      start(notif: const NotificationPrefs(streakOn: false, weeklyOn: false));
      await settle();
      await cycles.save(
        cycle.copyWith(
          days: const [CycleDay(id: 'a', workoutId: 'push')],
        ),
      );
      await settle();
      expect(notifier.of(NotificationType.reminder), hasLength(14));
    });

    test('edge sign-out cancels everything scheduled', () async {
      start();
      await settle();
      expect(notifier.scheduled, isNotEmpty);
      await auth.signOut();
      await settle();
      expect(notifier.scheduled, isEmpty);
    });

    test(
      'edge no cycle: no reminders or nudge; the report still sums up',
      () async {
        start(list: const [], records: const [], hour: 8);
        await settle();
        expect(notifier.of(NotificationType.reminder), isEmpty);
        expect(notifier.of(NotificationType.streak), isEmpty);
        // This week has no workouts: nothing to report on Monday.
        expect(notifier.of(NotificationType.weekly), isEmpty);
      },
    );

    test('edge no cycle: a week with workouts gets its report', () async {
      start(list: const [], records: const []);
      sessions.finishedList.add(
        WorkoutSession(
          id: 's24',
          name: 'Push',
          exercises: const [],
          date: d(24),
          startedAt: d(24),
          endedAt: d(24),
          sets: const [
            LoggedSet(
              id: 'y',
              rowId: 'r',
              exerciseId: 'bench',
              setNo: 1,
              kg: 60,
              reps: 5,
            ),
          ],
        ),
      );
      sessions.notify();
      await settle();
      expect(
        notifier.of(NotificationType.weekly).single.body,
        'Last week: 1 of 1 workouts, no PRs',
      );
    });
  });

  test('SET-01 AC9 NTF-01 AC3 a tap opens its route', () {
    final went = <String>[];
    openFromNotification('home', went.add);
    openFromNotification(Routes.report(d(16)), went.add);
    openFromNotification(null, went.add);
    openFromNotification('junk', went.add);
    expect(went, [Routes.home, '/report/2026-11-16']);
  });
}
