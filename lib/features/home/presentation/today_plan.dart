import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/rf_scales.dart';
import '../../../app/theme/rf_tokens.dart';
import '../../../app/theme/rf_typography.dart';
import '../../../core/metrics/units.dart';
import '../../library/data/providers.dart';
import '../../library/domain/exercise.dart';
import '../../logger/data/providers.dart';
import '../../logger/domain/ghost.dart';
import '../../logger/domain/logger_rules.dart';
import '../../logger/domain/workout_session.dart';
import '../../logger/presentation/set_row.dart';
import '../../onboarding/data/providers.dart';
import '../../workout/domain/template_rules.dart';
import '../../workout/domain/workout_template.dart';

// UI-01 AC5: "6 exercises · ~65 min".
String planMeta(AppLocalizations l10n, WorkoutTemplate w) => [
  l10n.homeExercises(w.exercises.length),
  l10n.workoutsMinutes(estimateMinutes(w.exercises)),
].join(' · ');

// UI-01 AC5: the first exercises, with last time and today's target.
class TodayPlan extends StatelessWidget {
  const TodayPlan({required this.workout, super.key});

  static const shown = 3;

  final WorkoutTemplate workout;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    final more = workout.exercises.length - shown;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final e in workout.exercises.take(shown))
          _PlanRow(workout: workout, entry: e),
        if (more > 0)
          Padding(
            padding: const EdgeInsets.only(top: RfSpace.s4),
            child: Text(
              l10n.homeMore(more),
              style: t.label.copyWith(color: c.textMuted),
            ),
          ),
      ],
    );
  }
}

class _PlanRow extends ConsumerWidget {
  const _PlanRow({required this.workout, required this.entry});

  final WorkoutTemplate workout;
  final TemplateExercise entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    final known = ref.watch(unitSystemProvider).value;
    final units = known ?? UnitSystem.metric;
    final exercise = ref.watch(exerciseByIdProvider(entry.exerciseId)).value;
    final last =
        ref.watch(lastSetsProvider(entry.exerciseId)).value ??
        const <int, LoggedSet>{};
    // The same row Start would make, so targets match the logger.
    final row = sessionFromTemplate(
      id: '',
      template: workout.copyWith(exercises: [entry]),
      exercises: <String, Exercise>{entry.exerciseId: ?exercise},
      date: DateTime.utc(0),
      startedAt: DateTime.utc(0),
    ).exercises.single;
    final working = [
      for (final s in last.values)
        if (s.kind == SetKind.working) s,
    ]..sort((a, b) => a.setNo.compareTo(b.setNo));
    // Not before both are known: a wrong unit or kind would show.
    final first = known == null || exercise == null
        ? null
        : working.firstOrNull;
    final target = first == null
        ? null
        : targets(row, last, units)[first.setNo];
    final lastText = first == null
        ? null
        : l10n.homeLast(
            shortSetText(l10n, row, (
              kg: first.kg,
              reps: first.reps,
              seconds: first.seconds,
            ), units),
          );
    final targetText = target == null
        ? null
        : shortSetText(l10n, row, target, units);

    return Semantics(
      label: [
        row.name,
        ?lastText,
        if (targetText != null) l10n.loggerTarget(targetText),
      ].join(', '),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(top: RfSpace.s8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(row.name, style: t.labelStrong),
            if (lastText != null)
              Text.rich(
                TextSpan(
                  text: lastText,
                  style: t.label.copyWith(color: c.textMuted),
                  children: [
                    if (targetText != null)
                      TextSpan(
                        text: ' → $targetText',
                        style: t.labelStrong.copyWith(color: c.successInk),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
