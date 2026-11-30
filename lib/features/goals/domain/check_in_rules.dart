import '../../../core/metrics/projection.dart';
import '../../progress/domain/progress_rules.dart' show weekStart;
import 'goal.dart';
import 'goal_check_in.dart';
import 'goal_rules.dart';

// AC1: the week just ended, as its Monday. [today] is the phone's calendar
// day as a UTC midnight.
DateTime checkInWeek(DateTime today) {
  final monday = weekStart(today);
  return DateTime.utc(monday.year, monday.month, monday.day - 7);
}

// AC1: where [g] stood at the end of [week]'s Sunday; [history] oldest first.
GoalCheckIn checkInFor(
  Goal g,
  List<Measurement> history,
  DateTime week, {
  required String id,
  required DateTime now,
}) {
  final sunday = DateTime.utc(week.year, week.month, week.day + 6);
  final status = goalStatus(g, [
    for (final m in history)
      if (!m.date.isAfter(sunday)) m,
  ], sunday);
  return GoalCheckIn(
    id: id,
    goalId: g.id,
    week: week,
    value: status.current,
    projection: status.projection,
    pace: status.pace,
    createdAt: now,
  );
}

DateTime _localDay(DateTime t) {
  final l = t.toLocal();
  return DateTime.utc(l.year, l.month, l.day);
}

// AC1, AC9, edges: last week's check-in for every active goal made before
// this week that has none. Missed weeks are never filled in. A goal whose
// history isn't in [histories] waits for the next run.
List<GoalCheckIn> dueCheckIns({
  required List<Goal> goals,
  required Map<String, List<GoalCheckIn>> existing,
  required Map<String, List<Measurement>> histories,
  required DateTime today,
  required DateTime now,
  required String Function() newId,
}) {
  final week = checkInWeek(today);
  final thisMonday = weekStart(today);
  return [
    for (final g in goals)
      if (g.isActive &&
          _localDay(g.createdAt).isBefore(thisMonday) &&
          !(existing[g.id] ?? const []).any((c) => c.week == week))
        if (histories[g.id] case final h?)
          checkInFor(g, h, week, id: newId(), now: now),
  ];
}

sealed class Drift {
  const Drift();
}

// AC4 (a): the projected date moved [weeks] or more later.
final class DriftLater extends Drift {
  const DriftLater(this.weeks);

  final int weeks;

  @override
  bool operator ==(Object other) => other is DriftLater && other.weeks == weeks;

  @override
  int get hashCode => weeks.hashCode;

  @override
  String toString() => 'DriftLater($weeks)';
}

// AC4 (b).
final class FellBehind extends Drift {
  const FellBehind();

  @override
  bool operator ==(Object other) => other is FellBehind;

  @override
  int get hashCode => 0;

  @override
  String toString() => 'FellBehind()';
}

const driftDays = 14;

// AC4, edges: why [newer] has drifted from [older], or null.
Drift? drift(GoalCheckIn older, GoalCheckIn newer) {
  if ((older.projectedOn, newer.projectedOn) case (final a?, final b?)) {
    final days = b.difference(a).inDays;
    if (days >= driftDays) return DriftLater(days ~/ 7);
  }
  if (older.pace == Pace.onPace && newer.pace == Pace.behind) {
    return const FellBehind();
  }
  return null;
}

// AC4: from the two latest check-ins ([checkIns] newest first).
Drift? driftOf(List<GoalCheckIn> checkIns) =>
    checkIns.length < 2 ? null : drift(checkIns[1], checkIns[0]);

// AC6: drifting at the latest check-in and not at the one before.
bool becameDrifting(List<GoalCheckIn> checkIns) =>
    driftOf(checkIns) != null &&
    (checkIns.length < 3 || drift(checkIns[2], checkIns[1]) == null);

// AC3: the move since the latest check-in, or null with nothing to compare.
double? changeSince(double? current, List<GoalCheckIn> checkIns) {
  final last = checkIns.firstOrNull?.value;
  if (current == null || last == null) return null;
  return current - last;
}
