import '../../../core/metrics/projection.dart';
import 'goal_rules.dart';

// GOL-02 AC1: where a goal stood at the end of a week. [week] is UTC midnight
// of that week's local Monday; [value] is null with no data yet.
class GoalCheckIn {
  const GoalCheckIn({
    required this.id,
    required this.goalId,
    required this.week,
    required this.value,
    required this.projection,
    required this.pace,
    required this.createdAt,
  });

  final String id;
  final String goalId;
  final DateTime week;
  final double? value;
  final Projection projection;
  final Pace? pace;
  final DateTime createdAt;

  DateTime? get projectedOn => switch (projection) {
    OnTrack(:final date) => date,
    _ => null,
  };

  @override
  bool operator ==(Object other) =>
      other is GoalCheckIn &&
      other.id == id &&
      other.goalId == goalId &&
      other.week == week &&
      other.value == value &&
      other.projection.runtimeType == projection.runtimeType &&
      other.projectedOn == projectedOn &&
      other.pace == pace &&
      other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(
    id,
    goalId,
    week,
    value,
    projection.runtimeType,
    projectedOn,
    pace,
    createdAt,
  );

  @override
  String toString() =>
      'GoalCheckIn($goalId, $week, $value, $projection, $pace)';
}
