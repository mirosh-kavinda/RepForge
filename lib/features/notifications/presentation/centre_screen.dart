import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/router.dart';
import '../../../app/theme/rf_scales.dart';
import '../../../app/theme/rf_tokens.dart';
import '../../../app/theme/rf_typography.dart';
import '../../../core/clock.dart';
import '../data/providers.dart';
import '../domain/centre_groups.dart';
import '../domain/notification_log.dart';
import 'notifications_settings_screen.dart';

// NTF-01 AC7, AC8, screen 21: the last 30 days, newest first. What was
// unread when it opened stays marked "New" for this visit.
class CentreScreen extends ConsumerStatefulWidget {
  const CentreScreen({super.key});

  static const settingsKey = ValueKey('centre.settings');

  @override
  ConsumerState<CentreScreen> createState() => _CentreScreenState();
}

class _CentreScreenState extends ConsumerState<CentreScreen>
    with WidgetsBindingObserver {
  Set<String>? _new;
  bool? _allowed;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _check();
    ref.listenManual(centreEntriesProvider, (_, next) {
      if (next.value case final list?) _seen(list);
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // AC8: back from the phone's settings.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _check();
  }

  Future<void> _check() async {
    final ok = await ref.read(notifierProvider).allowed();
    if (mounted) setState(() => _allowed = ok);
  }

  void _seen(List<CentreEntry> entries) {
    if (_new != null) return;
    _new = {
      for (final e in entries)
        if (!e.read) e.key,
    };
    if (mounted) setState(() {});
    if (_new!.isNotEmpty) {
      ref.read(notificationLogProvider).markAllRead(ref.read(clockProvider)());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    final entries = ref.watch(centreEntriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notificationsTitle),
        actions: [
          IconButton(
            key: CentreScreen.settingsKey,
            tooltip: l10n.settingsTitle,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(Routes.centreSettings),
          ),
        ],
      ),
      body: SafeArea(
        child: switch (entries) {
          AsyncValue(:final value?) => ListView(
            padding: const EdgeInsets.symmetric(vertical: RfSpace.s8),
            children: [
              if (_allowed == false)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: RfSpace.s16,
                    vertical: RfSpace.s8,
                  ),
                  child: BlockedNotice(
                    onOpen: () => ref.read(notifierProvider).openSettings(),
                  ),
                ),
              if (value.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(RfSpace.s24),
                  child: Text(
                    l10n.centreEmpty,
                    textAlign: TextAlign.center,
                    style: t.body.copyWith(color: c.textSecondary),
                  ),
                ),
              for (final (g, list) in groupEntries(
                value,
                ref.watch(todayProvider),
              )) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    RfSpace.s16,
                    RfSpace.s12,
                    RfSpace.s16,
                    RfSpace.s4,
                  ),
                  child: Semantics(
                    header: true,
                    child: Text(switch (g) {
                      CentreGroup.today => l10n.centreToday,
                      CentreGroup.thisWeek => l10n.centreThisWeek,
                      CentreGroup.earlier => l10n.centreEarlier,
                    }, style: t.overline.copyWith(color: c.textMuted)),
                  ),
                ),
                for (final e in list)
                  _EntryTile(entry: e, isNew: _new?.contains(e.key) ?? false),
              ],
            ],
          ),
          AsyncError() => Center(
            child: Text(
              l10n.centreEmpty,
              style: t.body.copyWith(color: c.textSecondary),
            ),
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({required this.entry, required this.isNew});

  final CentreEntry entry;
  final bool isNew;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    final locale = Localizations.localeOf(context).toString();
    final when = DateFormat.MMMEd(locale).add_jm().format(entry.at.toLocal());
    final (icon, role) = switch (entry.type) {
      NotificationType.reminder => (Icons.fitness_center, RfRole.action),
      NotificationType.streak => (
        Icons.local_fire_department_outlined,
        RfRole.success,
      ),
      NotificationType.weekly => (Icons.insights_outlined, RfRole.rest),
      NotificationType.goal => (Icons.flag_outlined, RfRole.missed),
    };
    final tile = ListTile(
      key: ValueKey('centre.${entry.key}'),
      minTileHeight: RfSize.minTarget,
      contentPadding: const EdgeInsets.symmetric(horizontal: RfSpace.s16),
      leading: Container(
        width: RfSize.poseSm,
        height: RfSize.poseSm,
        decoration: BoxDecoration(
          color: c.tint(role),
          borderRadius: BorderRadius.circular(RfRadius.md),
        ),
        child: Icon(icon, size: RfSpace.s20, color: c.onTint(role)),
      ),
      title: Text(
        entry.title,
        style: t.body.copyWith(
          color: c.textPrimary,
          fontWeight: isNew ? FontWeight.w600 : null,
        ),
      ),
      subtitle: Text(
        '${entry.body}\n$when',
        style: t.label.copyWith(
          color: c.textSecondary,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      isThreeLine: true,
      // AC7: a dot and the word, not colour alone.
      trailing: isNew
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: RfSpace.s8,
                  height: RfSpace.s8,
                  decoration: BoxDecoration(
                    color: c.actionFill,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: RfSpace.s4),
                Text(
                  l10n.centreNew,
                  style: t.label.copyWith(color: c.actionInk),
                ),
              ],
            )
          : null,
      // Targets may sit in the tab shell, which can't be pushed over.
      onTap: () => context.go(entry.target),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: RfSpace.s16,
        vertical: RfSpace.s4,
      ),
      // A Material, so the tile's ink shows on the card.
      child: Material(
        color: c.surface,
        borderRadius: BorderRadius.circular(RfRadius.lg),
        clipBehavior: Clip.antiAlias,
        child: tile,
      ),
    );
  }
}
