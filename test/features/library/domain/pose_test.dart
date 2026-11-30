import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/features/library/domain/exercise.dart';
import 'package:repforge/features/library/domain/pose.dart';

Exercise ex(
  String name, {
  List<Muscle> muscles = const [],
  ExerciseCategory category = ExerciseCategory.strength,
  Mechanic? mechanic,
}) => Exercise(
  id: name,
  name: name,
  primaryMuscles: muscles,
  secondaryMuscles: const [],
  equipment: Equipment.other,
  category: category,
  level: ExerciseLevel.beginner,
  instructions: const [],
  images: const [],
  mechanic: mechanic,
);

void main() {
  group('UI-01 pose', () {
    const names = {
      'Barbell Squat': Pose.squat,
      'Barbell Bench Press - Medium Grip': Pose.bench,
      'Barbell Deadlift': Pose.deadlift,
      'Romanian Deadlift': Pose.rdl,
      'Barbell Curl': Pose.curl,
      'Barbell Shoulder Press': Pose.press,
      'Pullups': Pose.pullup,
      'Wide-Grip Lat Pulldown': Pose.pullup,
      'Bent Over Barbell Row': Pose.row,
      'Dumbbell Lunges': Pose.lunge,
      'Leg Press': Pose.legPress,
      'Lying Leg Curls': Pose.legPress,
      'Cable Crossover': Pose.fly,
      'Plank': Pose.plank,
      'Hamstring Stretch': Pose.stretch,
      'Running, Treadmill': Pose.run,
      'Dips - Chest Version': Pose.dip,
      'Front Squat (Clean Grip)': Pose.squat,
      'Power Clean': Pose.deadlift,
      'Handstand Push-Ups': Pose.press,
      'Seated Band Hamstring Curl': Pose.legPress,
      'Lower Back Curl': Pose.plank,
      'Barbell Walking Lunge': Pose.lunge,
      'Trail Running/Walking': Pose.run,
      // Words inside other words don't match.
      'Narrow Press': Pose.squat,
    };
    for (final MapEntry(key: name, value: pose) in names.entries) {
      test('AC2 by name: $name', () => expect(poseOf(ex(name)), pose));
    }

    test('AC2 a loose word in the name leaves it to the muscle', () {
      const moves = {
        'Chest Push with Run Release': (Muscle.chest, Pose.bench),
        'Lying Crossover': (Muscle.abductors, Pose.lunge),
        'Wind Sprints': (Muscle.abdominals, Pose.plank),
        'Monster Walk': (Muscle.abductors, Pose.lunge),
      };
      for (final MapEntry(key: n, value: (m, pose)) in moves.entries) {
        expect(poseOf(ex(n, muscles: [m])), pose, reason: n);
      }
    });

    test('AC2 else by category, then main muscle', () {
      expect(poseOf(ex('X', category: ExerciseCategory.cardio)), Pose.run);
      expect(poseOf(ex('X', muscles: [Muscle.biceps])), Pose.curl);
      expect(
        poseOf(ex('X', muscles: [Muscle.chest], mechanic: Mechanic.isolation)),
        Pose.fly,
      );
      for (final m in Muscle.values) {
        expect(() => poseOf(ex('X', muscles: [m])), returnsNormally);
      }
    });
  });
}
