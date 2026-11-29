import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/app/app.dart';
import 'package:repforge/app/theme/rf_scales.dart';
import 'package:repforge/app/widgets/rf_art.dart';
import 'package:repforge/core/clock.dart';
import 'package:repforge/core/metrics/units.dart';
import 'package:repforge/features/body/data/providers.dart';
import 'package:repforge/features/body/domain/body_snapshot.dart';
import 'package:repforge/features/body/presentation/body_form_screen.dart';
import 'package:repforge/features/body/presentation/body_history_screen.dart';
import 'package:repforge/features/home/presentation/cycle_strip.dart';
import 'package:repforge/features/home/presentation/home_stats.dart';
import 'package:repforge/features/home/presentation/rest_tips.dart';
import 'package:repforge/features/library/data/providers.dart';
import 'package:repforge/features/logger/data/providers.dart';
import 'package:repforge/features/logger/domain/workout_session.dart';
import 'package:repforge/features/notifications/presentation/bell_button.dart';
import 'package:repforge/features/notifications/presentation/week_report_screen.dart';
import 'package:repforge/features/progress/data/providers.dart';
import 'package:repforge/features/progress/presentation/progress_screen.dart';
import 'package:repforge/features/schedule/domain/cycle.dart';
import 'package:repforge/features/schedule/domain/day_record.dart';
import 'package:repforge/features/workout/domain/workout_template.dart';

import '../../../helpers/app_overrides.dart';
import '../../body/fake_body_repository.dart';
import '../../logger/fake_session_repository.dart';
import '../../schedule/fake_cycle_repository.dart';
import '../../schedule/fake_day_record_repository.dart';
import '../../workout/fakes.dart';

DateTime d(int day) => DateTime.utc(2026, 11, day);

TemplateExercise te(String id) => TemplateExercise(id: 'r$id', exerciseId: id);

final legs = WorkoutTemplate(
  id: 'legs',
  name: 'Legs',
  exercises: [
    te('Barbell_Squat'),
    te('Romanian_Deadlift'),
    te('Leg_Press'),
    te('Plank'),
  ],
);

LoggedSet logged(
  String exercise,
  double kg,
  int reps, {
  bool pr = false,
  int n = 1,
  SetKind kind = SetKind.working,
}) => LoggedSet(
  id: '$exercise$n',
  rowId: 'r$exercise',
  exerciseId: exercise,
  setNo: n,
  kg: kg,
  reps: reps,
  isPr: pr,
  kind: kind,
);

WorkoutSession finished(int day, List<LoggedSet> sets) => WorkoutSession(
  id: 'w$day',
  name: 'Legs',
  exercises: const [],
  date: d(day),
  startedAt: DateTime.utc(2026, 11, day, 8),
  endedAt: DateTime.utc(2026, 11, day, 9),
  sets: sets,
);

DayRecord rec(int day, DayStatus s, int index) => DayRecord(
  id: 'x$day',
  cycleId: 'c',
  date: d(day),
  dayId: 'd$index',
  dayIndex: index,
  status: s,
);

late DateTime now;

// Push, Legs, Rest; today is Tue 24 Nov.
Future<void> pump(
  WidgetTester tester, {
  int index = 1,
  int hour = 8,
  DateTime? start,
  List<WorkoutTemplate>? workouts,
  List<DayRecord> records = const [],
  List<BodySnapshot> snapshots = const [],
  FakeSessionRepository? sessions,
  UnitSystem units = UnitSystem.metric,
  double textScale = 1,
  Brightness brightness = Brightness.dark,
  bool signedIn = true,
  bool failing = false,
}) async {
  now = DateTime(2026, 11, 24, hour);
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(390, 844);
  tester.platformDispatcher
    ..platformBrightnessTestValue = brightness
    ..textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...signedInOverrides(
          sessions: sessions ?? FakeSessionRepository(),
          units: units,
          signedIn: signedIn,
          templates: FakeTemplateRepository(
            workouts ??
                [
                  WorkoutTemplate(
                    id: 'push',
                    name: 'Push',
                    exercises: [te('Plank')],
                  ),
                  legs,
                ],
          ),
          body: FakeBodyRepository(snapshots: snapshots),
          cycles: FakeCycleRepository([
            Cycle(
              id: 'c',
              name: 'PPL',
              days: const [
                CycleDay(id: 'd0', workoutId: 'push'),
                CycleDay(id: 'd1', workoutId: 'legs'),
                CycleDay(id: 'd2'),
              ],
              isActive: true,
              startDate: start ?? d(24),
              startDayIndex: index,
            ),
          ]),
          days: FakeDayRecordRepository(records),
        ),
        exerciseCatalogProvider.overrideWith((ref) async => FakeCatalog()),
        clockProvider.overrideWithValue(() => now),
        if (failing) ...[
          bodySnapshotsProvider.overrideWithValue(
            AsyncError(StateError('db'), StackTrace.empty),
          ),
          statusHistoryProvider.overrideWithValue(
            AsyncError(StateError('db'), StackTrace.empty),
          ),
          prCountProvider.overrideWith(
            (ref, from) => Future<int>.error(StateError('db')),
          ),
        ],
      ],
      child: const RepForgeApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Finder art(RfArtwork a) =>
    find.byWidgetPredicate((w) => w is RfArt && w.art == a);

Future<void> tapKey(WidgetTester tester, Key key) async {
  await tester.ensureVisible(find.byKey(key));
  await tester.pump();
  await tester.tap(find.byKey(key));
  await tester.pumpAndSettle();
}

Finder strip(String label) => find.descendant(
  of: find.byKey(CycleStrip.stripKey),
  matching: find.bySemanticsLabel(label),
);

void main() {
  group('UI-01 Home', () {
    for (final (hour, text) in [
      (4, 'Good evening'),
      (5, 'Good morning'),
      (11, 'Good morning'),
      (12, 'Good afternoon'),
      (16, 'Good afternoon'),
      (17, 'Good evening'),
    ]) {
      testWidgets('AC3 at $hour:00 greets "$text", with date and bell', (
        tester,
      ) async {
        await pump(tester, hour: hour);
        expect(find.text(text), findsOneWidget);
        expect(find.text('Tuesday, November 24'), findsOneWidget);
        expect(find.byType(BellButton), findsOneWidget);
      });
    }

    testWidgets('AC4 strip: yesterday if recorded, today, next, then', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pump(
        tester,
        start: d(23),
        index: 0,
        records: [rec(23, DayStatus.done, 0)],
      );
      expect(find.text('PPL cycle'), findsOneWidget);
      for (final l in ['Done, Push', 'Next, Rest', 'Then, Push']) {
        expect(strip(l), findsOneWidget, reason: l);
      }
      expect(strip('today, Legs'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('AC4 no record yesterday: the strip starts today', (
      tester,
    ) async {
      await pump(tester);
      expect(find.text('NEXT'), findsOneWidget);
      expect(find.text('DONE'), findsNothing);
    });

    testWidgets('AC4 edge unplanned rest: the same workout is next', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pump(tester, records: [rec(24, DayStatus.unplannedRest, 1)]);
      expect(strip('today, Rest'), findsOneWidget);
      expect(strip('Next, Legs'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('AC5 pose, count, time; last and target of the first three', (
      tester,
    ) async {
      await pump(
        tester,
        sessions: FakeSessionRepository(
          last: {
            'Barbell_Squat': {
              1: logged('Barbell_Squat', 40, 5, kind: SetKind.warmUp),
              2: logged('Barbell_Squat', 100, 12, n: 2),
            },
            'Romanian_Deadlift': {1: logged('Romanian_Deadlift', 80, 8)},
          },
        ),
      );
      expect(art(RfArtwork.squat), findsOneWidget);
      expect(find.textContaining('4 exercises · ~'), findsOneWidget);
      expect(
        find.text('last 100 kg × 12 → 102.5 kg × 8'),
        findsOneWidget,
        reason: 'the warm-up is skipped',
      );
      expect(find.text('last 80 kg × 8 → 80 kg × 9'), findsOneWidget);
      expect(find.text('Leg Press'), findsOneWidget);
      expect(find.textContaining('last '), findsNWidgets(2));
      expect(find.text('Plank'), findsNothing);
      expect(find.text('+ 1 more'), findsOneWidget);
    });

    testWidgets('AC5 edge a deleted workout has no rows or meta', (
      tester,
    ) async {
      await pump(tester, workouts: const []);
      expect(find.textContaining('exercises ·'), findsNothing);
      expect(find.byType(RfPose), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('AC6 weight and change, days done, PRs of 30 days', (
      tester,
    ) async {
      final sessions = FakeSessionRepository();
      sessions.finishedList.addAll([
        finished(23, [logged('Plank', 1, 1, pr: true)]),
        WorkoutSession(
          id: 'old',
          name: 'Old',
          exercises: const [],
          date: DateTime.utc(2026, 10, 25),
          startedAt: DateTime.utc(2026, 10, 25),
          endedAt: DateTime.utc(2026, 10, 25),
          sets: [logged('Plank', 1, 1, pr: true)],
        ),
        WorkoutSession(
          id: 'edge',
          name: 'Edge',
          exercises: const [],
          date: DateTime.utc(2026, 10, 26),
          startedAt: DateTime.utc(2026, 10, 26),
          endedAt: DateTime.utc(2026, 10, 26),
          sets: [logged('Plank', 1, 1, pr: true), logged('Plank', 1, 1, n: 2)],
        ),
      ]);
      await pump(
        tester,
        start: d(23),
        index: 0,
        records: [rec(23, DayStatus.done, 0)],
        sessions: sessions,
        snapshots: [
          BodySnapshot(id: 'a', date: d(18), weightKg: 74.2),
          BodySnapshot(id: 'b', date: d(11), weightKg: 74.8),
        ],
      );
      Finder inTile(Key k, String s) =>
          find.descendant(of: find.byKey(k), matching: find.text(s));
      expect(inTile(HomeStats.weightKey, '74.2'), findsOneWidget);
      expect(inTile(HomeStats.weightKey, '−0.6 kg vs last'), findsOneWidget);
      // Push done; Legs, Push, Legs, … still to come this week.
      expect(
        find.descendant(
          of: find.byKey(HomeStats.weekKey),
          matching: find.textContaining(RegExp(r'^1/\d$')),
        ),
        findsOneWidget,
      );
      expect(inTile(HomeStats.prsKey, '2'), findsOneWidget);
    });

    testWidgets('AC6 edge imperial, and no values', (tester) async {
      await pump(
        tester,
        units: UnitSystem.imperial,
        snapshots: [BodySnapshot(id: 'a', date: d(18), weightKg: 100)],
      );
      expect(find.text('220.5'), findsOneWidget);
      expect(find.text('lb'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await pump(tester);
      expect(
        find.descendant(
          of: find.byKey(HomeStats.weightKey),
          matching: find.text('–'),
        ),
        findsOneWidget,
      );
    });

    for (final (key, type) in [
      (HomeStats.weightKey, BodyHistoryScreen),
      (HomeStats.weekKey, WeekReportScreen),
      (HomeStats.prsKey, ProgressScreen),
    ]) {
      testWidgets('AC6 tile opens $type', (tester) async {
        await pump(tester);
        await tapKey(tester, key);
        expect(find.byType(type), findsOneWidget);
      });
    }

    testWidgets('AC7 rest day: art, tips, Body Snapshot opens the form', (
      tester,
    ) async {
      await pump(
        tester,
        index: 2,
        snapshots: [BodySnapshot(id: 'a', date: d(18), weightKg: 74.2)],
      );
      expect(art(RfArtwork.heroRest), findsOneWidget);
      expect(find.text('10-min mobility flow'), findsOneWidget);
      expect(find.text('Easy walk'), findsOneWidget);
      expect(find.text('Last one was 6 days ago'), findsOneWidget);
      await tapKey(tester, RestTips.snapshotKey);
      expect(find.byType(BodyFormScreen), findsOneWidget);
    });

    testWidgets('AC7 edge no snapshot yet', (tester) async {
      await pump(tester, index: 2);
      expect(find.text('Your first one sets the baseline'), findsOneWidget);
    });

    testWidgets('AC8 Welcome has logo and hero; Sign in its hero', (
      tester,
    ) async {
      await pump(tester, signedIn: false);
      expect(art(RfArtwork.logo), findsOneWidget);
      expect(art(RfArtwork.heroWelcome), findsOneWidget);
      await tester.tap(find.text('Get started'));
      await tester.pumpAndSettle();
      expect(art(RfArtwork.heroSignIn), findsOneWidget);
    });

    testWidgets('AC3 resuming in the evening changes the greeting', (
      tester,
    ) async {
      await pump(tester, hour: 11);
      now = DateTime(2026, 11, 24, 18);
      for (final s in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(s);
      }
      await tester.pumpAndSettle();
      expect(find.text('Good evening'), findsOneWidget);
    });

    for (final (status, label) in [
      (DayStatus.missed, 'Missed, Push'),
      (DayStatus.skipped, 'Skipped, Push'),
    ]) {
      testWidgets('AC4 yesterday reads "$label"', (tester) async {
        final handle = tester.ensureSemantics();
        await pump(
          tester,
          start: d(23),
          index: 0,
          records: [rec(23, status, 0)],
        );
        expect(strip(label), findsOneWidget);
        handle.dispose();
      });
    }

    testWidgets("AC4 yesterday from before this cycle's start still shows", (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pump(tester, records: [rec(23, DayStatus.done, 0)]);
      expect(strip('Done, Push'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('AC5 AC6 edge a finished workout updates Home at once', (
      tester,
    ) async {
      final sessions = FakeSessionRepository();
      await pump(tester, sessions: sessions);
      expect(find.textContaining('last '), findsNothing);
      sessions.setLast('Barbell_Squat', {1: logged('Barbell_Squat', 90, 8)});
      sessions.finishedList.add(
        finished(24, [logged('Barbell_Squat', 90, 8, pr: true)]),
      );
      sessions.notify();
      await tester.pumpAndSettle();
      expect(find.text('last 90 kg × 8 → 90 kg × 9'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(HomeStats.prsKey),
          matching: find.text('1'),
        ),
        findsOneWidget,
      );
    });

    for (final status in [DayStatus.done, DayStatus.skipped]) {
      testWidgets('AC5 edge ${status.name}: meta, no rows', (tester) async {
        await pump(tester, records: [rec(24, status, 1)]);
        expect(find.textContaining('4 exercises · ~'), findsOneWidget);
        expect(find.text('Barbell Squat'), findsNothing);
      });
    }

    testWidgets('AC5 edge a workout with no exercises: no meta or pose', (
      tester,
    ) async {
      await pump(
        tester,
        workouts: const [
          WorkoutTemplate(id: 'legs', name: 'Legs', exercises: []),
        ],
      );
      expect(find.byType(RfPose), findsNothing);
      expect(find.text('Day 2 of 3 · Legs'), findsOneWidget);
    });

    testWidgets('AC6 edge the change is in lb too', (tester) async {
      await pump(
        tester,
        units: UnitSystem.imperial,
        snapshots: [
          BodySnapshot(id: 'a', date: d(18), weightKg: 74.2),
          BodySnapshot(id: 'b', date: d(11), weightKg: 74.8),
        ],
      );
      expect(find.text('−1.3 lb vs last'), findsOneWidget);
    });

    testWidgets('edge failing data: Today still shows, tiles "–"', (
      tester,
    ) async {
      await pump(tester, failing: true);
      expect(find.text('Day 2 of 3 · Legs'), findsOneWidget);
      for (final k in [
        HomeStats.weightKey,
        HomeStats.weekKey,
        HomeStats.prsKey,
      ]) {
        expect(
          find.descendant(of: find.byKey(k), matching: find.text('–')),
          findsOneWidget,
          reason: '$k',
        );
      }
    });

    testWidgets('AC7 edge failing snapshots claim nothing', (tester) async {
      await pump(tester, index: 2, failing: true);
      expect(find.text('Log a Body Snapshot'), findsOneWidget);
      expect(find.text('Your first one sets the baseline'), findsNothing);
    });

    for (final b in Brightness.values) {
      testWidgets('NFR-06 fits at 200 % text, 48 dp tiles, ${b.name}', (
        tester,
      ) async {
        for (final index in [1, 2]) {
          await pump(
            tester,
            index: index,
            textScale: 2,
            brightness: b,
            snapshots: [
              BodySnapshot(id: 'a', date: d(18), weightKg: 74.2),
              BodySnapshot(id: 'b', date: d(11), weightKg: 74.8),
            ],
          );
          expect(tester.takeException(), isNull);
          for (final k in [
            HomeStats.weightKey,
            HomeStats.weekKey,
            HomeStats.prsKey,
          ]) {
            expect(
              tester.getSize(find.byKey(k)).height,
              greaterThanOrEqualTo(RfSize.minTarget),
            );
          }
          await tester.pumpWidget(const SizedBox());
        }
      });
    }
  });
}
