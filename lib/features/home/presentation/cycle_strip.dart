import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/rf_scales.dart';
import '../../../app/theme/rf_tokens.dart';
import '../../../app/theme/rf_typography.dart';
import '../../schedule/data/providers.dart';
import '../../schedule/domain/calendar.dart';
import '../../schedule/domain/day_record.dart';
import '../../workout/data/providers.dart';

// UI-01 AC4: yesterday, today, next and then, by the calendar's rules.
// UI-09 AC2: a missed yesterday is a plain tile named by its weekday.
class CycleStrip extends ConsumerWidget {
  const CycleStrip({super.key});

  static const stripKey = ValueKey('home.strip');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = ref.watch(cycleTodayProvider).value;
    final workouts = ref.watch(templatesProvider).value;
    if (a == null || workouts == null) return const SizedBox.shrink();
    final dates = [
      for (var i = -1; i <= 2; i++)
        DateTime.utc(a.date.year, a.date.month, a.date.day + i),
    ];
    final records = ref
        .watch(rangeRecordsProvider(dates.first, dates.last))
        .value;
    final cycles = ref.watch(cyclesProvider).value;
    if (records == null || cycles == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    final names = {for (final w in workouts) w.id: w.name};
    final days = buildDays(
      dates: dates,
      month: a.date,
      today: a.date,
      records: records,
      active: a.cycle,
      rolled: a.today,
      cycles: {for (final x in cycles) x.id: x},
    );

    Widget tile(CalendarDay d, int offset) {
      final status = d.status;
      final rest =
          d.workoutId == null ||
          status == DayStatus.unplannedRest ||
          status == DayStatus.moved;
      final when = switch (offset) {
        0 => l10n.cycleToday,
        1 => l10n.homeStripNext,
        2 => l10n.homeStripThen,
        _ => switch (status) {
          DayStatus.done => l10n.dayDone,
          // Short, so it fits four across at large text.
          DayStatus.missed => DateFormat.E(
            Localizations.localeOf(context).toString(),
          ).format(d.date),
          DayStatus.skipped => l10n.homeSkipped,
          _ => l10n.dayRest,
        },
      };
      final name = rest
          ? l10n.cycleRest
          : names[d.workoutId] ?? l10n.cycleWorkoutDeleted;
      final done = status == DayStatus.done;
      final (Color fill, Color ink, Color edge) = offset == 0
          ? (c.actionTint, c.actionOnTint, c.actionInk)
          : done
          ? (c.successTint, c.successOnTint, c.successBorder)
          : rest
          ? (c.restTint, c.restOnTint, c.restTint)
          : (c.surface, c.textMuted, c.border);
      return Semantics(
        label: [when, name, if (offset == 0 && done) l10n.homeDone].join(', '),
        excludeSemantics: true,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: RfSpace.s4,
            vertical: RfSpace.s8,
          ),
          decoration: BoxDecoration(
            color: fill,
            border: Border.all(
              color: edge,
              width: offset == 0 ? RfStroke.thick : RfStroke.thin,
            ),
            borderRadius: BorderRadius.circular(RfRadius.md),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                when.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.overline.copyWith(color: ink),
              ),
              Text(
                name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: t.labelStrong.copyWith(color: c.textPrimary),
              ),
            ],
          ),
        ),
      );
    }

    final shown = [
      for (final (i, d) in days.indexed)
        if (i > 0 || d.kind != CalendarKind.empty) (d, i - 1),
    ];
    return Container(
      key: stripKey,
      margin: const EdgeInsets.fromLTRB(
        RfSpace.s20,
        RfSpace.s12,
        RfSpace.s20,
        0,
      ),
      padding: const EdgeInsets.all(RfSpace.s16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(RfRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.homeCycle(a.cycle.name),
            style: t.overline.copyWith(color: c.textMuted),
          ),
          const SizedBox(height: RfSpace.s12),
          // At large text four across would cut every name.
          if (MediaQuery.textScalerOf(context).scale(1) > 1.3)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: RfSpace.s4,
              children: [for (final (d, o) in shown) tile(d, o)],
            )
          else
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: RfSpace.s8,
                children: [
                  for (final (d, o) in shown) Expanded(child: tile(d, o)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
