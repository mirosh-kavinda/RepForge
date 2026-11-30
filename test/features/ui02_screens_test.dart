import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/app/app.dart';
import 'package:repforge/app/router.dart';
import 'package:repforge/app/widgets/rf_art.dart';
import 'package:repforge/core/clock.dart';
import 'package:repforge/features/library/data/providers.dart';
import 'package:repforge/features/library/presentation/exercise_detail_screen.dart';
import 'package:repforge/features/library/presentation/exercise_picker_screen.dart';
import 'package:repforge/features/logger/domain/workout_session.dart';
import 'package:repforge/features/logger/presentation/logger_screen.dart';
import 'package:repforge/features/notifications/data/providers.dart';
import 'package:repforge/features/notifications/domain/week_report.dart';
import 'package:repforge/features/onboarding/presentation/goal_level_screen.dart';
import 'package:repforge/features/schedule/domain/cycle.dart';
import 'package:repforge/features/schedule/domain/day_record.dart';
import 'package:repforge/features/workout/domain/workout_template.dart';

import '../helpers/app_overrides.dart';
import '../helpers/pump_themed.dart';
import 'logger/fake_session_repository.dart';
import 'schedule/fake_cycle_repository.dart';
import 'schedule/fake_day_record_repository.dart';
import 'workout/fakes.dart';

const squat = SessionExercise(
  id: 'r1',
  exerciseId: 'Barbell_Squat',
  name: 'Barbell Squat',
);

WorkoutSession session({bool pr = false, bool ended = true}) => WorkoutSession(
  id: 'w',
  name: 'Legs',
  exercises: const [squat],
  date: DateTime.utc(2026, 11, 23),
  startedAt: DateTime.utc(2026, 11, 23, 8),
  endedAt: ended ? DateTime.utc(2026, 11, 23, 9) : null,
  sets: [
    LoggedSet(
      id: 's',
      rowId: 'r1',
      exerciseId: 'Barbell_Squat',
      setNo: 1,
      kg: 100,
      reps: 5,
      isPr: pr,
    ),
  ],
);

Future<void> open(
  WidgetTester tester,
  String route, {
  double textScale = 1,
  bool pr = false,
  bool active = false,
  WeekReport? week,
  SessionExercise row = squat,
  bool customSquat = false,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(420, 1600);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final sessions = FakeSessionRepository(
    active: active ? session(ended: false).copyWith(exercises: [row]) : null,
  );
  if (!active) sessions.finishedList.add(session(pr: pr));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...signedInOverrides(
          sessions: sessions,
          templates: FakeTemplateRepository(const [
            WorkoutTemplate(
              id: 'legs',
              name: 'Legs',
              exercises: [
                TemplateExercise(id: 'r1', exerciseId: 'Barbell_Squat'),
              ],
            ),
          ]),
          cycles: FakeCycleRepository([
            Cycle(
              id: 'c',
              name: 'C',
              days: const [
                CycleDay(id: 'd0', workoutId: 'legs'),
                CycleDay(id: 'd1'),
              ],
              isActive: true,
              startDate: DateTime.utc(2026, 11, 23),
              startDayIndex: 0,
            ),
          ]),
          days: FakeDayRecordRepository([
            DayRecord(
              id: 'x',
              cycleId: 'c',
              date: DateTime.utc(2026, 11, 23),
              dayId: 'd0',
              dayIndex: 0,
              status: DayStatus.done,
            ),
          ]),
        ),
        exerciseCatalogProvider.overrideWith((ref) async => FakeCatalog()),
        if (customSquat)
          exerciseByIdProvider.overrideWith(
            (ref, id) async =>
                (await FakeCatalog().byId(id))?.copyWith(custom: true),
          ),
        if (week != null)
          weekSummaryProvider.overrideWith((ref, _) async => week),
        clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 2, 10)),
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

Finder art(RfArtwork a) =>
    find.byWidgetPredicate((w) => w is RfArt && w.art == a);

void main() {
  group('UI-02', () {
    for (final (name, route) in [
      ('library', Routes.library),
      ('workout editor', Routes.workoutEdit('legs')),
      ('summary', Routes.summary('w')),
    ]) {
      testWidgets('AC1 $name shows poses; edge not at large text', (
        tester,
      ) async {
        await open(tester, route);
        expect(art(RfArtwork.squat), findsWidgets);
        await tester.pumpWidget(const SizedBox());
        await open(tester, route, textScale: 1.5);
        expect(art(RfArtwork.squat), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('AC1 the picker shows poses', (tester) async {
      await pumpThemed(
        tester,
        const SizedBox(
          height: 700,
          child: ExercisePickerScreen(alreadyAdded: {}, capacity: 3),
        ),
        overrides: [
          ...signedInOverrides(),
          exerciseCatalogProvider.overrideWith((ref) async => FakeCatalog()),
        ],
      );
      expect(art(RfArtwork.squat), findsWidgets);
    });

    testWidgets('AC2 detail with no pictures shows the pose', (tester) async {
      await open(tester, Routes.exercise('Barbell_Squat'));
      expect(art(RfArtwork.squat), findsOneWidget);
    });

    for (final (name, route) in [
      ('Schedule', Routes.schedule),
      ('cycle editor', Routes.cycleEdit('c')),
    ]) {
      testWidgets('AC3 $name: workout and rest poses', (tester) async {
        await open(tester, route);
        expect(art(RfArtwork.squat), findsOneWidget);
        expect(art(RfArtwork.stretch), findsOneWidget);
      });
    }

    testWidgets('AC4 each onboarding goal has its pose', (tester) async {
      await pumpThemed(
        tester,
        const SizedBox(height: 780, child: GoalLevelScreen()),
        overrides: signedInOverrides(),
      );
      for (final a in [
        RfArtwork.curl,
        RfArtwork.deadlift,
        RfArtwork.run,
        RfArtwork.plank,
      ]) {
        expect(art(a), findsOneWidget, reason: a.name);
      }
    });

    testWidgets('AC1 AC5 AC6 logger: pose, progress, plan; name opens detail '
        'and Back returns', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester, Routes.workout, active: true);
      expect(art(RfArtwork.squat), findsOneWidget);
      expect(find.text('1 of 3 sets'), findsOneWidget);
      expect(find.text('3 × 8–12'), findsOneWidget);
      final name = find.bySemanticsLabel('Barbell Squat, 3 × 8–12');
      expect(name, findsOneWidget);
      expect(tester.getSize(name).height, greaterThanOrEqualTo(48));
      await tester.tap(find.text('Barbell Squat'));
      await tester.pumpAndSettle();
      expect(find.byType(ExerciseDetailScreen), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(ExerciseDetailScreen), findsNothing);
      expect(find.byType(LoggerScreen), findsOneWidget);
      handle.dispose();
    });

    testWidgets('AC6 pushed from Home: detail is read-only, also for a custom '
        'exercise', (tester) async {
      await open(tester, Routes.home, active: true, customSquat: true);
      unawaited(
        ProviderScope.containerOf(
          tester.element(find.byType(RepForgeApp)),
        ).read(routerProvider).push<void>(Routes.workout),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(LoggerScreen),
          matching: find.text('Barbell Squat'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ExerciseDetailScreen), findsOneWidget);
      for (final k in [
        ExerciseDetailScreen.editKey,
        ExerciseDetailScreen.deleteKey,
        ExerciseDetailScreen.addKey,
      ]) {
        expect(find.byKey(k), findsNothing, reason: '$k');
      }
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(LoggerScreen), findsOneWidget);
    });

    for (final (row, plan) in [
      (squat.copyWith(repMin: 5, repMax: 5), '3 × 5'),
      (squat.copyWith(kind: TargetKind.time, seconds: 45), '3 × 45 s'),
    ]) {
      testWidgets('AC6 shows "$plan"', (tester) async {
        await open(tester, Routes.workout, active: true, row: row);
        expect(find.text(plan), findsOneWidget);
      });
    }

    for (final pr in [true, false]) {
      testWidgets('AC7 summary trophy only with PRs: $pr', (tester) async {
        await open(tester, Routes.summary('w'), pr: pr);
        expect(art(RfArtwork.trophy), pr ? findsOneWidget : findsNothing);
      });
    }

    for (final (done, planned, shown) in [
      (4, 4, true),
      (3, 4, false),
      (0, 0, false),
    ]) {
      testWidgets('AC7 report trophy for a full week only: $done/$planned', (
        tester,
      ) async {
        await open(
          tester,
          '/report/2026-11-23',
          week: WeekReport(
            start: DateTime.utc(2026, 11, 23),
            done: done,
            planned: planned,
            volumeKg: 0,
            volumeChangePct: null,
            prs: 0,
            streak: 0,
            weightChangeKg: null,
          ),
        );
        final matcher = shown ? findsOneWidget : findsNothing;
        expect(art(RfArtwork.trophy), matcher);
        expect(find.text('Perfect week'), matcher);
      });
    }

    testWidgets('AC8 Body Snapshot shows the measuring outline', (
      tester,
    ) async {
      await open(tester, Routes.bodyNew);
      expect(art(RfArtwork.bodyOutline), findsOneWidget);
    });

    testWidgets('AC9 Profile groups its rows', (tester) async {
      await open(tester, Routes.profile);
      expect(find.text('Training'), findsOneWidget);
      expect(find.text('App'), findsOneWidget);
      final app = tester.getTopLeft(find.text('App')).dy;
      for (final s in ['Default rest', 'Plates']) {
        expect(tester.getTopLeft(find.text(s)).dy, lessThan(app));
      }
      for (final s in ['Notifications', 'Backup and sync', 'Export my data']) {
        expect(tester.getTopLeft(find.text(s)).dy, greaterThan(app));
      }
    });

    for (final (name, route) in [
      ('logger', Routes.workout),
      ('schedule', Routes.schedule),
      ('profile', Routes.profile),
      ('body form', Routes.bodyNew),
    ]) {
      testWidgets('NFR-06 $name fits at 200 % text', (tester) async {
        await open(
          tester,
          route,
          textScale: 2,
          active: route == Routes.workout,
        );
        expect(tester.takeException(), isNull);
      });
    }
  });
}
