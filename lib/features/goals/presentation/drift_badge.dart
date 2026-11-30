import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/router.dart';
import '../../../app/theme/rf_scales.dart';
import '../../../app/theme/rf_tokens.dart';
import '../../../app/theme/rf_typography.dart';
import '../domain/check_in_rules.dart';
import 'goal_text.dart';

// GOL-02 AC5: "Drifting", why, and the two ways to fix it. The word and the
// reason carry the status, not the colour.
class DriftBadge extends StatelessWidget {
  const DriftBadge({required this.goalId, required this.drift, super.key});

  final String goalId;
  final Drift drift;

  static ValueKey<String> badgeKey(String id) => ValueKey('goal.drift.$id');
  static ValueKey<String> deadlineKey(String id) =>
      ValueKey('goal.drift.deadline.$id');
  static ValueKey<String> targetKey(String id) =>
      ValueKey('goal.drift.target.$id');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    final button = TextButton.styleFrom(
      minimumSize: const Size(RfSize.minTarget, RfSize.minTarget),
      foregroundColor: c.actionInk,
      textStyle: t.labelStrong,
    );

    return Column(
      key: badgeKey(goalId),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: RfSpace.s8),
        MergeSemantics(
          child: Wrap(
            spacing: RfSpace.s8,
            runSpacing: RfSpace.s4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: RfSpace.s8,
                  vertical: RfSpace.s4,
                ),
                decoration: BoxDecoration(
                  color: c.missedTint,
                  borderRadius: BorderRadius.circular(RfRadius.pill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.trending_down,
                      size: RfSize.iconSm,
                      color: c.missedOnTint,
                    ),
                    const SizedBox(width: RfSpace.s4),
                    Text(
                      l10n.goalDrifting,
                      style: t.labelStrong.copyWith(color: c.missedOnTint),
                    ),
                  ],
                ),
              ),
              Text(
                driftText(l10n, drift),
                style: t.label.copyWith(color: c.textPrimary),
              ),
            ],
          ),
        ),
        Wrap(
          spacing: RfSpace.s8,
          children: [
            TextButton(
              key: deadlineKey(goalId),
              style: button,
              onPressed: () =>
                  context.push(Routes.goalEdit(goalId, focus: 'deadline')),
              child: Text(l10n.goalAdjustDeadline),
            ),
            TextButton(
              key: targetKey(goalId),
              style: button,
              onPressed: () =>
                  context.push(Routes.goalEdit(goalId, focus: 'target')),
              child: Text(l10n.goalEditTarget),
            ),
          ],
        ),
      ],
    );
  }
}
