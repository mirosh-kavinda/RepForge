import 'package:intl/intl.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../core/metrics/projection.dart';
import '../../../core/metrics/units.dart';
import '../../progress/presentation/progress_charts.dart';
import '../domain/check_in_rules.dart';
import '../domain/goal.dart';
import '../domain/goal_rules.dart';

// Wording shared by the Goals list, the form and the Home card.

// AC11: one decimal, in the display unit; GOL-03 types in their own.
String goalValue(
  AppLocalizations l10n,
  GoalType type,
  double v,
  UnitSystem u,
) => switch (type) {
  GoalType.strength || GoalType.bodyWeight => massText(l10n, v, u, decimals: 1),
  GoalType.bodyFat => l10n.goalPercentValue(v.toStringAsFixed(1)),
  GoalType.habit => l10n.goalWorkouts(v.round()),
};

String goalName(AppLocalizations l10n, Goal g, String? liftName) =>
    switch (g.type) {
      GoalType.strength => l10n.goalStrengthName(liftName ?? ''),
      GoalType.bodyWeight => l10n.goalBodyWeight,
      GoalType.bodyFat => l10n.goalBodyFat,
      GoalType.habit => l10n.goalHabit,
    };

String goalDate(String locale, DateTime d) =>
    DateFormat.yMMMd(locale).format(d);

// AC3, AC4.
String projectionText(AppLocalizations l10n, String locale, Projection p) =>
    switch (p) {
      OnTrack(:final date) => l10n.goalProjected(goalDate(locale, date)),
      NotEnoughData() => l10n.goalNotEnoughData,
      NotOnTrack() => l10n.goalNotOnTrack,
    };

// AC5: in words.
String paceText(AppLocalizations l10n, Pace p) => switch (p) {
  Pace.onPace => l10n.goalOnPace,
  Pace.behind => l10n.goalBehind,
  Pace.deadlinePassed => l10n.goalDeadlinePassed,
};

// AC4: "90.0 kg → 99.0 kg → 100.0 kg"; "—" before any data.
String goalPath(AppLocalizations l10n, Goal g, double? current, UnitSystem u) =>
    l10n.goalPath(
      goalValue(l10n, g.type, g.startValue, u),
      current == null ? '—' : goalValue(l10n, g.type, current, u),
      goalValue(l10n, g.type, g.target, u),
    );

String percentText(AppLocalizations l10n, double pct) =>
    l10n.goalPercent(pct.round().toString());

String? targetProblemText(AppLocalizations l10n, TargetProblem? p) =>
    switch (p) {
      null => null,
      TargetProblem.invalid => l10n.goalTargetInvalid,
      TargetProblem.tooHigh => l10n.goalTargetTooHigh,
      TargetProblem.already => l10n.goalTargetAlready,
      TargetProblem.mustBeAbove => l10n.goalTargetAbove,
      TargetProblem.mustBeBelow => l10n.goalTargetBelow,
    };

// GOL-02 AC4: the drift reason in words.
String driftText(AppLocalizations l10n, Drift d) => switch (d) {
  DriftLater(:final weeks) => l10n.goalDriftLater(weeks),
  FellBehind() => l10n.goalDriftBehind,
};

// GOL-02 AC3: compared at display precision, so a change too small to show
// reads as none.
String changeText(
  AppLocalizations l10n,
  GoalType type,
  double v,
  UnitSystem u,
) {
  final shown = goalValue(l10n, type, v.abs(), u);
  if (shown == goalValue(l10n, type, 0, u)) return l10n.goalNoChange;
  return v > 0 ? l10n.goalChangeUp(shown) : l10n.goalChangeDown(shown);
}
