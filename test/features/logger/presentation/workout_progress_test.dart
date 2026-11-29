import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/core/clock.dart';
import 'package:repforge/features/logger/data/providers.dart';
import 'package:repforge/features/logger/domain/workout_session.dart';
import 'package:repforge/features/logger/presentation/workout_progress.dart';

import '../../../helpers/pump_themed.dart';
import '../fake_session_repository.dart';

LoggedSet set(int n, {SetKind kind = SetKind.working}) => LoggedSet(
  id: 's$n',
  rowId: 'r',
  exerciseId: 'x',
  setNo: n,
  kg: 10,
  reps: 5,
  kind: kind,
);

void main() {
  group('UI-02 workout progress', () {
    test('AC5 edge elapsed text', () {
      expect(elapsedText(const Duration(seconds: -5)), '0:00');
      expect(elapsedText(const Duration(minutes: 4, seconds: 5)), '4:05');
      expect(
        elapsedText(const Duration(hours: 1, minutes: 2, seconds: 9)),
        '1:02:09',
      );
    });

    testWidgets('AC5 time ticks; sets, bar and one label', (tester) async {
      final handle = tester.ensureSemantics();
      var now = DateTime.utc(2026, 11, 23, 10, 0, 59);
      final session = WorkoutSession(
        id: 'w',
        name: 'Legs',
        exercises: const [
          SessionExercise(id: 'r', exerciseId: 'x', name: 'X', plannedSets: 3),
        ],
        date: DateTime.utc(2026, 11, 23),
        startedAt: DateTime.utc(2026, 11, 23, 10),
        sets: [set(1)],
      );
      await pumpThemed(
        tester,
        WorkoutProgress(session: session),
        overrides: [
          // Last time's warm-up is a row on top of the three (edge).
          sessionRepositoryProvider.overrideWithValue(
            FakeSessionRepository(
              last: {
                'x': {1: set(1, kind: SetKind.warmUp)},
              },
            ),
          ),
          clockProvider.overrideWithValue(() => now),
        ],
      );
      expect(find.text('0:59'), findsOneWidget);
      expect(find.text('1 of 4 sets'), findsOneWidget);
      expect(
        tester
            .widget<LinearProgressIndicator>(find.byKey(WorkoutProgress.barKey))
            .value,
        0.25,
      );
      expect(find.bySemanticsLabel('1 of 4 sets'), findsOneWidget);
      final bar = tester.widget(find.byKey(WorkoutProgress.barKey));
      now = now.add(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('1:00'), findsOneWidget);
      expect(
        identical(tester.widget(find.byKey(WorkoutProgress.barKey)), bar),
        isTrue,
        reason: 'NFR-01 only the time redraws',
      );
      handle.dispose();
    });
  });
}
