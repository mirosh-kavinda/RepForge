import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/rf_scales.dart';
import '../../../app/theme/rf_tokens.dart';
import '../../../app/theme/rf_typography.dart';
import '../../../core/clock.dart';
import '../data/providers.dart';
import '../domain/logger_rules.dart';
import '../domain/workout_session.dart';

// "4:05", "1:02:09"; never negative (edge: clock set back).
String elapsedText(Duration d) {
  final s = d.isNegative ? 0 : d.inSeconds;
  String two(int n) => n.toString().padLeft(2, '0');
  final rest = '${two(s ~/ 60 % 60)}:${two(s % 60)}';
  return s >= 3600 ? '${s ~/ 3600}:$rest' : '${s ~/ 60}:${two(s % 60)}';
}

// UI-02 AC5: time since start, and sets logged of the rows shown.
class WorkoutProgress extends ConsumerWidget {
  const WorkoutProgress({required this.session, super.key});

  static const barKey = ValueKey('logger.progress');

  final WorkoutSession session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    var total = 0;
    for (final row in session.exercises) {
      final last = ref.watch(lastSetsProvider(row.exerciseId)).value;
      total += setCount(row, session.setsOf(row.id), last: last ?? const {});
    }
    final text = l10n.loggerSetsDone(session.sets.length, total);
    final style = t.label.copyWith(color: c.textSecondary);
    return Semantics(
      container: true,
      label: text,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          RfSpace.s16,
          0,
          RfSpace.s16,
          RfSpace.s8,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              children: [
                _Elapsed(since: session.startedAt, style: style),
                Text(text, style: style),
              ],
            ),
            const SizedBox(height: RfSpace.s4),
            LinearProgressIndicator(
              key: barKey,
              value: total == 0 ? 0 : session.sets.length / total,
              minHeight: RfSize.progressBar,
              color: c.actionFill,
              backgroundColor: c.divider,
              borderRadius: BorderRadius.circular(RfRadius.pill),
            ),
          ],
        ),
      ),
    );
  }
}

// Alone in ticking, so a second never rebuilds the sets (NFR-01).
class _Elapsed extends ConsumerStatefulWidget {
  const _Elapsed({required this.since, required this.style});

  final DateTime since;
  final TextStyle style;

  @override
  ConsumerState<_Elapsed> createState() => _ElapsedState();
}

class _ElapsedState extends ConsumerState<_Elapsed> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Text(
    elapsedText(ref.read(clockProvider)().difference(widget.since)),
    style: widget.style,
  );
}
