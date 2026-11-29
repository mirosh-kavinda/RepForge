import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/app/app.dart';
import 'package:repforge/app/router.dart';
import 'package:repforge/app/theme/rf_tokens.dart';
import 'package:repforge/app/widgets/rf_chip.dart';
import 'package:repforge/core/clock.dart';
import 'package:repforge/core/metrics/projection.dart';
import 'package:repforge/data/sync/remote_store.dart';
import 'package:repforge/data/sync/restore.dart';
import 'package:repforge/data/sync/sync_engine.dart';
import 'package:repforge/features/auth/domain/auth_user.dart';
import 'package:repforge/features/body/domain/body_snapshot.dart';
import 'package:repforge/features/export/presentation/export_screen.dart';
import 'package:repforge/features/goals/domain/goal.dart';
import 'package:repforge/features/goals/domain/goal_check_in.dart';
import 'package:repforge/features/library/data/providers.dart';
import 'package:repforge/features/logger/domain/workout_session.dart';
import 'package:repforge/features/notifications/domain/notification_log.dart';
import 'package:repforge/features/progress/presentation/progress_charts.dart';
import 'package:repforge/features/progress/presentation/progress_screen.dart';
import 'package:repforge/features/settings/presentation/backup_screen.dart';

import '../helpers/app_overrides.dart';
import 'auth/fake_auth_repository.dart';
import 'body/fake_body_repository.dart';
import 'goals/fake_goal_check_in_repository.dart';
import 'goals/fake_goal_repository.dart';
import 'library/library_fakes.dart';
import 'logger/fake_session_repository.dart';
import 'notifications/notification_fakes.dart';

final now = DateTime(2026, 11, 24, 8);

WorkoutSession done(int day, double kg) {
  final date = DateTime.utc(2026, 11, day);
  return WorkoutSession(
    id: 'w$day',
    name: 'W',
    exercises: const [
      SessionExercise(id: 'r', exerciseId: 'Bench_Press', name: 'Bench'),
    ],
    date: date,
    startedAt: date.add(const Duration(hours: 9)),
    endedAt: date.add(const Duration(hours: 10)),
    sets: [
      LoggedSet(
        id: 's$day',
        rowId: 'r',
        exerciseId: 'Bench_Press',
        setNo: 1,
        kg: kg,
        reps: 5,
      ),
    ],
  );
}

GoalCheckIn checkIn(int day, DateTime projected) {
  final week = DateTime.utc(2026, 11, day);
  return GoalCheckIn(
    id: 'c$day',
    goalId: 'g',
    week: week,
    value: 83,
    projection: OnTrack(projected),
    pace: null,
    createdAt: week.add(const Duration(days: 7, hours: 8)),
  );
}

CentreEntry entry(NotificationType type, DateTime at) => CentreEntry(
  key: type.name,
  type: type,
  at: at,
  title: 'T ${type.name}',
  body: 'Body',
  target: '/home',
  read: true,
);

Future<void> open(
  WidgetTester tester,
  String route, {
  double textScale = 1,
  Brightness brightness = Brightness.dark,
  DateTime? deadline,
  bool goals = true,
  SyncStatus sync = (backedUpAt: null, waiting: 0, error: null),
  bool guest = false,
  bool unverified = false,
  DateTime? achieved,
  GoalType type = GoalType.bodyWeight,
  List<GoalCheckIn> checkIns = const [],
  RestoreProgress? restoring,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(390, 1200);
  tester.platformDispatcher
    ..textScaleFactorTestValue = textScale
    ..platformBrightnessTestValue = brightness;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...signedInOverrides(
          auth: unverified
              ? FakeAuthRepository(
                  user: const AuthUser(
                    uid: 'u',
                    kind: AuthKind.account,
                    providers: {SignInProvider.password},
                  ),
                )
              : guest
              ? FakeAuthRepository(
                  user: const AuthUser(
                    uid: 'g',
                    kind: AuthKind.localGuest,
                    providers: {},
                  ),
                )
              : null,
          sessions: FakeSessionRepository()
            ..finishedList.addAll([done(3, 96), done(17, 108)]),
          body: FakeBodyRepository(
            snapshots: [
              for (final (i, kg) in [84.0, 83.0, 82.0].indexed)
                BodySnapshot(
                  id: 'b$i',
                  date: DateTime.utc(2026, 11, 9 + 7 * i),
                  weightKg: kg,
                ),
            ],
          ),
          goals: goals
              ? FakeGoalRepository([
                  Goal(
                    id: 'g',
                    type: type,
                    exerciseId: type == GoalType.strength
                        ? 'Bench_Press'
                        : null,
                    achievedAt: achieved,
                    startValue: 84,
                    target: 80,
                    deadline: deadline,
                    createdAt: DateTime.utc(2026, 11, 23),
                  ),
                ])
              : null,
          notificationLog: FakeNotificationLog([
            entry(NotificationType.reminder, DateTime(2026, 11, 24, 7)),
            entry(NotificationType.weekly, DateTime(2026, 11, 22, 7)),
            entry(NotificationType.streak, DateTime(2026, 11, 10, 7)),
            entry(NotificationType.goal, DateTime(2026, 11, 9, 7)),
          ]),
          sync: sync,
          restoring: restoring,
          checkIns: FakeGoalCheckInRepository(checkIns),
        ),
        exerciseCatalogProvider.overrideWith((ref) async => LibraryCatalog()),
        clockProvider.overrideWithValue(() => now),
      ],
      child: const RepForgeApp(),
    ),
  );
  await tester.pumpAndSettle();
  ProviderScope.containerOf(
    tester.element(find.byType(RepForgeApp)),
  ).read(routerProvider).go(route);
  await tester.pumpAndSettle();
}

void main() {
  group('UI-03', () {
    testWidgets('AC1 Goals and This week share a line', (tester) async {
      await open(tester, Routes.progress);
      double top(Key k) => tester.getTopLeft(find.byKey(k)).dy;
      expect(top(ProgressScreen.goalsKey), top(ProgressScreen.weekKey));
    });

    testWidgets('AC2 the latest estimate is the headline', (tester) async {
      await open(tester, Routes.progress);
      // 108 kg × 5 → 126 kg.
      final value = find.byWidgetPredicate(
        (w) => w is Text && w.data == '126 kg' && w.style?.fontSize == 30,
      );
      await tester.scrollUntilVisible(
        value,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(value, findsOneWidget);
      expect(
        tester.getTopLeft(value).dy,
        lessThan(tester.getTopLeft(find.byType(ProgressLineChart).first).dy),
      );
    });

    for (final (deadline, text, role) in [
      (DateTime.utc(2027, 6, 1), 'On pace', RfRole.success),
      (DateTime.utc(2026, 11, 26), 'Behind', RfRole.missed),
      (DateTime.utc(2026, 11, 20), 'Deadline passed', RfRole.missed),
    ]) {
      testWidgets('AC3 a goal shows its type and "$text"', (tester) async {
        await open(tester, Routes.goals, deadline: deadline);
        expect(find.text('Body'), findsOneWidget);
        final chip = tester.widget<RfChip>(find.byType(RfChip));
        expect((chip.label, chip.role), (text, role));
      });
    }

    testWidgets('AC3 drifting: the badge, no chip', (tester) async {
      await open(
        tester,
        Routes.goals,
        deadline: DateTime.utc(2027, 6, 1),
        checkIns: [
          checkIn(9, DateTime.utc(2026, 12, 1)),
          checkIn(16, DateTime.utc(2026, 12, 29)),
        ],
      );
      expect(find.text('Drifting'), findsOneWidget);
      expect(find.byType(RfChip), findsNothing);
    });

    testWidgets('AC3 achieved: no chip', (tester) async {
      await open(
        tester,
        Routes.goals,
        deadline: DateTime.utc(2027, 6, 1),
        achieved: DateTime.utc(2026, 11, 23),
      );
      expect(find.text('Body'), findsOneWidget);
      expect(find.byType(RfChip), findsNothing);
    });

    testWidgets('AC3 a lift reads Strength', (tester) async {
      await open(tester, Routes.goals, type: GoalType.strength);
      expect(find.text('Strength'), findsOneWidget);
    });

    testWidgets('AC3 no deadline: no chip', (tester) async {
      await open(tester, Routes.goals);
      expect(find.text('Body'), findsOneWidget);
      expect(find.byType(RfChip), findsNothing);
    });

    testWidgets('AC4 AC5 centre: groups in order, tinted icons', (
      tester,
    ) async {
      await open(tester, Routes.notifications);
      double top(Finder f) => tester.getTopLeft(f).dy;
      final order = [
        find.text('Today'),
        find.text('T reminder'),
        find.text('This week'),
        find.text('T weekly'),
        find.text('Earlier'),
        find.text('T streak'),
        find.text('T goal'),
      ].map(top).toList();
      expect(order, [...order]..sort());
      for (final (type, color) in [
        (NotificationType.reminder, RfColors.dark.actionTint),
        (NotificationType.streak, RfColors.dark.successTint),
        (NotificationType.weekly, RfColors.dark.restTint),
        (NotificationType.goal, RfColors.dark.missedTint),
      ]) {
        final tile = tester.widget<ListTile>(
          find.byKey(ValueKey('centre.${type.name}')),
        );
        final box = (tile.leading! as Container).decoration! as BoxDecoration;
        expect(box.color, color, reason: type.name);
      }
    });

    for (final (name, sync, guest, icon) in [
      (
        'done',
        (backedUpAt: now, waiting: 0, error: null),
        false,
        Icons.cloud_done_outlined,
      ),
      (
        'waiting',
        (backedUpAt: now, waiting: 2, error: null),
        false,
        Icons.cloud_upload_outlined,
      ),
      (
        'failed, also with some waiting',
        (backedUpAt: now, waiting: 2, error: SyncErrorKind.server),
        false,
        Icons.error_outline,
      ),
      (
        'guest',
        (backedUpAt: null, waiting: 2, error: null),
        true,
        Icons.cloud_off_outlined,
      ),
    ]) {
      testWidgets('AC6 backup $name', (tester) async {
        await open(tester, Routes.backup, sync: sync, guest: guest);
        expect(
          find.descendant(
            of: find.byKey(BackupScreen.stateKey),
            matching: find.byIcon(icon),
          ),
          findsOneWidget,
        );
        expect(
          find.textContaining('Workouts save on your phone first'),
          findsOneWidget,
        );
      });
    }

    const allDone = 'Everything is backed up';
    for (final (name, guest, unverified, sync, restoring, shown) in [
      (
        'done',
        false,
        false,
        (backedUpAt: now, waiting: 0, error: null),
        null,
        true,
      ),
      (
        'waiting',
        false,
        false,
        (backedUpAt: now, waiting: 1, error: null),
        null,
        false,
      ),
      (
        'guest',
        true,
        false,
        (backedUpAt: null, waiting: 0, error: null),
        null,
        false,
      ),
      (
        'unverified',
        false,
        true,
        (backedUpAt: null, waiting: 0, error: null),
        null,
        false,
      ),
      (
        'never',
        false,
        false,
        (backedUpAt: null, waiting: 0, error: null),
        null,
        false,
      ),
      (
        'restoring',
        false,
        false,
        (backedUpAt: now, waiting: 0, error: null),
        (done: 1, total: 2),
        false,
      ),
    ]) {
      testWidgets('AC6 edge "$allDone" only when it is true: $name', (
        tester,
      ) async {
        await open(
          tester,
          Routes.backup,
          sync: sync,
          guest: guest,
          unverified: unverified,
          restoring: restoring,
        );
        expect(find.text(allDone), shown ? findsOneWidget : findsNothing);
        expect(
          find.byIcon(Icons.cloud_done_outlined),
          shown ? findsOneWidget : findsNothing,
        );
      });
    }

    testWidgets('AC7 Export my data opens export', (tester) async {
      await open(tester, Routes.backup);
      await tester.tap(find.byKey(BackupScreen.exportKey));
      await tester.pumpAndSettle();
      expect(find.byType(ExportScreen), findsOneWidget);
    });

    for (final b in Brightness.values) {
      for (final route in [
        Routes.progress,
        Routes.goals,
        Routes.notifications,
        Routes.backup,
      ]) {
        testWidgets('NFR-06 $route fits at 200 %, ${b.name}', (tester) async {
          await open(
            tester,
            route,
            textScale: 2,
            brightness: b,
            deadline: DateTime.utc(2027, 6, 1),
          );
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
