import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/app/app.dart';
import 'package:repforge/app/router.dart';
import 'package:repforge/core/clock.dart';
import 'package:repforge/features/library/data/providers.dart';
import 'package:repforge/features/library/presentation/exercise_picker_screen.dart';
import 'package:repforge/features/logger/domain/workout_session.dart';
import 'package:repforge/features/logger/presentation/exercise_pager.dart';
import 'package:repforge/features/logger/presentation/logger_screen.dart';

import '../../../helpers/app_overrides.dart';
import '../../workout/fakes.dart';
import '../fake_session_repository.dart';

SessionExercise row(String id, String name) => SessionExercise(
  id: id,
  exerciseId: name.replaceAll(' ', '_'),
  name: name,
  plannedSets: 2,
);

LoggedSet logged(String rowId, int n) => LoggedSet(
  id: '$rowId.$n',
  rowId: rowId,
  exerciseId: 'x',
  setNo: n,
  kg: 50,
  reps: 8,
);

final three = [
  row('a', 'Barbell Squat'),
  row('b', 'Leg Press'),
  row('c', 'Plank'),
];

late FakeSessionRepository sessions;

Future<void> open(
  WidgetTester tester, {
  List<SessionExercise>? rows,
  List<LoggedSet> sets = const [],
  Rest? rest,
  double textScale = 1,
  double height = 1400,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = Size(390, height);
  addTearDown(tester.view.reset);
  sessions = FakeSessionRepository(
    active: WorkoutSession(
      id: 's',
      name: 'Legs',
      exercises: rows ?? three,
      sets: sets,
      rest: rest,
      date: DateTime.utc(2026, 11, 23),
      startedAt: DateTime.utc(2026, 11, 23, 9),
    ),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...signedInOverrides(sessions: sessions),
        exerciseCatalogProvider.overrideWith((ref) async => FakeCatalog()),
        clockProvider.overrideWithValue(() => DateTime(2026, 11, 23, 10)),
      ],
      child: MediaQuery.withClampedTextScaling(
        minScaleFactor: textScale,
        maxScaleFactor: textScale,
        child: const RepForgeApp(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  ProviderScope.containerOf(
    tester.element(find.byType(RepForgeApp)),
  ).read(routerProvider).go(Routes.workout);
  await tester.pumpAndSettle();
}

Finder card(String name) => find.byTooltip('Actions for $name');

void shows(String name) {
  for (final r in sessions.active!.exercises) {
    expect(
      card(r.name),
      r.name == name ? findsOneWidget : findsNothing,
      reason: r.name,
    );
  }
}

Future<void> tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

Future<void> next(WidgetTester t) => tap(t, find.byKey(ExercisePager.nextKey));
Future<void> previous(WidgetTester t) =>
    tap(t, find.byKey(ExercisePager.previousKey));
Future<void> toggle(WidgetTester tester) async {
  await tester.tap(find.byKey(LoggerScreen.viewKey));
  await tester.pumpAndSettle();
}

void main() {
  group('UI-04 one exercise at a time', () {
    testWidgets('AC1 opens on the first with sets left', (tester) async {
      await open(tester, sets: [logged('a', 1), logged('a', 2)]);
      shows('Leg Press');
    });

    testWidgets('AC1 opens on what the rest bar says is next', (tester) async {
      await open(tester, rest: const Rest(nextRowId: 'c', nextSetNo: 1));
      shows('Plank');
    });

    testWidgets('AC2 AC3 position, and Next and Previous by name', (
      tester,
    ) async {
      await open(tester);
      shows('Barbell Squat');
      expect(find.text('Exercise 1 of 3'), findsOneWidget);
      expect(find.byKey(ExercisePager.previousKey), findsNothing);
      expect(find.text('Next: Leg Press'), findsOneWidget);
      await next(tester);
      shows('Leg Press');
      expect(find.text('Previous: Barbell Squat'), findsOneWidget);
      await next(tester);
      shows('Plank');
      expect(find.text('Exercise 3 of 3'), findsOneWidget);
      expect(find.byKey(ExercisePager.nextKey), findsNothing);
      await previous(tester);
      shows('Leg Press');
    });

    testWidgets('AC3 from the top, and read out', (tester) async {
      await open(
        tester,
        height: 600,
        // Long enough that the next one could also stay scrolled down.
        rows: [for (final r in three) r.copyWith(plannedSets: 8)],
      );
      await next(tester);
      expect(
        tester.takeAnnouncements().map((a) => a.message),
        contains('Leg Press, exercise 2 of 3'),
      );
      expect(
        tester.getTopLeft(card('Leg Press')).dy,
        inInclusiveRange(56, 250),
        reason: 'scrolled back to the top',
      );
    });

    testWidgets('AC4 one tap to every exercise, one tap back', (tester) async {
      await open(tester, height: 2400);
      await next(tester);
      await toggle(tester);
      for (final r in three) {
        expect(card(r.name), findsOneWidget);
      }
      expect(find.byType(ExercisePager), findsNothing);
      await toggle(tester);
      shows('Leg Press');
    });

    testWidgets('AC5 logging the last set does not move on', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester);
      await tap(tester, find.bySemanticsLabel('Log set 1'));
      await tap(tester, find.bySemanticsLabel('Log set 2'));
      expect(sessions.active!.sets, hasLength(2));
      shows('Barbell Squat');
      handle.dispose();
    });

    testWidgets('AC6 an added exercise shows', (tester) async {
      await open(tester, rows: three.sublist(0, 1));
      await tap(tester, find.byKey(LoggerScreen.addExerciseKey));
      await tester.tap(find.text('Leg Press'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ExercisePickerScreen.addKey));
      await tester.pumpAndSettle();
      shows('Leg Press');
    });

    for (final (what, sets) in [
      ('nothing logged', <LoggedSet>[]),
      ('a set logged', [logged('a', 1)]),
    ]) {
      testWidgets('AC6 what replaces a swapped one shows: $what', (
        tester,
      ) async {
        await open(tester, rows: three.sublist(0, 2), sets: sets);
        await tap(tester, card('Barbell Squat'));
        await tester.tap(find.text('Swap exercise'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Romanian Deadlift'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(ExercisePickerScreen.addKey));
        await tester.pumpAndSettle();
        shows('Romanian Deadlift');
      });
    }

    testWidgets('AC7 unlogged values survive Next and the full list', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await open(tester, height: 700);
      await tap(tester, find.byIcon(Icons.add).first);
      await next(tester);
      await previous(tester);
      await toggle(tester);
      // Far enough down that a lazy list would have dropped the first card.
      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, -2000),
      );
      await tester.pumpAndSettle();
      await toggle(tester);
      await tap(tester, find.bySemanticsLabel('Log set 1'));
      expect(sessions.active!.sets.single.kg, 2.5);
      handle.dispose();
    });

    testWidgets('edge one exercise has no pager; none only Add', (
      tester,
    ) async {
      await open(tester, rows: three.sublist(0, 1));
      expect(find.textContaining('Exercise 1 of'), findsNothing);
      await sessions.setExercises('s', []);
      await tester.pumpAndSettle();
      expect(find.byKey(LoggerScreen.addExerciseKey), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('edge the one shown goes: the nearest shows', (tester) async {
      await open(tester);
      await next(tester);
      await next(tester);
      await sessions.setExercises('s', three.sublist(0, 2));
      await tester.pumpAndSettle();
      shows('Leg Press');
    });

    testWidgets('NFR-06 200 % text, 48 dp', (tester) async {
      await open(tester, textScale: 2, height: 844);
      await next(tester);
      for (final k in [ExercisePager.nextKey, ExercisePager.previousKey]) {
        await tester.ensureVisible(find.byKey(k));
        expect(tester.getSize(find.byKey(k)).height, greaterThanOrEqualTo(48));
      }
      expect(
        tester.getSize(find.byKey(LoggerScreen.viewKey)).height,
        greaterThanOrEqualTo(48),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
