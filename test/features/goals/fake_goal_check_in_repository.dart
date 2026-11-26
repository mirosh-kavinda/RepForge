import 'dart:async';

import 'package:repforge/features/goals/domain/goal_check_in.dart';
import 'package:repforge/features/goals/domain/goal_check_in_repository.dart';

class FakeGoalCheckInRepository implements GoalCheckInRepository {
  FakeGoalCheckInRepository([List<GoalCheckIn> initial = const []]) {
    all.addAll(initial);
  }

  final all = <GoalCheckIn>[];
  final _changes = StreamController<void>.broadcast();
  Object? failWith;

  Map<String, List<GoalCheckIn>> get byGoal {
    final out = <String, List<GoalCheckIn>>{};
    for (final c in all) {
      (out[c.goalId] ??= []).add(c);
    }
    for (final l in out.values) {
      l.sort((a, b) => b.week.compareTo(a.week));
    }
    return out;
  }

  Stream<T> _watch<T>(T Function() read) async* {
    yield read();
    await for (final _ in _changes.stream) {
      yield read();
    }
  }

  @override
  Stream<List<GoalCheckIn>> watchFor(String goalId) =>
      _watch(() => byGoal[goalId] ?? const []);

  @override
  Stream<Map<String, List<GoalCheckIn>>> watchAll() => _watch(() => byGoal);

  @override
  Future<void> record(List<GoalCheckIn> checkIns) async {
    if (failWith case final e?) throw e;
    for (final c in checkIns) {
      if (!all.any((x) => x.goalId == c.goalId && x.week == c.week)) all.add(c);
    }
    _changes.add(null);
  }
}
