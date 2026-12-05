import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/rf_scales.dart';
import '../../../app/theme/rf_tokens.dart';
import '../../../app/theme/rf_typography.dart';
import '../../../core/clock.dart';
import '../data/providers.dart';
import '../domain/muscle_rules.dart';
import 'body_figure.dart';
import 'progress_charts.dart';

String groupName(AppLocalizations l10n, MuscleGroup g) => switch (g) {
  MuscleGroup.chest => l10n.muscleGroupChest,
  MuscleGroup.back => l10n.muscleGroupBack,
  MuscleGroup.shoulders => l10n.muscleGroupShoulders,
  MuscleGroup.arms => l10n.muscleGroupArms,
  MuscleGroup.legs => l10n.muscleGroupLegs,
  MuscleGroup.core => l10n.muscleGroupCore,
};

// AC5: "Most trained: Back 18 sets, Chest 16. Not trained: Core."
String muscleSummaryText(AppLocalizations l10n, List<GroupCount> ranked) {
  final s = muscleSummary(ranked);
  if (s.top.isEmpty) return l10n.musclesNoneTrained;
  final top = [
    for (final (i, g) in s.top.indexed)
      i == 0
          ? l10n.musclesTopFirst(groupName(l10n, g.group), g.sets)
          : l10n.musclesTopNext(groupName(l10n, g.group), g.sets),
  ].join(', ');
  return [
    l10n.musclesMostTrained(top),
    if (s.untrained.isNotEmpty)
      l10n.musclesNotTrained(
        s.untrained.map((g) => groupName(l10n, g)).join(', '),
      ),
  ].join(' ');
}

String? focusText(AppLocalizations l10n, FocusTip? tip) => switch (tip) {
  null => null,
  FocusUnder(:final group, :final sets, :final add) => l10n.focusUnder(
    groupName(l10n, group),
    sets,
    add,
  ),
  FocusAllMet() => l10n.focusAllMet,
};

// PRG-03 AC3–AC7: bars, front and back figures, legend; the report adds the
// focus tip.
class MuscleSection extends StatelessWidget {
  const MuscleSection({
    required this.title,
    required this.emptyText,
    required this.sets,
    this.showTip = false,
    super.key,
  });

  static const summaryKey = ValueKey('muscles.summary');
  static const tipKey = ValueKey('muscles.tip');
  static ValueKey<String> barKey(MuscleGroup g) =>
      ValueKey('muscles.${g.name}');

  final String title;
  final String emptyText;
  final MuscleCounts sets;
  final bool showTip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    final ranked = rankedGroups(sets.groups);
    final empty = ranked.every((g) => g.sets == 0);
    final tip = showTip ? focusText(l10n, focusTip(ranked)) : null;

    return ProgressSection(
      title: title,
      children: [
        if (empty) ...[
          ProgressNote(emptyText),
          const SizedBox(height: RfSpace.s12),
        ] else
          // AC4: one scale reaching at least the target, so a full bar means 10+.
          for (final g in ranked)
            _Bar(count: g, max: math.max(ranked.first.sets, setTarget)),
        const SizedBox(height: RfSpace.s12),
        Semantics(
          key: summaryKey,
          container: true,
          label: muscleSummaryText(l10n, ranked),
          child: Column(
            children: [
              Row(
                children: [
                  for (final (side, caption) in [
                    (FigureSide.front, l10n.musclesFront),
                    (FigureSide.back, l10n.musclesRear),
                  ])
                    Expanded(
                      child: Column(
                        children: [
                          ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxHeight: RfSize.bodyFigureMaxHeight,
                            ),
                            child: BodyFigure(side: side, sets: sets.muscles),
                          ),
                          const SizedBox(height: RfSpace.s4),
                          ExcludeSemantics(
                            child: Text(
                              caption,
                              style: t.label.copyWith(color: c.textSecondary),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: RfSpace.s8),
              const _Legend(),
            ],
          ),
        ),
        if (tip != null) ...[
          const SizedBox(height: RfSpace.s16),
          _Tip(key: tipKey, text: tip),
        ],
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.count, required this.max});

  final GroupCount count;
  final int max;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    final name = groupName(l10n, count.group);
    final under = count.sets < setTarget;
    final numbers = t.body.copyWith(
      color: c.textPrimary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final track = ClipRRect(
      borderRadius: BorderRadius.circular(RfRadius.xs),
      child: SizedBox(
        height: RfSpace.s8,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: c.bg),
            FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: count.sets / max,
              child: ColoredBox(color: under ? c.textMuted : c.actionInk),
            ),
          ],
        ),
      ),
    );
    // AC4: past 10 the scale grows, so a mark shows where 10 is. It is taller
    // than the bar, so its ends read on the card even across an orange fill.
    // Otherwise the bar's end is 10.
    final bar = max <= setTarget
        ? track
        : SizedBox(
            height: RfSpace.s16,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Center(child: track),
                FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: setTarget / max,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: SizedBox(
                      width: RfStroke.thick,
                      height: double.infinity,
                      child: ColoredBox(color: c.textSecondary),
                    ),
                  ),
                ),
              ],
            ),
          );
    final label = Text.rich(
      TextSpan(
        children: [
          TextSpan(text: name),
          if (under) ...[
            const WidgetSpan(child: SizedBox(width: RfSpace.s8)),
            TextSpan(
              text: l10n.musclesUnder,
              style: t.label.copyWith(color: c.textSecondary),
            ),
          ],
        ],
      ),
      style: t.body.copyWith(color: c.textPrimary),
    );
    // Large text: the bar goes under the name so neither is squeezed.
    final stacked = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    return Semantics(
      key: MuscleSection.barKey(count.group),
      container: true,
      excludeSemantics: true,
      label: under
          ? l10n.musclesBarUnder(name, count.sets)
          : l10n.musclesBar(name, count.sets),
      child: Padding(
        padding: const EdgeInsets.only(bottom: RfSpace.s8),
        child: stacked
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(child: label),
                      Text('${count.sets}', style: numbers),
                    ],
                  ),
                  const SizedBox(height: RfSpace.s4),
                  bar,
                ],
              )
            : Row(
                children: [
                  Expanded(flex: 4, child: label),
                  const SizedBox(width: RfSpace.s12),
                  Expanded(flex: 5, child: bar),
                  const SizedBox(width: RfSpace.s12),
                  // A floor keeps the bars aligned; it grows for 3 digits.
                  ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: RfSpace.s32),
                    child: Text(
                      '${count.sets}',
                      textAlign: TextAlign.end,
                      style: numbers,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    return ExcludeSemantics(
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: RfSpace.s12,
        runSpacing: RfSpace.s4,
        children: [
          for (final (step, text) in [
            (HeatStep.none, l10n.musclesLegendNone),
            (HeatStep.light, l10n.musclesLegendLight),
            (HeatStep.medium, l10n.musclesLegendMedium),
            (HeatStep.full, l10n.musclesLegendFull),
          ])
            // Rich text, so a long label wraps at 200 % instead of overflowing.
            Text.rich(
              TextSpan(
                children: [
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Container(
                      width: RfSpace.s12,
                      height: RfSpace.s12,
                      decoration: BoxDecoration(
                        color: heatColor(c, step),
                        borderRadius: BorderRadius.circular(RfRadius.xs),
                        border: Border.all(color: c.textMuted),
                      ),
                    ),
                  ),
                  const WidgetSpan(child: SizedBox(width: RfSpace.s4)),
                  TextSpan(text: text),
                ],
              ),
              style: t.label.copyWith(color: c.textSecondary),
            ),
        ],
      ),
    );
  }
}

class _Tip extends StatelessWidget {
  const _Tip({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Icon(Icons.track_changes, color: c.actionInk),
          ),
          const SizedBox(width: RfSpace.s12),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${l10n.focusTitle}: ',
                    style: t.labelStrong.copyWith(color: c.textPrimary),
                  ),
                  TextSpan(text: text),
                ],
              ),
              style: t.body.copyWith(color: c.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

// PRG-03 AC3: Progress card, today and the 6 days before (not the range).
class MuscleCard extends ConsumerWidget {
  const MuscleCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(todayProvider);
    final async = ref.watch(
      muscleSetsInProvider(
        DateTime.utc(today.year, today.month, today.day - 6),
        DateTime.utc(today.year, today.month, today.day + 1),
      ),
    );
    // Nothing until the first load, as the other cards; an error reads as
    // empty, never a wrong number.
    if (!async.hasValue && !async.hasError) return const SizedBox.shrink();
    return MuscleSection(
      title: l10n.musclesTitle7,
      emptyText: l10n.musclesEmpty7,
      sets: async.value ?? noMuscleCounts,
    );
  }
}
