import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/router.dart';
import '../../../app/theme/rf_scales.dart';
import '../../../app/theme/rf_tokens.dart';
import '../../../app/theme/rf_typography.dart';
import '../../../app/widgets/rf_tappable.dart';
import '../../../core/clock.dart';
import '../../../core/metrics/units.dart';
import '../../body/data/providers.dart';
import '../../body/domain/body_snapshot.dart';
import '../../logger/data/providers.dart';
import '../../notifications/data/providers.dart';
import '../../onboarding/data/providers.dart';
import '../../progress/domain/progress_rules.dart';

// UI-01 AC6.
class HomeStats extends ConsumerWidget {
  const HomeStats({super.key});

  static const weightKey = ValueKey('home.weight');
  static const weekKey = ValueKey('home.week');
  static const prsKey = ValueKey('home.prs');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(todayProvider);
    final units = ref.watch(unitSystemProvider).value ?? UnitSystem.metric;
    final unit = units.mass == MassUnit.kg ? l10n.unitKg : l10n.unitLb;
    double inUnit(double kg) => units.mass == MassUnit.kg ? kg : kgToLb(kg);

    final weights = [
      for (final s
          in ref.watch(bodySnapshotsProvider).value ?? const <BodySnapshot>[])
        ?s.weightKg,
    ];
    final change = weights.length < 2
        ? null
        : inUnit(weights[0]) - inUnit(weights[1]);
    final sign = switch (change) {
      null => '',
      final v when v.abs() < 0.05 => '±',
      > 0 => '+',
      _ => '−',
    };
    final week = ref.watch(weekSummaryProvider(weekStart(today))).value;
    final from = DateTime.utc(today.year, today.month, today.day - 29);
    final prs = ref.watch(prCountProvider(from)).value;

    final tiles = [
      _Tile(
        key: weightKey,
        label: l10n.homeWeight,
        value: weights.isEmpty
            ? l10n.homeNoValue
            : inUnit(weights.first).toStringAsFixed(1),
        hint: change == null
            ? (weights.isEmpty ? '' : unit)
            : l10n.homeWeightChange(
                '$sign${change.abs().toStringAsFixed(1)} $unit',
              ),
        onTap: () => context.push(Routes.body),
      ),
      _Tile(
        key: weekKey,
        label: l10n.homeWeek,
        value: week == null || week.isEmpty
            ? l10n.homeNoValue
            : '${week.done}/${week.planned}',
        hint: l10n.homeWeekHint,
        onTap: () => context.push(Routes.report(today)),
      ),
      _Tile(
        key: prsKey,
        label: l10n.homePrs,
        value: prs == null ? l10n.homeNoValue : '$prs',
        hint: l10n.homePrsHint,
        onTap: () => context.go(Routes.progress),
      ),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: RfSpace.s20),
      child: MediaQuery.textScalerOf(context).scale(1) > 1.3
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: RfSpace.s8,
              children: tiles,
            )
          : IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: RfSpace.s8,
                children: [for (final w in tiles) Expanded(child: w)],
              ),
            ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.label,
    required this.value,
    required this.hint,
    required this.onTap,
    super.key,
  });

  final String label;
  final String value;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    return Semantics(
      button: true,
      label: [label, value, if (hint.isNotEmpty) hint].join(', '),
      onTap: onTap,
      excludeSemantics: true,
      child: RfTappable(
        radius: RfRadius.lg,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(RfSpace.s12),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(RfRadius.lg),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: t.label.copyWith(color: c.textMuted)),
              Text(value, style: t.heading),
              Text(hint, style: t.label.copyWith(color: c.textMuted)),
            ],
          ),
        ),
      ),
    );
  }
}
