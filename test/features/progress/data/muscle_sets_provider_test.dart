import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/core/clock.dart';
import 'package:repforge/features/library/data/providers.dart';
import 'package:repforge/features/library/domain/exercise.dart';
import 'package:repforge/features/logger/domain/workout_session.dart';
import 'package:repforge/features/progress/data/providers.dart';

import '../../../helpers/app_overrides.dart';
import '../../library/library_fakes.dart';
import '../../logger/fake_session_repository.dart';

DateTime d(int day) => DateTime.utc(2026, 11, day);

WorkoutSession workout(String id, DateTime date, Map<String, int> sets) =>
    WorkoutSession(
      id: id,
      name: id,
      exercises: const [],
      date: date,
      startedAt: date,
      endedAt: date.add(const Duration(hours: 1)),
      sets: [
        for (final MapEntry(key: ex, value: n) in sets.entries)
          for (var i = 0; i < n; i++)
            LoggedSet(
              id: '$id-$ex-$i',
              rowId: ex,
              exerciseId: ex,
              setNo: i + 1,
              kg: 50,
              reps: 8,
            ),
      ],
    );

void main() {
  test('PRG-03 AC1 AC3 counts finished sets in [from, to) with catalog and '
      'custom muscles; unknown exercises count nowhere', () async {
    final sessions = FakeSessionRepository()
      ..finishedList.addAll([
        workout('before', d(16), {'Bench_Press': 5}),
        workout('in', d(18), {'Bench_Press': 3, 'Barbell_Squat': 2}),
        workout('custom', d(22), {'my_row': 2, 'gone': 4}),
        workout('after', d(23), {'Bench_Press': 9}),
      ]);
    final catalog = _Catalog({
      for (final e in libraryExercises) e.id: e,
      'my_row': ex(
        'my_row',
        'My row',
        [Muscle.lats],
        secondary: [Muscle.biceps],
      ),
    });
    final c = ProviderContainer(
      overrides: [
        ...signedInOverrides(sessions: sessions),
        exerciseCatalogProvider.overrideWith((ref) async => catalog),
        clockProvider.overrideWithValue(() => DateTime(2026, 11, 24, 8)),
      ],
    );
    addTearDown(c.dispose);

    final m = await c.read(muscleSetsInProvider(d(17), d(23)).future);
    expect(m.muscles, {
      Muscle.chest: 3,
      Muscle.quadriceps: 2,
      Muscle.glutes: 1,
      Muscle.hamstrings: 1,
      Muscle.lats: 2,
      Muscle.biceps: 1,
    });
  });

  test('PRG-03 AC1 a workout in progress counts nothing; edge: one crossing '
      'midnight counts on the day it was started for', () async {
    final late = workout('late', d(22), {'Bench_Press': 4}).copyWith(
      startedAt: d(22).add(const Duration(hours: 23, minutes: 30)),
      endedAt: d(23).add(const Duration(minutes: 40)),
    );
    final live = WorkoutSession(
      id: 'live',
      name: 'live',
      exercises: const [],
      date: d(22),
      startedAt: d(22),
      sets: [
        const LoggedSet(
          id: 'x',
          rowId: 'Bench_Press',
          exerciseId: 'Bench_Press',
          setNo: 1,
          kg: 50,
          reps: 8,
        ),
      ],
    );
    final sessions = FakeSessionRepository(active: live)
      ..finishedList.add(late);
    final c = ProviderContainer(
      overrides: [
        ...signedInOverrides(sessions: sessions),
        exerciseCatalogProvider.overrideWith((ref) async => LibraryCatalog()),
        clockProvider.overrideWithValue(() => DateTime(2026, 11, 24, 8)),
      ],
    );
    addTearDown(c.dispose);

    expect((await c.read(muscleSetsInProvider(d(22), d(23)).future)).muscles, {
      Muscle.chest: 4,
    });
    expect(
      (await c.read(muscleSetsInProvider(d(23), d(24)).future)).muscles,
      isEmpty,
    );
  });

  test('LOG-04 AC3 AC4 warm-ups count for no muscle; drop sets do', () async {
    final w = workout('in', d(18), {'Bench_Press': 3});
    final sessions = FakeSessionRepository()
      ..finishedList.add(
        w.copyWith(
          sets: [
            w.sets[0].copyWith(kind: SetKind.warmUp),
            w.sets[1],
            w.sets[2].copyWith(kind: SetKind.drop),
          ],
        ),
      );
    final c = ProviderContainer(
      overrides: [
        ...signedInOverrides(sessions: sessions),
        exerciseCatalogProvider.overrideWith(
          (ref) async => _Catalog({for (final e in libraryExercises) e.id: e}),
        ),
        clockProvider.overrideWithValue(() => DateTime(2026, 11, 24, 8)),
      ],
    );
    addTearDown(c.dispose);
    final m = await c.read(muscleSetsInProvider(d(17), d(23)).future);
    expect(m.muscles[Muscle.chest], 2);
  });
}

class _Catalog extends LibraryCatalog {
  _Catalog(this._all);

  final Map<String, Exercise> _all;

  @override
  Future<Exercise?> byId(String id) async => _all[id];
}
