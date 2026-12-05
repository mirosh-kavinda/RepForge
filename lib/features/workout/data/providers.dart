import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/local/database_provider.dart';
import '../../../data/sync/providers.dart';
import '../../../data/sync/restore.dart';
import '../../library/data/providers.dart';
import '../../library/domain/exercise.dart';
import '../domain/template_repository.dart';
import '../domain/template_rules.dart';
import '../domain/workout_template.dart';
import 'drift_template_repository.dart';
import 'starter_templates.dart';

part 'providers.g.dart';

@Riverpod(keepAlive: true)
TemplateRepository templateRepository(Ref ref) =>
    DriftTemplateRepository(ref.watch(appDatabaseProvider));

// Seeds the starters on first read (AC12), then follows changes. WKT-03 AC2:
// a list with starter twins (a restore arriving) is merged first; the merge's
// own change brings the next list. Not mid-restore: moved days and sessions
// that keep a copy in use may not have arrived yet.
@riverpod
Stream<List<WorkoutTemplate>> templates(Ref ref) async* {
  final repo = ref.watch(templateRepositoryProvider);
  final restoring =
      await ref.watch(restoreStateProvider.future) == RestoreState.restoring;
  await repo.ensureStarters();
  await for (final list in repo.watchAll()) {
    if (!restoring &&
        starterCopiesToRemove(list, starterTemplates, const {}).isNotEmpty) {
      try {
        if (await repo.mergeStarterCopies() > 0) continue;
      } on Object {
        // A failed merge must not take every workout list down with it.
      }
    }
    yield list;
  }
}

// Primary muscles of one workout, for cycle day rows (SCH-01 AC1).
@riverpod
Future<List<Muscle>> workoutMuscles(Ref ref, String workoutId) async {
  final all = await ref.watch(templatesProvider.future);
  final w = all.where((t) => t.id == workoutId).firstOrNull;
  if (w == null) return const [];
  // EXL-03 AC6: a custom exercise's muscles were edited.
  ref.watch(customExercisesProvider);
  final catalog = await ref.watch(exerciseCatalogProvider.future);
  final found = <String, Exercise>{};
  for (final id in {for (final e in w.exercises) e.exerciseId}) {
    if (await catalog.byId(id) case final e?) found[id] = e;
  }
  return primaryMuscles(w.exercises, found);
}
