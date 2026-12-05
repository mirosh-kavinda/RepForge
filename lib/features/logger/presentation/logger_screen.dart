import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/router.dart';
import '../../../app/theme/rf_scales.dart';
import '../../../app/theme/rf_tokens.dart';
import '../../../app/theme/rf_typography.dart';
import '../../../app/widgets/rf_button.dart';
import '../../../app/widgets/rf_page.dart';
import '../../../app/widgets/rf_tappable.dart';
import '../../../core/clock.dart';
import '../../../core/ids.dart';
import '../../../core/metrics/units.dart';
import '../../library/data/providers.dart';
import '../../library/presentation/exercise_detail_screen.dart';
import '../../library/presentation/exercise_picker_screen.dart';
import '../../library/presentation/pose_art.dart';
import '../../onboarding/data/providers.dart';
import '../../workout/domain/workout_template.dart';
import '../data/providers.dart';
import '../domain/ghost.dart';
import '../domain/logger_rules.dart';
import '../domain/rest_timer.dart';
import '../domain/session_repository.dart';
import '../domain/set_kinds.dart';
import '../domain/workout_session.dart';
import 'edit_set_sheet.dart';
import 'exercise_pager.dart';
import 'left_open_sheet.dart';
import 'rest_bar.dart';
import 'set_kind_sheet.dart';
import 'set_row.dart';
import 'workout_progress.dart';

enum _RowAction { swap }

enum _MenuAction { discard }

// Screen 02 (WKT-02, LOG-01): the workout in progress.
class LoggerScreen extends ConsumerStatefulWidget {
  const LoggerScreen({super.key});

  static const finishKey = ValueKey('logger.finish');
  static const addExerciseKey = ValueKey('logger.addExercise');
  static const menuKey = ValueKey('logger.menu');
  static const viewKey = ValueKey('logger.view');

  @override
  ConsumerState<LoggerScreen> createState() => _LoggerScreenState();
}

class _LoggerScreenState extends ConsumerState<LoggerScreen> {
  var _finishing = false;
  // UI-04: the exercise shown, unless all are; its place, for when it goes.
  var _all = false;
  String? _sessionId;
  // False only while last time's sets load: the opening row isn't final.
  var _chosen = false;
  String? _rowId;
  var _index = 0;
  final _scroll = ScrollController();
  // LOG-07 AC5: asked once per workout while this screen is open.
  String? _askedFor;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _toTop() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _go(WorkoutSession s, SessionExercise row) {
    setState(() {
      _rowId = row.id;
      _chosen = true;
    });
    _toTop();
    final i = s.exercises.indexWhere((r) => r.id == row.id);
    SemanticsService.sendAnnouncement(
      View.of(context),
      AppLocalizations.of(
        context,
      ).loggerMovedTo(row.name, i + 1, s.exercises.length),
      Directionality.of(context),
    );
  }

  void _track(WorkoutSession s) {
    // Row ids come from the template, so the next workout may reuse them.
    if (s.id != _sessionId) {
      _sessionId = s.id;
      _rowId = _pendingRow = null;
      _all = _chosen = false;
      _index = 0;
    }
    if (!_chosen) {
      final last = {
        for (final r in s.exercises)
          r.exerciseId: ref.watch(lastSetsProvider(r.exerciseId)),
      };
      _rowId = openingRow(
        s,
        last: {
          for (final MapEntry(:key, :value) in last.entries)
            key: value.value ?? const {},
        },
      );
      _chosen = last.values.every((v) => v.hasValue || v.hasError);
    }
    final i = s.exercises.indexWhere((r) => r.id == _rowId);
    if (i >= 0) {
      _index = i;
    } else if (s.exercises.isEmpty) {
      _rowId = null;
      _index = 0;
    } else {
      _index = _index.clamp(0, s.exercises.length - 1);
      _rowId = s.exercises[_index].id;
    }
  }

  SessionRepository get _repo => ref.read(sessionRepositoryProvider);

  Future<bool> _guard(Future<void> Function() write) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    try {
      await write();
      return true;
    } on NoSetsLogged {
      messenger.showSnackBar(SnackBar(content: Text(l10n.loggerNeedSet)));
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(l10n.editorSaveFailed)));
    }
    return false;
  }

  Future<void> _finish(WorkoutSession s, {DateTime? endedAt}) async {
    setState(() => _finishing = true);
    final ok = await _guard(() => _repo.finish(s.id, endedAt: endedAt));
    if (!mounted) return;
    setState(() => _finishing = false);
    if (!ok) return;
    await RestActions(ref, AppLocalizations.of(context)).cancelAlarm();
    if (mounted) context.go(Routes.summary(s.id, afterFinish: true));
  }

  Future<void> _discard(WorkoutSession s) async {
    final l10n = AppLocalizations.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.loggerDiscardTitle),
        content: Text(l10n.loggerDiscardBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.loggerKeepGoing),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.editorDiscard),
          ),
        ],
      ),
    );
    if (!(yes ?? false) || !mounted) return;
    await _drop(s);
  }

  Future<void> _drop(WorkoutSession s) async {
    final actions = RestActions(ref, AppLocalizations.of(context));
    if (await _guard(() => _repo.discard(s.id)) && mounted) {
      await actions.cancelAlarm();
      if (!mounted) return;
      context.go(Routes.home);
    }
  }

  // LOG-07 AC3–AC5.
  Future<void> _askLeftOpen(WorkoutSession s) async {
    if (!mounted) return;
    final choice = await askLeftOpen(context, s);
    if (!mounted) return;
    switch (choice) {
      case LeftOpenChoice.finish:
        await _finish(s, endedAt: s.lastSetAt);
      case LeftOpenChoice.discard:
        await _drop(s);
      case LeftOpenChoice.keepGoing || null:
        break;
    }
  }

  // AC7: one exercise from the library, by id.
  Future<String?> _pick() async {
    final ids = await Navigator.of(context).push<List<String>>(
      MaterialPageRoute(
        builder: (_) => const RfPage(
          child: ExercisePickerScreen(alreadyAdded: {}, capacity: 1),
        ),
      ),
    );
    return ids == null || ids.isEmpty ? null : ids.first;
  }

  Future<void> _addExercise(WorkoutSession s) async {
    final id = await _pick();
    if (id == null) return;
    final e = await (await ref.read(exerciseCatalogProvider.future)).byId(id);
    if (e == null) return;
    final rowId = newId();
    final ok = await _guard(
      () => _repo.setExercises(s.id, addExercise(s.exercises, e, rowId)),
    );
    if (ok) _show(rowId);
  }

  Future<void> _swap(WorkoutSession s, SessionExercise row) async {
    final id = await _pick();
    if (id == null) return;
    final e = await (await ref.read(exerciseCatalogProvider.future)).byId(id);
    if (e == null) return;
    final rowId = newId();
    final ok = await _guard(
      () => _repo.setExercises(
        s.id,
        swapExercise(
          s.exercises,
          row.id,
          e,
          // The highest logged set, so a gap stays with the old exercise.
          logged: s.setsOf(row.id).fold(0, (n, x) => x.setNo > n ? x.setNo : n),
          newId: rowId,
        ),
      ),
    );
    // With nothing logged the new exercise takes over the row itself.
    if (ok) _show(s.setsOf(row.id).isEmpty ? row.id : rowId);
  }

  // The stream may bring the row a frame after the write; until then the
  // current one stays.
  String? _pendingRow;

  void _show(String rowId) {
    if (!mounted) return;
    setState(() => _pendingRow = rowId);
    if (!_all) _toTop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(activeSessionProvider);
    final units = ref.watch(unitSystemProvider).value ?? UnitSystem.metric;
    final s = async.value;

    if (s == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: async.isLoading
              ? const CircularProgressIndicator()
              : const SizedBox.shrink(),
        ),
      );
    }

    if (s.exercises.any((r) => r.id == _pendingRow)) {
      _rowId = _pendingRow;
      _pendingRow = null;
      _chosen = true;
    }
    _track(s);
    if (_askedFor != s.id) {
      _askedFor = s.id;
      if (leftOpen(s, ref.read(clockProvider)())) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _askLeftOpen(s));
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(s.name),
        actions: [
          IconButton(
            key: LoggerScreen.viewKey,
            tooltip: _all ? l10n.loggerShowOne : l10n.loggerShowAll,
            icon: Icon(_all ? Icons.crop_square : Icons.view_list),
            constraints: const BoxConstraints(
              minWidth: RfSize.minTarget,
              minHeight: RfSize.minTarget,
            ),
            onPressed: () {
              setState(() => _all = !_all);
              _toTop();
            },
          ),
          Padding(
            padding: const EdgeInsets.only(right: RfSpace.s4),
            child: RfButton(
              key: LoggerScreen.finishKey,
              label: l10n.loggerFinish,
              size: RfButtonSize.md,
              // UI-10 AC4: quiet until there is something to finish.
              variant: s.sets.isEmpty
                  ? RfButtonVariant.secondary
                  : RfButtonVariant.primary,
              loading: _finishing,
              onPressed: () => _finish(s),
            ),
          ),
          PopupMenuButton<_MenuAction>(
            key: LoggerScreen.menuKey,
            tooltip: l10n.loggerMenu,
            onSelected: (_) => _discard(s),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: _MenuAction.discard,
                child: Text(l10n.loggerDiscard),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: RestBar(session: s),
      body: SafeArea(
        child: Column(
          children: [
            WorkoutProgress(session: s),
            Expanded(
              // Not lazy: a card dropped off screen would lose values changed
              // but not logged (UI-04 AC7).
              child: SingleChildScrollView(
                controller: _scroll,
                padding: const EdgeInsets.all(RfSpace.s16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final row in s.exercises)
                      Visibility(
                        key: ValueKey('${s.id}.${row.id}'),
                        visible: _all || row.id == _rowId,
                        maintainState: true,
                        child: _ExerciseCard(
                          session: s,
                          row: row,
                          units: units,
                          guard: _guard,
                          onSwap: () => _swap(s, row),
                        ),
                      ),
                    if (!_all)
                      ExercisePager(
                        rows: s.exercises,
                        index: _index,
                        onGo: (row) => _go(s, row),
                      ),
                    RfButton(
                      key: LoggerScreen.addExerciseKey,
                      label: l10n.loggerAddExercise,
                      variant: RfButtonVariant.secondary,
                      onPressed: () => _addExercise(s),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExerciseCard extends ConsumerWidget {
  const _ExerciseCard({
    required this.session,
    required this.row,
    required this.units,
    required this.guard,
    required this.onSwap,
  });

  final WorkoutSession session;
  final SessionExercise row;
  final UnitSystem units;
  final Future<bool> Function(Future<void> Function() write) guard;
  final VoidCallback onSwap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    final repo = ref.read(sessionRepositoryProvider);
    final last = ref.watch(lastSetsProvider(row.exerciseId)).value ?? const {};
    final logged = session.setsOf(row.id);
    final count = setCount(row, logged, last: last);
    // UI-10 AC3: the first set not yet logged is the one open.
    final loggedNos = {for (final x in logged) x.setNo};
    var next = 1;
    while (loggedNos.contains(next)) {
      next++;
    }
    // LOG-02: worked out on screen, so edits and deletes re-evaluate (AC7).
    final goals = targets(row, last, units);
    final prs = prSets([
      for (final x in session.sets)
        if (x.exerciseId == row.exerciseId) x,
    ], ref.watch(exerciseHistoryProvider(row.exerciseId)).value ?? const []);
    SetValues? ghostOf(int n) => switch (last[n]) {
      final g? => (kg: g.kg, reps: g.reps, seconds: g.seconds),
      null => null,
    };
    LoggedSet? doneAt(int n) => logged.where((x) => x.setNo == n).firstOrNull;
    // LOG-04 AC1, AC2, AC5: a logged set's own type, else what it will log as.
    SetMark markOf(int n) => switch (doneAt(n)) {
      final d? => SetMark(kind: d.kind, toFailure: d.toFailure),
      null => plannedMark(row, n, last),
    };
    final kinds = [for (var n = 1; n <= count; n++) markOf(n).kind];
    String labelOf(int n) => setLabel(l10n, setNumber(kinds, n - 1));
    // "Edit W1" / "Edit set 1", "Log W1" / "Log set 1": the shown number.
    String editOf(int n) => switch (setNumber(kinds, n - 1)) {
      (warmUp: true, :final n) => l10n.loggerEditNamed(l10n.loggerWarmUpNo(n)),
      (warmUp: false, :final n) => l10n.loggerEditSet(n),
    };
    String logOf(int n) => switch (setNumber(kinds, n - 1)) {
      (warmUp: true, :final n) => l10n.loggerLogNamed(l10n.loggerWarmUpNo(n)),
      (warmUp: false, :final n) => l10n.loggerLogSet(n),
    };

    Future<void> mark(int n) async {
      final done = doneAt(n);
      final picked = await pickSetKind(
        context,
        title: '${row.name} · ${labelOf(n)}',
        current: markOf(n),
      );
      if (picked == null) return;
      if (done != null) {
        await guard(
          () => repo.markSet(
            done.id,
            kind: picked.kind,
            toFailure: picked.toFailure,
          ),
        );
      } else {
        await guard(
          () => repo.setExercises(session.id, [
            for (final r in session.exercises)
              r.id == row.id ? r.copyWith(marks: {...r.marks, n: picked}) : r,
          ]),
        );
      }
    }

    // UI-02 AC6.
    final range = row.kind == TargetKind.time
        ? l10n.fmtSeconds(row.seconds)
        : row.repMin == row.repMax
        ? '${row.repMin}'
        : '${row.repMin}–${row.repMax}';
    final plan = '${row.plannedSets} × $range';
    // Not the Library tab's route: Back must return to the workout.
    void openDetail() => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RfPage(
          child: ExerciseDetailScreen(id: row.exerciseId, readOnly: true),
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: RfSpace.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              LeadingPose.byId(row.exerciseId),
              Expanded(
                child: Semantics(
                  container: true,
                  header: true,
                  button: true,
                  label: '${row.name}, $plan',
                  hint: l10n.loggerOpenExercise,
                  onTap: openDetail,
                  excludeSemantics: true,
                  child: RfTappable(
                    radius: RfRadius.md,
                    onTap: openDetail,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: RfSize.minTarget,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(row.name, style: t.heading),
                          Text(
                            plan,
                            style: t.label.copyWith(color: c.textMuted),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              PopupMenuButton<_RowAction>(
                tooltip: l10n.loggerExerciseActions(row.name),
                icon: const Icon(Icons.more_vert),
                onSelected: (_) => onSwap(),
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: _RowAction.swap,
                    child: Text(l10n.loggerSwapExercise),
                  ),
                ],
              ),
            ],
          ),
          _ExerciseNote(session: session, row: row, guard: guard),
          for (var n = 1; n <= count; n++)
            Padding(
              padding: const EdgeInsets.only(top: RfSpace.s8),
              child: () {
                final done = [
                  for (final x in logged)
                    if (x.setNo == n) x,
                ];
                return SetRow(
                  // A swapped exercise must not take the old one's values.
                  key: ValueKey('${row.id}.${row.exerciseId}.$n'),
                  row: row,
                  setNo: n,
                  units: units,
                  label: labelOf(n),
                  logLabel: logOf(n),
                  mark: markOf(n),
                  onMark: () => mark(n),
                  logged: done.isEmpty ? null : done.first,
                  ghost: ghostOf(n),
                  target: goals[n],
                  isPr: done.isNotEmpty && prs.contains(done.first.id),
                  open: n <= next,
                  prefill: prefill(
                    row,
                    n,
                    loggedInRow: logged,
                    targets: goals,
                    kind: markOf(n).kind,
                  ),
                  onLog: (v) async {
                    final m = markOf(n);
                    final set = LoggedSet(
                      id: newId(),
                      rowId: row.id,
                      exerciseId: row.exerciseId,
                      setNo: n,
                      kg: v.kg,
                      reps: v.reps,
                      seconds: v.seconds,
                      kind: m.kind,
                      toFailure: m.toFailure,
                    );
                    if (!await guard(() => repo.logSet(session.id, set))) {
                      return;
                    }
                    // LOG-03: not awaited by Log's spinner (NFR-01).
                    unawaited(
                      RestActions(ref, l10n).afterLog(
                        session.copyWith(sets: [...session.sets, set]),
                        row.id,
                      ),
                    );
                  },
                  onEdit: () async {
                    final edit = await editSet(
                      context,
                      row,
                      done.first,
                      units,
                      label: editOf(n),
                    );
                    switch (edit) {
                      case SetChanged(:final values, mark: final m):
                        await guard(() async {
                          await repo.updateSet(
                            done.first.id,
                            kg: values.kg,
                            reps: values.reps,
                            seconds: values.seconds,
                          );
                          if (m != markOf(n)) {
                            await repo.markSet(
                              done.first.id,
                              kind: m.kind,
                              toFailure: m.toFailure,
                            );
                          }
                        });
                      case SetDeleted():
                        await guard(() => repo.deleteSet(done.first.id));
                      case null:
                    }
                  },
                );
              }(),
            ),
          const SizedBox(height: RfSpace.s8),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              style: TextButton.styleFrom(
                minimumSize: const Size(RfSize.minTarget, RfSize.minTarget),
                foregroundColor: c.actionInk,
              ),
              onPressed: () => guard(
                () => repo.setExercises(
                  session.id,
                  addSet(session.exercises, row.id),
                ),
              ),
              child: Text(l10n.loggerAddSet),
            ),
          ),
        ],
      ),
    );
  }
}

// LOG-04 AC6, AC7: this workout's note on the exercise, or last time's.
class _ExerciseNote extends ConsumerWidget {
  const _ExerciseNote({
    required this.session,
    required this.row,
    required this.guard,
  });

  final WorkoutSession session;
  final SessionExercise row;
  final Future<bool> Function(Future<void> Function() write) guard;

  static const maxLength = 500;

  static ValueKey<String> buttonKey(String rowId) =>
      ValueKey('logger.note.$rowId');
  static const fieldKey = ValueKey('logger.note.field');

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final text = await showDialog<String>(
      context: context,
      builder: (context) => _NoteDialog(
        title: l10n.loggerNoteTitle(row.name),
        initial: row.note ?? '',
      ),
    );
    if (text == null) return;
    var note = text.trim();
    if (note.length > maxLength) {
      note = note.substring(0, maxLength);
      messenger.showSnackBar(SnackBar(content: Text(l10n.loggerNoteCut)));
    }
    await guard(
      () => ref.read(sessionRepositoryProvider).setExercises(session.id, [
        for (final r in session.exercises)
          r.id == row.id ? r.copyWith(note: note.isEmpty ? null : note) : r,
      ]),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    final mine = row.note;
    final last = mine == null
        ? ref.watch(lastNoteProvider(row.exerciseId, session.startedAt)).value
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (mine != null)
          Text(mine, style: t.body.copyWith(color: c.textPrimary))
        else if (last != null)
          Text(
            l10n.loggerLastNote(last),
            style: t.label.copyWith(color: c.textSecondary),
          ),
        TextButton.icon(
          key: buttonKey(row.id),
          style: TextButton.styleFrom(
            minimumSize: const Size(RfSize.minTarget, RfSize.minTarget),
            foregroundColor: c.actionInk,
          ),
          onPressed: () => _edit(context, ref),
          icon: const Icon(Icons.edit_note),
          label: Text(mine == null ? l10n.loggerAddNote : l10n.loggerEditNote),
        ),
      ],
    );
  }
}

class _NoteDialog extends StatefulWidget {
  const _NoteDialog({required this.title, required this.initial});

  final String title;
  final String initial;

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        key: _ExerciseNote.fieldKey,
        controller: _text,
        autofocus: true,
        minLines: 2,
        maxLines: 5,
        decoration: InputDecoration(hintText: l10n.loggerNoteHint),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.editorDiscard),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(_text.text),
          child: Text(l10n.editorSave),
        ),
      ],
    );
  }
}
