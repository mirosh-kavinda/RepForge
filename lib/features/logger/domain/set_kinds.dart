import '../../../core/metrics/strength.dart' as metrics;
import 'workout_session.dart';

// LOG-04 AC3, AC4: the set as volume counts it; warm-ups count nowhere.
metrics.LoggedSet? forVolume(LoggedSet s) => s.reps == null
    ? null
    : metrics.LoggedSet(
        kg: s.kg,
        reps: s.reps!,
        warmup: s.kind == SetKind.warmUp,
      );

// LOG-04 AC3, AC4: the set as PRs, e1RM and goals count it; only working
// sets do.
metrics.LoggedSet? forStrength(LoggedSet s) => s.reps == null
    ? null
    : metrics.LoggedSet(
        kg: s.kg,
        reps: s.reps!,
        warmup: s.kind != SetKind.working,
      );

// LOG-04 AC3, AC4: sets per muscle count drop sets, not warm-ups.
bool countsForMuscles(LoggedSet s) => s.kind != SetKind.warmUp;

// LOG-04 AC2: warm-ups count W1, W2 …; the others 1, 2 … in order. [kinds]
// are the row's sets in order; [i] is 0-based.
({bool warmUp, int n}) setNumber(List<SetKind> kinds, int i) {
  final warmUp = kinds[i] == SetKind.warmUp;
  var n = 0;
  for (var j = 0; j <= i; j++) {
    if ((kinds[j] == SetKind.warmUp) == warmUp) n++;
  }
  return (warmUp: warmUp, n: n);
}

// LOG-04 AC1, AC5: what set [setNo] of [row] logs as: its mark, else last
// time's kind at that number (failure is not copied), else working.
SetMark plannedMark(SessionExercise row, int setNo, Map<int, LoggedSet> last) =>
    row.marks[setNo] ?? SetMark(kind: last[setNo]?.kind ?? SetKind.working);
