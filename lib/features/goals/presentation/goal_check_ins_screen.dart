import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/rf_scales.dart';
import '../../../app/theme/rf_tokens.dart';
import '../../../app/theme/rf_typography.dart';
import '../../../core/metrics/units.dart';
import '../../onboarding/data/providers.dart';
import '../data/providers.dart';
import 'goal_text.dart';

// GOL-02 AC2: a goal's check-ins, newest first.
class GoalCheckInsScreen extends ConsumerWidget {
  const GoalCheckInsScreen({required this.id, super.key});

  final String id;

  static ValueKey<String> rowKey(DateTime week) =>
      ValueKey('checkIn.${week.toIso8601String()}');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    final locale = Localizations.localeOf(context).toString();
    final units = ref.watch(unitSystemProvider).value ?? UnitSystem.metric;
    final goal = ref
        .watch(goalsProvider)
        .value
        ?.where((g) => g.id == id)
        .firstOrNull;
    final lift = goal?.exerciseId == null
        ? null
        : ref.watch(goalLiftNameProvider(goal!.exerciseId!)).value ??
              l10n.goalLift;
    final checkIns = ref.watch(goalCheckInsOfProvider(id)).value;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          goal == null
              ? l10n.goalCheckIns
              : '${l10n.goalCheckIns} · ${goalName(l10n, goal, lift)}',
        ),
      ),
      body: SafeArea(
        child: switch (checkIns) {
          null => const Center(child: CircularProgressIndicator()),
          [] => Center(
            child: Padding(
              padding: const EdgeInsets.all(RfSpace.s24),
              child: Text(
                l10n.goalCheckInsEmpty,
                style: t.body.copyWith(color: c.textSecondary),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          final list => ListView(
            padding: const EdgeInsets.all(RfSpace.s16),
            children: [
              for (final ci in list)
                Container(
                  key: rowKey(ci.week),
                  margin: const EdgeInsets.only(bottom: RfSpace.s8),
                  padding: const EdgeInsets.all(RfSpace.s16),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(RfRadius.lg),
                  ),
                  child: MergeSemantics(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.goalCheckInWeek(goalDate(locale, ci.week)),
                          style: t.labelStrong.copyWith(color: c.textPrimary),
                        ),
                        const SizedBox(height: RfSpace.s4),
                        Text(
                          ci.value == null || goal == null
                              ? l10n.goalCheckInNoData
                              : goalValue(l10n, goal.type, ci.value!, units),
                          style: t.body.copyWith(color: c.textPrimary),
                        ),
                        Text(
                          [
                            projectionText(l10n, locale, ci.projection),
                            if (ci.pace case final p?) paceText(l10n, p),
                          ].join(' · '),
                          style: t.label.copyWith(color: c.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        },
      ),
    );
  }
}
