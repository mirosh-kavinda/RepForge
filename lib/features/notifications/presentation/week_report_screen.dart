import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/rf_scales.dart';
import '../../../app/theme/rf_tokens.dart';
import '../../../app/theme/rf_typography.dart';
import '../../../app/widgets/rf_art.dart';
import '../../../core/clock.dart';
import '../../../core/metrics/units.dart';
import '../../body/presentation/body_results.dart';
import '../../logger/presentation/summary_format.dart';
import '../../onboarding/data/providers.dart';
import '../../progress/data/providers.dart';
import '../../progress/domain/muscle_rules.dart';
import '../../progress/domain/progress_rules.dart';
import '../../progress/presentation/muscle_section.dart';
import '../data/providers.dart';
import '../domain/week_report.dart';

const _minus = '−';

// NTF-01 AC3, screen 22: one week; swipe (or the arrows) for earlier ones.
class WeekReportScreen extends ConsumerStatefulWidget {
  const WeekReportScreen({required this.week, super.key});

  // Any day of the week to open on.
  final DateTime week;

  static const previousKey = ValueKey('report.previous');
  static const nextKey = ValueKey('report.next');

  @override
  ConsumerState<WeekReportScreen> createState() => _WeekReportScreenState();
}

class _WeekReportScreenState extends ConsumerState<WeekReportScreen> {
  late final DateTime _thisWeek;
  late final PageController _pages;
  late int _page;

  // Page 0 is this week; page n is n weeks before.
  DateTime _weekAt(int page) =>
      DateTime.utc(_thisWeek.year, _thisWeek.month, _thisWeek.day - 7 * page);

  @override
  void initState() {
    super.initState();
    _thisWeek = weekStart(ref.read(todayProvider));
    final days = _thisWeek.difference(weekStart(widget.week)).inDays;
    _page = days < 0 ? 0 : days ~/ 7;
    _pages = PageController(initialPage: _page);
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int page) => _pages.animateToPage(
    page,
    duration: const Duration(milliseconds: 250),
    curve: Curves.easeOut,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    final locale = Localizations.localeOf(context).toString();
    final week = _weekAt(_page);
    final end = DateTime.utc(week.year, week.month, week.day + 6);
    final range = l10n.reportRange(
      DateFormat.MMMd(locale).format(week),
      DateFormat.MMMd(locale).format(end),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.reportTitle)),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: RfSpace.s8),
              child: Row(
                children: [
                  IconButton(
                    key: WeekReportScreen.previousKey,
                    tooltip: l10n.reportPrevious,
                    icon: const Icon(Icons.chevron_left),
                    onPressed: () => _go(_page + 1),
                  ),
                  Expanded(
                    child: Semantics(
                      header: true,
                      liveRegion: true,
                      child: Column(
                        children: [
                          Text(
                            range,
                            textAlign: TextAlign.center,
                            style: t.heading.copyWith(color: c.textPrimary),
                          ),
                          if (_page == 0)
                            Text(
                              l10n.reportThisWeek,
                              textAlign: TextAlign.center,
                              style: t.label.copyWith(color: c.textSecondary),
                            ),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    key: WeekReportScreen.nextKey,
                    tooltip: l10n.reportNext,
                    icon: const Icon(Icons.chevron_right),
                    onPressed: _page == 0 ? null : () => _go(_page - 1),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pages,
                // Older weeks to the left.
                reverse: true,
                onPageChanged: (p) => setState(() => _page = p),
                itemBuilder: (context, page) => _WeekPage(week: _weekAt(page)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekPage extends ConsumerWidget {
  const _WeekPage({required this.week});

  final DateTime week;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    final units = ref.watch(unitSystemProvider).value ?? UnitSystem.metric;
    final report = ref.watch(weekSummaryProvider(week));
    return switch (report) {
      AsyncValue(:final value?) when value.isEmpty => Padding(
        padding: const EdgeInsets.all(RfSpace.s24),
        child: Text(
          l10n.reportEmpty,
          textAlign: TextAlign.center,
          style: t.body.copyWith(color: c.textSecondary),
        ),
      ),
      AsyncValue(:final value?) => ListView(
        padding: const EdgeInsets.all(RfSpace.s16),
        children: [
          if (value.planned > 0 && value.done >= value.planned) ...[
            const Center(
              child: RfArt(
                RfArtwork.trophy,
                width: RfSize.poseLg,
                height: RfSize.poseLg,
              ),
            ),
            Text(
              l10n.reportPerfect,
              textAlign: TextAlign.center,
              style: t.heading,
            ),
          ],
          ..._rows(l10n, value, units),
          const SizedBox(height: RfSpace.s16),
          _WeekMuscles(week: weekStart(week)),
        ],
      ),
      AsyncError() => Padding(
        padding: const EdgeInsets.all(RfSpace.s24),
        child: Text(
          l10n.reportEmpty,
          style: t.body.copyWith(color: c.textSecondary),
        ),
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }

  List<Widget> _rows(AppLocalizations l10n, WeekReport r, UnitSystem u) {
    final change = r.volumeChangePct;
    final weight = r.weightChangeKg;
    return [
      _Row(
        key: const ValueKey('report.workouts'),
        label: l10n.reportWorkouts,
        value: l10n.reportWorkoutsValue(r.done, r.planned),
      ),
      _Row(
        key: const ValueKey('report.volume'),
        label: l10n.reportVolume,
        value: volumeText(l10n, r.volumeKg, u),
        note: change == null
            ? l10n.reportVolumeNoBefore
            : l10n.reportVolumeChange(
                _signed('${change.abs().round()}%', change),
              ),
      ),
      _Row(
        key: const ValueKey('report.prs'),
        label: l10n.reportPrs,
        value: '${r.prs}',
      ),
      _Row(
        key: const ValueKey('report.streak'),
        label: l10n.reportStreak,
        value: l10n.reportDays(r.streak),
      ),
      _Row(
        key: const ValueKey('report.weight'),
        label: l10n.reportWeight,
        value: switch ((weight, r.weightKg)) {
          (final w?, _) => _signed(weightText(l10n, w.abs(), u), w),
          (null, final kg?) => weightText(l10n, kg, u),
          _ => l10n.reportWeightNone,
        },
        note: weight == null && r.weightKg != null
            ? l10n.reportWeightFirst
            : null,
        semanticValue: weight == null
            ? switch (r.weightKg) {
                final kg? => spokenWeight(l10n, kg, u),
                null => null,
              }
            : weight < 0
            ? l10n.summaryDown(spokenWeight(l10n, weight.abs(), u))
            : l10n.summaryUp(spokenWeight(l10n, weight.abs(), u)),
      ),
    ];
  }

  static String _signed(String amount, num v) => v > 0
      ? '+$amount'
      : v < 0
      ? '$_minus$amount'
      : amount;
}

// PRG-03 AC3, AC6, AC7: sets per muscle for this report's week, with the
// focus tip.
class _WeekMuscles extends ConsumerWidget {
  const _WeekMuscles({required this.week});

  final DateTime week;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(
      muscleSetsInProvider(
        week,
        DateTime.utc(week.year, week.month, week.day + 7),
      ),
    );
    if (!async.hasValue && !async.hasError) return const SizedBox.shrink();
    return MuscleSection(
      title: l10n.musclesTitleWeek,
      emptyText: l10n.musclesEmptyWeek,
      sets: async.value ?? noMuscleCounts,
      showTip: true,
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.value,
    this.note,
    this.semanticValue,
    super.key,
  });

  final String label;
  final String value;
  final String? note;
  final String? semanticValue;

  @override
  Widget build(BuildContext context) {
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    const tabular = [FontFeature.tabularFigures()];
    return MergeSemantics(
      child: Container(
        constraints: const BoxConstraints(minHeight: RfSize.minTarget),
        padding: const EdgeInsets.symmetric(vertical: RfSpace.s12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: c.divider, width: RfStroke.thin),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: t.label.copyWith(color: c.textSecondary)),
            Semantics(
              label: semanticValue,
              excludeSemantics: semanticValue != null,
              child: Text(
                value,
                style: t.title.copyWith(
                  color: c.textPrimary,
                  fontFeatures: tabular,
                ),
              ),
            ),
            if (note != null)
              Text(
                note!,
                style: t.body.copyWith(
                  color: c.textSecondary,
                  fontFeatures: tabular,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
