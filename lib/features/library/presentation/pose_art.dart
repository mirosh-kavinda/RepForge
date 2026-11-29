import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/rf_scales.dart';
import '../../../app/widgets/rf_art.dart';
import '../data/providers.dart';
import '../domain/exercise.dart';
import '../domain/pose.dart';

RfArtwork artOf(Pose p) => RfArtwork.values.byName(p.name);

class ExercisePose extends StatelessWidget {
  const ExercisePose(this.exercise, {this.size = RfSize.poseMd, super.key});

  final Exercise exercise;
  final double size;

  @override
  Widget build(BuildContext context) =>
      RfPose(artOf(poseOf(exercise)), size: size);
}

// By id; keeps its space while the catalog loads.
class ExercisePoseById extends ConsumerWidget {
  const ExercisePoseById(this.id, {this.size = RfSize.poseMd, super.key});

  final String id;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      switch (ref.watch(exerciseByIdProvider(id)).value) {
        final e? => ExercisePose(e, size: size),
        null => SizedBox.square(dimension: size),
      };
}

// UI-02: a pose before a row's text, with its gap. Gone at large text, where
// the words need the width.
class LeadingPose extends StatelessWidget {
  const LeadingPose(this.pose, {super.key});

  final Widget pose;

  static Widget exercise(Exercise e) => LeadingPose(ExercisePose(e));
  static Widget byId(String id) => LeadingPose(ExercisePoseById(id));

  @override
  Widget build(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(1) > 1.3
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsetsDirectional.only(end: RfSpace.s12),
          child: pose,
        );
}
