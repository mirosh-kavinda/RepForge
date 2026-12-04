import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/router.dart';
import '../../../app/theme/rf_scales.dart';
import '../../../app/widgets/rf_page.dart';
import '../../../app/widgets/rf_segmented.dart';
import '../../../core/clock.dart';
import '../../body/data/providers.dart';
import '../../body/presentation/body_card.dart';
import '../data/providers.dart';
import '../domain/progress_rules.dart';
import 'adherence_section.dart';
import 'muscle_section.dart';
import 'progress_charts.dart';
import 'progress_sections.dart';

// Screen 06: range switch, adherence (PRG-02), charts (PRG-01), sets per
// muscle (PRG-03), Body card (BOD-01).
class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  static const goalsKey = ValueKey('progress.goals');
  static const weekKey = ValueKey('progress.week');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final range = ref.watch(selectedRangeProvider);
    // AC1: with nothing older than 4 weeks, every range shows the same.
    final shortest = rangeStart(
      ProgressRange.weeks4,
      ref.watch(todayProvider),
    )!;
    final history = ref.watch(statusHistoryProvider).value ?? const [];
    final snapshots = ref.watch(bodySnapshotsProvider).value ?? const [];
    final lifts = ref.watch(strengthProgressProvider).value?.series.points;
    final weeks = ref.watch(volumeProgressProvider).value ?? const [];
    final showRange = [
      for (final h in history) h.date,
      for (final s in snapshots) s.date,
      for (final p in lifts ?? const <ChartPoint>[]) p.date,
      for (final w in weeks)
        if (w.value > 0) w.date,
    ].any((d) => d.isBefore(shortest));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabProgress)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(RfSpace.s16),
          children: [
            if (showRange) ...[
              RfSegmented<ProgressRange>(
                label: l10n.rangeLabel,
                options: {
                  for (final r in ProgressRange.values) r: rangeName(l10n, r),
                },
                selected: range,
                onChanged: (r) {
                  if (r != null) {
                    ref.read(selectedRangeProvider.notifier).set(r);
                  }
                },
              ),
              const SizedBox(height: RfSpace.s8),
            ],
            Wrap(
              spacing: RfSpace.s8,
              children: [
                TextButton.icon(
                  key: ProgressScreen.goalsKey,
                  onPressed: () => context.push(Routes.goals),
                  icon: const Icon(Icons.flag_outlined),
                  label: Text(l10n.goalsOpen),
                ),
                // NTF-01 AC3.
                TextButton.icon(
                  key: ProgressScreen.weekKey,
                  onPressed: () =>
                      context.push(Routes.report(ref.read(todayProvider))),
                  icon: const Icon(Icons.insights_outlined),
                  label: Text(l10n.progressThisWeek),
                ),
              ],
            ),
            const SizedBox(height: RfSpace.s8),
            const RfColumns(
              start: [AdherenceSection(), StrengthSection(), VolumeSection()],
              end: [BodyTrendsSection(), MuscleCard(), BodyCard()],
            ),
          ],
        ),
      ),
    );
  }
}
