import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/app/app.dart';
import 'package:repforge/app/router.dart';
import 'package:repforge/core/clock.dart';
import 'package:repforge/core/metrics/units.dart';
import 'package:repforge/features/body/domain/body_snapshot.dart';
import 'package:repforge/features/library/data/providers.dart';
import 'package:repforge/features/logger/domain/workout_session.dart';
import 'package:repforge/features/notifications/data/providers.dart';
import 'package:repforge/features/notifications/presentation/week_report_screen.dart';
import 'package:repforge/features/progress/domain/muscle_rules.dart';
import 'package:repforge/features/progress/presentation/muscle_section.dart';
import 'package:repforge/features/progress/presentation/progress_screen.dart';
import 'package:repforge/features/schedule/domain/cycle.dart';
import 'package:repforge/features/schedule/domain/day_record.dart';

import '../../../helpers/app_overrides.dart';
import '../../body/fake_body_repository.dart';
import '../../library/library_fakes.dart';
import '../../logger/fake_session_repository.dart';
import '../../schedule/fake_cycle_repository.dart';
import '../../schedule/fake_day_record_repository.dart';

// Today is Tue 24 Nov 2026: this week is 23–29, last week 16–22.
DateTime d(int day) => DateTime.utc(2026, 11, day);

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

WorkoutSession session(int day, double kg, int reps, {bool pr = false}) =>
    WorkoutSession(
      id: 's$day',
      name: 'Push',
      exercises: const [],
      date: d(day),
      startedAt: d(day).add(const Duration(hours: 9)),
      endedAt: d(day).add(const Duration(hours: 10)),
      sets: [
        LoggedSet(
          id: 'x$day',
          rowId: 'r',
          exerciseId: 'bench',
          setNo: 1,
          kg: kg,
          reps: reps,
          isPr: pr,
        ),
      ],
    );

// PRG-03: n sets of a catalog exercise on a day.
WorkoutSession lift(int day, String ex, int n) => WorkoutSession(
  id: 'l$day$ex',
  name: 'Lift',
  exercises: const [],
  date: d(day),
  startedAt: d(day).add(const Duration(hours: 7)),
  endedAt: d(day).add(const Duration(hours: 8)),
  sets: [
    for (var i = 0; i < n; i++)
      LoggedSet(
        id: 'l$day$ex$i',
        rowId: ex,
        exerciseId: ex,
        setNo: i + 1,
        kg: 60,
        reps: 8,
      ),
  ],
);

Future<void> pumpApp(
  WidgetTester tester, {
  UnitSystem units = UnitSystem.metric,
  bool withData = true,
  double textScale = 1,
  List<WorkoutSession> more = const [],
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(390, 844);
  addTearDown(tester.view.reset);
  final days = FakeDayRecordRepository(
    withData
        ? [
            rec(16, DayStatus.done),
            rec(17, DayStatus.rest),
            rec(18, DayStatus.done),
            rec(19, DayStatus.rest),
            rec(20, DayStatus.missed),
            rec(21, DayStatus.rest),
            rec(22, DayStatus.done),
            rec(23, DayStatus.rest),
          ]
        : const [],
  );
  final sessions = FakeSessionRepository(days: days);
  if (withData) {
    sessions.finishedList.addAll([
      session(10, 100, 5),
      session(16, 100, 5),
      session(22, 100, 10, pr: true),
    ]);
  }
  sessions.finishedList.addAll(more);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...signedInOverrides(
          cycles: FakeCycleRepository(withData ? [cycle] : const []),
          days: days,
          sessions: sessions,
          units: units,
          body: FakeBodyRepository(
            snapshots: withData
                ? [
                    BodySnapshot(id: 'b1', date: d(15), weightKg: 80),
                    BodySnapshot(id: 'b2', date: d(21), weightKg: 79.5),
                  ]
                : const [],
          ),
        ),
        exerciseCatalogProvider.overrideWith((ref) async => LibraryCatalog()),
        clockProvider.overrideWithValue(() => DateTime(2026, 11, 24, 8)),
      ],
      child: MediaQuery.withClampedTextScaling(
        minScaleFactor: textScale,
        maxScaleFactor: textScale,
        child: const RepForgeApp(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> openFromProgress(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Progress'),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(ProgressScreen.weekKey));
  await tester.pumpAndSettle();
}

String valueOf(WidgetTester tester, String key) => [
  for (final t in tester.widgetList<Text>(
    find.descendant(
      of: find.byKey(ValueKey('report.$key')),
      matching: find.byType(Text),
    ),
  ))
    t.data!,
].skip(1).join(' | ');

Future<void> previous(WidgetTester tester) async {
  await tester.tap(find.byKey(WeekReportScreen.previousKey));
  await tester.pumpAndSettle();
}

void main() {
  group('NTF-01 weekly report', () {
    testWidgets('AC3 Progress opens this week so far', (tester) async {
      await pumpApp(tester);
      await openFromProgress(tester);
      expect(find.byType(WeekReportScreen), findsOneWidget);
      expect(find.text('Nov 23 – Nov 29'), findsOneWidget);
      expect(find.text('This week so far'), findsOneWidget);
      // Push on 24, 26 and 28 still to come count as planned.
      expect(valueOf(tester, 'workouts'), '0 of 3');
      final next = tester.widget<IconButton>(
        find.byKey(WeekReportScreen.nextKey),
      );
      expect(next.onPressed, isNull);
    });

    testWidgets('AC3 last week: workouts, volume and change, PRs, streak, '
        'weight', (tester) async {
      await pumpApp(tester);
      await openFromProgress(tester);
      await previous(tester);
      expect(find.text('Nov 16 – Nov 22'), findsOneWidget);
      expect(find.text('This week so far'), findsNothing);
      expect(valueOf(tester, 'workouts'), '3 of 4');
      expect(valueOf(tester, 'volume'), '1,500 kg | +200% vs the week before');
      expect(valueOf(tester, 'prs'), '1');
      // Missed on the 20th; rest 21, done 22.
      expect(valueOf(tester, 'streak'), '2 days');
      expect(valueOf(tester, 'weight'), '−0.5 kg');
      expect(
        find.bySemanticsLabel(
          RegExp('Body weight.*down 0.5 kilograms', dotAll: true),
        ),
        findsOneWidget,
      );
    });

    testWidgets('AC3 swiping right goes back a week', (tester) async {
      await pumpApp(tester);
      await openFromProgress(tester);
      await tester.fling(find.byType(PageView), const Offset(300, 0), 1000);
      await tester.pumpAndSettle();
      expect(find.text('Nov 16 – Nov 22'), findsOneWidget);
    });

    testWidgets('AC3 imperial units', (tester) async {
      await pumpApp(tester, units: UnitSystem.imperial);
      await openFromProgress(tester);
      await previous(tester);
      expect(valueOf(tester, 'volume'), startsWith('3,307 lb'));
      expect(valueOf(tester, 'weight'), '−1.1 lb');
    });

    testWidgets('AC3 no weight logged, nothing the week before', (
      tester,
    ) async {
      await pumpApp(tester);
      await openFromProgress(tester);
      await previous(tester);
      await previous(tester);
      expect(find.text('Nov 9 – Nov 15'), findsOneWidget);
      // Before the cycle: the workout on the 10th still counts.
      expect(valueOf(tester, 'workouts'), '1 of 1');
      expect(
        valueOf(tester, 'volume'),
        '500 kg | Nothing the week before to compare',
      );
      expect(valueOf(tester, 'weight'), 'Not logged this week');
      await previous(tester);
      expect(find.text('Nothing planned or done this week.'), findsOneWidget);
    });

    testWidgets('AC2 a notification tap opens that week', (tester) async {
      await pumpApp(tester);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(Navigator).first),
      );
      openFromNotification(
        Routes.report(d(18)),
        container.read(routerProvider).go,
      );
      await tester.pumpAndSettle();
      expect(find.text('Nov 16 – Nov 22'), findsOneWidget);
      expect(valueOf(tester, 'workouts'), '3 of 4');
    });

    testWidgets('NFR-06 fits at 200 % text', (tester) async {
      await pumpApp(tester, textScale: 2);
      await openFromProgress(tester);
      await previous(tester);
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byKey(WeekReportScreen.previousKey)).height,
        greaterThanOrEqualTo(48),
      );
    });
  });

  group('PRG-03 weekly report muscles', () {
    // Last week: bench 8 sets → chest 8; squat 12 → legs 12 + 6 + 6 = 24.
    final lastWeek = [
      lift(18, 'Bench_Press', 8),
      lift(18, 'Barbell_Squat', 12),
    ];

    Future<void> scrollTo(WidgetTester tester, Finder f) => tester
        .scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).last);

    testWidgets('AC3 AC6 sets per muscle for the week and the focus tip', (
      tester,
    ) async {
      await pumpApp(tester, more: lastWeek);
      await openFromProgress(tester);
      await previous(tester);
      final tip = find.byKey(MuscleSection.tipKey);
      await scrollTo(tester, tip);
      expect(find.text('Sets per muscle'), findsOneWidget);
      expect(
        tester
            .getSemantics(find.byKey(MuscleSection.barKey(MuscleGroup.legs)))
            .label,
        'Legs, 24 sets',
      );
      expect(
        find.textContaining(
          'Of the groups you trained, Chest got 8 sets, under 10. Add 2 sets next week.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('AC7 a week with no sets: empty text and no tip', (
      tester,
    ) async {
      await pumpApp(tester, more: lastWeek);
      await openFromProgress(tester);
      await scrollTo(tester, find.text('No sets this week'));
      expect(find.text('No sets this week'), findsOneWidget);
      expect(find.byKey(MuscleSection.tipKey), findsNothing);
    });
  });
}
