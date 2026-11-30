import 'goal_check_in.dart';

abstract interface class GoalCheckInRepository {
  // AC2: one goal's check-ins, newest first, one per week.
  Stream<List<GoalCheckIn>> watchFor(String goalId);

  // AC3–AC6: every goal's check-ins, newest first, one per week.
  Stream<Map<String, List<GoalCheckIn>>> watchAll();

  // AC1: all of a run's check-ins together; a week a goal already has is
  // skipped. Kept with their goal (AC9).
  Future<void> record(List<GoalCheckIn> checkIns);
}
