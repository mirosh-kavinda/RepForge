import 'package:flutter/material.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/rf_scales.dart';
import '../../../app/theme/rf_tokens.dart';
import '../../../app/theme/rf_typography.dart';
import '../../../app/widgets/rf_button.dart';
import '../../../app/widgets/rf_chip.dart';
import '../../../app/widgets/rf_stepper.dart';
import '../../../app/widgets/rf_tappable.dart';
import '../../../core/metrics/units.dart';
import '../domain/logger_rules.dart';
import '../domain/workout_session.dart';
import 'plates_sheet.dart';

String _num(double v) =>
    v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();

// "62.5 kg", "140 lb", or "Bodyweight" for 0 on a bodyweight exercise.
String weightText(
  AppLocalizations l10n,
  double kg,
  UnitSystem units, {
  required bool bodyweight,
}) {
  if (bodyweight && kg == 0) return l10n.loggerBodyweight;
  // LOG-05 fix: a weight logged in lb reads "4.5 kg", not "4.54 kg"; plate
  // steps such as 1.25 keep their two decimals. Judged on the stored kg: one
  // typed in kg is exact, one converted from lb (70 lb = 31.7515) never is.
  final quarter = ((kg * 4).round() - kg * 4).abs() < 1e-6;
  final shown = units == UnitSystem.imperial || quarter
      ? displayWeight(kg, units)
      : (kg * 10).round() / 10;
  final v = _num(shown);
  return units == UnitSystem.metric ? l10n.loggerKg(v) : l10n.loggerLb(v);
}

String setText(
  AppLocalizations l10n,
  SessionExercise row,
  SetValues v,
  UnitSystem units,
) => [
  weightText(l10n, v.kg, units, bodyweight: row.bodyweight),
  if (v.reps case final r?) l10n.loggerReps1(r),
  if (v.seconds case final s?) l10n.loggerSeconds1(s),
].join(' · ');

// LOG-02 AC1, AC5: "60 kg × 8", "Bodyweight × 12" or "40 s".
String shortSetText(
  AppLocalizations l10n,
  SessionExercise row,
  SetValues v,
  UnitSystem units,
) {
  if (v.seconds case final s?) return l10n.loggerSeconds1(s);
  // UI-10 AC5: "0 kg × 5" reads as broken; reps say it.
  if (v.kg == 0 && !row.bodyweight && v.reps != null) {
    return l10n.loggerReps1(v.reps!);
  }
  final w = weightText(l10n, v.kg, units, bodyweight: row.bodyweight);
  return v.reps == null ? w : l10n.loggerTimes(w, v.reps!);
}

// LOG-04 AC8: "60 kg × 5 (Warm-up)", "80 kg × 6 (Drop, Failure)".
String markedSetText(
  AppLocalizations l10n,
  SessionExercise row,
  LoggedSet s,
  UnitSystem units,
) {
  final text = shortSetText(l10n, row, (
    kg: s.kg,
    reps: s.reps,
    seconds: s.seconds,
  ), units);
  final words = markWords(l10n, SetMark(kind: s.kind, toFailure: s.toFailure));
  return words.isEmpty ? text : l10n.loggerMarked(text, words.join(', '));
}

// Weight, then reps or seconds, as steppers in the user's unit.
class SetSteppers extends StatelessWidget {
  static const platesKey = ValueKey('setSteppers.plates');

  const SetSteppers({
    required this.row,
    required this.values,
    required this.units,
    required this.onChanged,
    super.key,
  });

  final SessionExercise row;
  final SetValues values;
  final UnitSystem units;
  final ValueChanged<SetValues> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final metric = units == UnitSystem.metric;
    final v = values;
    final weight = RfStepper(
      label: l10n.loggerWeight,
      value: displayWeight(v.kg, units),
      step: weightStep(units),
      min: 0,
      max: metric ? 500 : 1100,
      unit: metric ? l10n.unitKg : l10n.unitLb,
      format: row.bodyweight
          ? (d) => d == 0
                ? l10n.loggerBodyweight
                : weightText(
                    l10n,
                    metric ? d : lbToKg(d),
                    units,
                    bodyweight: false,
                  )
          : null,
      onChanged: (d) => onChanged((
        kg: metric ? d : lbToKg(d),
        reps: v.reps,
        seconds: v.seconds,
      )),
    );
    final count = v.seconds != null
        ? RfStepper(
            label: l10n.loggerSeconds,
            value: v.seconds!.toDouble(),
            step: countStep,
            min: 1,
            max: 3600,
            onChanged: (d) =>
                onChanged((kg: v.kg, reps: null, seconds: d.round())),
          )
        : RfStepper(
            label: l10n.loggerReps,
            value: (v.reps ?? 1).toDouble(),
            step: countStep,
            min: 1,
            max: 100,
            onChanged: (d) =>
                onChanged((kg: v.kg, reps: d.round(), seconds: null)),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // UI-01 AC11: one line while they fit.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: RfSpace.s8,
          runSpacing: RfSpace.s8,
          children: [weight, count],
        ),
        // SET-01 AC6: what to load for a barbell weight.
        if (!row.bodyweight && v.kg > 0)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              key: platesKey,
              style: TextButton.styleFrom(
                minimumSize: const Size(RfSize.minTarget, RfSize.minTarget),
              ),
              onPressed: () => showPlatesSheet(context, kg: v.kg, units: units),
              icon: const Icon(Icons.fitness_center),
              label: Text(l10n.settingsPlates),
            ),
          ),
      ],
    );
  }
}

// LOG-04 AC2: what a set's type and flag read as, in words.
List<String> markWords(AppLocalizations l10n, SetMark m) => [
  if (m.kind == SetKind.warmUp) l10n.loggerWarmUp,
  if (m.kind == SetKind.drop) l10n.loggerDrop,
  if (m.toFailure) l10n.loggerFailure,
];

// LOG-04 AC2: "W1" for a warm-up, else "Set 2".
String setLabel(AppLocalizations l10n, ({bool warmUp, int n}) number) =>
    number.warmUp ? l10n.loggerWarmUpNo(number.n) : l10n.loggerSet(number.n);

// LOG-01 AC3–AC5: a pending set (steppers + Log) or a logged one (Done, tap
// to edit). LOG-04 AC1, AC2: its type, and long-press to change it.
class SetRow extends StatefulWidget {
  const SetRow({
    required this.row,
    required this.setNo,
    required this.prefill,
    required this.units,
    required this.onLog,
    required this.onEdit,
    required this.label,
    required this.onMark,
    this.logLabel,
    this.mark = const SetMark(),
    this.logged,
    this.ghost,
    this.target,
    this.isPr = false,
    this.open = true,
    super.key,
  });

  final SessionExercise row;
  final int setNo;
  final SetValues prefill;
  final UnitSystem units;
  final LoggedSet? logged;
  // LOG-02: last session's same set and today's suggested target.
  final SetValues? ghost;
  final SetValues? target;
  final bool isPr;
  final Future<void> Function(SetValues values) onLog;
  final VoidCallback onEdit;
  // "W1" or "Set 2" (LOG-04 AC2).
  final String label;
  // "Log W1" / "Log set 1" for screen readers (LOG-04 AC2).
  final String? logLabel;
  final SetMark mark;
  final VoidCallback onMark;
  // UI-10 AC3: false for a pending set after the next one: a one-line row.
  final bool open;

  static ValueKey<String> typeKey(String rowId, int n) =>
      ValueKey('setRow.type.$rowId.$n');

  @override
  State<SetRow> createState() => _SetRowState();
}

class _SetRowState extends State<SetRow> {
  late SetValues _values = widget.prefill;
  var _touched = false;
  var _busy = false;
  var _opened = false;

  @override
  void didUpdateWidget(SetRow old) {
    super.didUpdateWidget(old);
    // A new prefill (an earlier set just logged) applies until the user
    // changes this set by hand.
    if (!_touched && old.prefill != widget.prefill) _values = widget.prefill;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    final logged = widget.logged;
    final ghost = widget.ghost == null
        ? null
        : l10n.loggerLast(
            shortSetText(l10n, widget.row, widget.ghost!, widget.units),
          );
    final target = widget.target == null
        ? null
        : l10n.loggerTarget(
            shortSetText(l10n, widget.row, widget.target!, widget.units),
          );
    Widget muted(String text) =>
        Text(text, style: t.label.copyWith(color: c.textMuted));
    final words = markWords(l10n, widget.mark);
    Widget wordsChip() =>
        RfChip.status(label: words.join(' · '), role: RfRole.rest);

    if (logged != null) {
      final values = (
        kg: logged.kg,
        reps: logged.reps,
        seconds: logged.seconds,
      );
      final text = setText(l10n, widget.row, values, widget.units);
      return Semantics(
        container: true,
        button: true,
        label: [
          widget.row.name,
          widget.label,
          ...words,
          text,
          l10n.homeDone,
          if (widget.isPr) l10n.loggerPr,
          ?ghost,
        ].join(', '),
        onTap: widget.onEdit,
        onLongPress: widget.onMark,
        excludeSemantics: true,
        child: RfTappable(
          radius: RfRadius.md,
          onTap: widget.onEdit,
          onLongPressStart: (_) => widget.onMark(),
          child: Container(
            constraints: const BoxConstraints(minHeight: RfSize.minTarget),
            padding: const EdgeInsets.all(RfSpace.s12),
            decoration: BoxDecoration(
              color: c.tint(RfRole.success),
              borderRadius: BorderRadius.circular(RfRadius.md),
              border: Border.all(color: c.successInk, width: RfStroke.medium),
            ),
            child: Wrap(
              spacing: RfSpace.s8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(widget.label, style: t.labelStrong),
                if (words.isNotEmpty) wordsChip(),
                Text(text, style: t.label.copyWith(color: c.textPrimary)),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle, color: c.successInk),
                    const SizedBox(width: RfSpace.s4),
                    Text(l10n.homeDone, style: t.labelStrong),
                  ],
                ),
                if (widget.isPr)
                  RfChip.status(label: l10n.loggerPr, role: RfRole.action),
                ?(ghost == null ? null : muted(ghost)),
              ],
            ),
          ),
        ),
      );
    }

    if (!widget.open && !_opened) {
      final plan =
          target ??
          ghost ??
          shortSetText(l10n, widget.row, widget.prefill, widget.units);
      return Semantics(
        container: true,
        button: true,
        label: [widget.row.name, widget.label, ...words, plan].join(', '),
        onTap: () => setState(() => _opened = true),
        onLongPress: widget.onMark,
        excludeSemantics: true,
        child: RfTappable(
          radius: RfRadius.md,
          onTap: () => setState(() => _opened = true),
          onLongPressStart: (_) => widget.onMark(),
          child: Container(
            constraints: const BoxConstraints(minHeight: RfSize.minTarget),
            padding: const EdgeInsets.symmetric(
              horizontal: RfSpace.s12,
              vertical: RfSpace.s8,
            ),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(RfRadius.md),
            ),
            child: Row(
              children: [
                Text(widget.label, style: t.labelStrong),
                if (words.isNotEmpty) ...[
                  const SizedBox(width: RfSpace.s8),
                  Flexible(child: wordsChip()),
                ],
                const SizedBox(width: RfSpace.s12),
                Expanded(child: muted(plan)),
                Icon(Icons.expand_more, color: c.textMuted),
              ],
            ),
          ),
        ),
      );
    }

    return GestureDetector(
      onLongPress: widget.onMark,
      child: Container(
        padding: const EdgeInsets.all(RfSpace.s12),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(RfRadius.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(widget.label, style: t.labelStrong),
                if (words.isNotEmpty) ...[
                  const SizedBox(width: RfSpace.s8),
                  Flexible(child: wordsChip()),
                ],
                const Spacer(),
                IconButton(
                  key: SetRow.typeKey(widget.row.id, widget.setNo),
                  tooltip: l10n.loggerSetTypeOf(widget.label),
                  constraints: const BoxConstraints(
                    minWidth: RfSize.minTarget,
                    minHeight: RfSize.minTarget,
                  ),
                  icon: const Icon(Icons.tune),
                  onPressed: widget.onMark,
                ),
              ],
            ),
            if (ghost != null || target != null) ...[
              const SizedBox(height: RfSpace.s4),
              Wrap(
                spacing: RfSpace.s12,
                children: [
                  ?(ghost == null ? null : muted(ghost)),
                  ?(target == null ? null : muted(target)),
                ],
              ),
            ],
            const SizedBox(height: RfSpace.s8),
            SetSteppers(
              row: widget.row,
              values: _values,
              units: widget.units,
              onChanged: (v) => setState(() {
                _values = v;
                _touched = true;
              }),
            ),
            const SizedBox(height: RfSpace.s8),
            Semantics(
              label: widget.logLabel ?? l10n.loggerLogSet(widget.setNo),
              excludeSemantics: true,
              button: true,
              child: RfButton(
                label: l10n.loggerLog,
                loading: _busy,
                onPressed: () async {
                  setState(() => _busy = true);
                  try {
                    await widget.onLog(_values);
                  } finally {
                    if (mounted) setState(() => _busy = false);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
