import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/router.dart';
import '../../../app/theme/rf_scales.dart';
import '../../../app/theme/rf_tokens.dart';
import '../../../app/theme/rf_typography.dart';
import '../../../core/clock.dart';
import '../../body/data/providers.dart';

// UI-01 AC7.
class RestTips extends ConsumerWidget {
  const RestTips({super.key});

  static const snapshotKey = ValueKey('home.rest.snapshot');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    final snapshots = ref.watch(bodySnapshotsProvider);
    final last = snapshots.value?.firstOrNull?.date;
    final days = last == null
        ? null
        : ref.watch(todayProvider).difference(last).inDays;

    Widget tip(
      IconData icon,
      String title,
      String? body, {
      Key? key,
      VoidCallback? onTap,
    }) => ListTile(
      key: key,
      contentPadding: EdgeInsets.zero,
      minTileHeight: RfSize.minTarget,
      leading: Container(
        width: RfSize.poseSm,
        height: RfSize.poseSm,
        decoration: BoxDecoration(
          color: c.restTint,
          borderRadius: BorderRadius.circular(RfRadius.md),
        ),
        child: Icon(icon, size: RfSpace.s20, color: c.restOnTint),
      ),
      title: Text(title, style: t.labelStrong.copyWith(color: c.textPrimary)),
      subtitle: body == null
          ? null
          : Text(body, style: t.label.copyWith(color: c.textMuted)),
      trailing: onTap == null
          ? null
          : Icon(Icons.chevron_right, color: c.textMuted),
      onTap: onTap,
    );

    // A list tile paints its ink on a Material; the card is a plain box.
    return Material(
      type: MaterialType.transparency,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          tip(Icons.self_improvement, l10n.restMobility, l10n.restMobilityBody),
          tip(Icons.directions_walk, l10n.restWalk, l10n.restWalkBody),
          tip(
            Icons.monitor_weight_outlined,
            l10n.restSnapshot,
            !snapshots.hasValue
                ? null
                : days == null
                ? l10n.restSnapshotNone
                : l10n.restSnapshotAgo(days < 0 ? 0 : days),
            key: snapshotKey,
            onTap: () => context.push(Routes.bodyNew),
          ),
        ],
      ),
    );
  }
}
