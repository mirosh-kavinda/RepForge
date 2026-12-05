import '../../../core/metrics/adherence.dart' as m;
import '../../../core/metrics/strength.dart' as metrics;
import '../../body/domain/body_snapshot.dart';
import '../../logger/domain/set_kinds.dart';
import '../../progress/domain/adherence_rules.dart';
import '../../progress/domain/progress_rules.dart';

// NTF-01 AC2, AC3: one Monday–Sunday week.
class WeekReport {
  const WeekReport({
    required this.start,
    required this.done,
    required this.planned,
    required this.volumeKg,
    required this.volumeChangePct,
    required this.prs,
    required this.streak,
    required this.weightChangeKg,
    this.weightKg,
  });

  final DateTime start;
  final int done;
  final int planned;
  final double volumeKg;
  // Null when the week before had no volume.
  final double? volumeChangePct;
  final int prs;
  // At the end of the week, or today for the week in progress.
  final int streak;
  // Null unless weight was logged this week and there's one to compare.
  final double? weightChangeKg;
  // The week's last weigh-in, shown when there is none before to compare.
  final double? weightKg;

  DateTime get end => DateTime.utc(start.year, start.month, start.day + 6);

  // AC2: no report for such a week.
  bool get isEmpty => done == 0 && planned == 0;
}

bool _within(DateTime d, DateTime from, DateTime to) =>
    !d.isBefore(from) && !d.isAfter(to);

// LOG-04 AC3, AC4: drop sets count, warm-ups don't.
double _volume(Iterable<DatedSet> sets) =>
    metrics.volume([for (final x in sets) ?forVolume(x.set)]);

// The active rolling cycle: its training days, length, and its first day
// here (AC3 amendment).
typedef CyclePace = ({int training, int length, DateTime since});

// [history] oldest first as [dayHistory] gives it; [stillPlanned] the
// week's training days not yet reached (they count as planned, AC2).
// [rolling]: the active cycle rolls, so a missed day only waits. From its
// first day on, planned is its pace, not every waiting day; days before keep
// their own records (another cycle, or none).
WeekReport weekReport({
  required DateTime weekOf,
  required List<DatedStatus> history,
  List<DateTime> stillPlanned = const [],
  required List<DatedSet> sets,
  required List<BodySnapshot> snapshots,
  CyclePace? rolling,
}) {
  final start = weekStart(weekOf);
  final end = DateTime.utc(start.year, start.month, start.day + 6);
  final before = DateTime.utc(start.year, start.month, start.day - 7);
  final dayBefore = DateTime.utc(start.year, start.month, start.day - 1);

  final days = m.trainingDays([
    for (final x in history)
      if (_within(x.date, start, end)) x.status,
  ]);
  final upTo = [
    for (final x in history)
      if (!x.date.isAfter(end)) x.status,
  ];
  final week = [
    for (final x in sets)
      if (_within(x.date, start, end)) x,
  ];
  // Edge: a workout on a date with no schedule record (no cycle, or before
  // one) is done, and was meant: it counts as planned too.
  final scheduled = {
    for (final x in history)
      if (_within(x.date, start, end)) x.date,
  };
  final unscheduled = {
    for (final x in week)
      if (!scheduled.contains(x.date)) x.date,
  }.length;
  final volume = _volume(week);
  final previous = _volume([
    for (final x in sets)
      if (_within(x.date, before, dayBefore)) x,
  ]);

  final weights = [
    for (final s in snapshots)
      if (s.weightKg case final w? when !s.date.isAfter(end)) (s.date, w),
  ]..sort((a, b) => a.$1.compareTo(b.$1));
  final inWeek = [
    for (final w in weights)
      if (!w.$1.isBefore(start)) w,
  ];
  final earlier = [
    for (final w in weights)
      if (w.$1.isBefore(start)) w,
  ];
  final base = earlier.isNotEmpty
      ? earlier.last
      : (inWeek.length > 1 ? inWeek.first : null);

  final done = days.done + unscheduled;
  var planned =
      days.planned +
      unscheduled +
      stillPlanned.where((d) => _within(d, start, end)).length;
  if (rolling != null && rolling.length > 0 && !rolling.since.isAfter(end)) {
    final since = rolling.since;
    bool before(DateTime d) => d.isBefore(since);
    final earlier = m.trainingDays([
      for (final x in history)
        if (_within(x.date, start, end) && before(x.date)) x.status,
    ]);
    final unscheduledDates = {
      for (final x in week)
        if (!scheduled.contains(x.date)) x.date,
    };
    final unscheduledBefore = unscheduledDates.where(before).length;
    final doneFrom =
        days.done - earlier.done + unscheduledDates.length - unscheduledBefore;
    final from = since.isAfter(start) ? since : start;
    final covered = end.difference(from).inDays + 1;
    // Halves round down: a train / rest cycle is 3 a week, not 4.
    final pace = (covered * rolling.training / rolling.length - 0.5).ceil();
    planned =
        earlier.planned +
        unscheduledBefore +
        (pace < doneFrom ? doneFrom : pace);
  }

  return WeekReport(
    start: start,
    done: done,
    planned: planned,
    volumeKg: volume,
    volumeChangePct: previous == 0
        ? null
        : (volume - previous) * 100 / previous,
    prs: week.where((x) => x.set.isPr).length,
    streak: m.cycleStreak(upTo),
    weightChangeKg: inWeek.isEmpty || base == null
        ? null
        : inWeek.last.$2 - base.$2,
    weightKg: inWeek.lastOrNull?.$2,
  );
}
