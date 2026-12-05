import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/router.dart';
import '../../../app/theme/rf_scales.dart';
import '../../../app/theme/rf_tokens.dart';
import '../../../app/theme/rf_typography.dart';
import '../../../app/theme/theme_mode.dart';
import '../../../app/widgets/rf_button.dart';
import '../../../app/widgets/rf_segmented.dart';
import '../../../app/widgets/rf_stepper.dart';
import '../../../core/clock.dart';
import '../../../core/metrics/units.dart';
import '../../../data/crash/crash_reports.dart';
import '../../../data/sync/providers.dart';
import '../../auth/data/deletion_providers.dart';
import '../../auth/data/providers.dart';
import '../../auth/presentation/account_section.dart';
import '../../body/data/providers.dart';
import '../../body/presentation/body_details_screen.dart';
import '../../notifications/data/providers.dart';
import '../../workout/presentation/template_format.dart';
import '../data/providers.dart';
import '../domain/settings.dart';
import 'backup_screen.dart';
import 'plates_text.dart';

// Screen 23: the AUTH-01 account section, then Settings (SET-01 AC1).
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  static const aboutKey = ValueKey('settings.about');
  static const restKey = ValueKey('settings.rest');
  static const platesKey = ValueKey('settings.plates');
  static const notificationsKey = ValueKey('settings.notifications');
  static const backupKey = ValueKey('settings.backup');
  static const exportKey = ValueKey('settings.export');
  static const crashKey = ValueKey('settings.crash');
  static const deleteKey = ValueKey('settings.delete');

  Future<void> _write(
    BuildContext context,
    Future<void> Function() write,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await write();
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(l10n.settingsSaveFailed)));
    }
  }

  Future<void> _editRest(
    BuildContext context,
    WidgetRef ref,
    int current,
  ) async {
    final l10n = AppLocalizations.of(context);
    final repo = ref.read(settingsRepositoryProvider);
    var value = current;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) {
        final t = RfTextStyles.of(context);
        final c = RfColors.of(context);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              RfSpace.s20,
              0,
              RfSpace.s20,
              RfSpace.s20,
            ),
            child: StatefulBuilder(
              builder: (context, setState) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.settingsRest, style: t.heading),
                  const SizedBox(height: RfSpace.s12),
                  RfStepper(
                    label: l10n.settingsRest,
                    value: value.toDouble(),
                    step: restStepSec.toDouble(),
                    min: 0,
                    max: maxRestSec.toDouble(),
                    format: (v) => restText(v.round()),
                    onChanged: (v) => setState(() => value = v.round()),
                  ),
                  const SizedBox(height: RfSpace.s8),
                  Text(
                    l10n.settingsRestHint,
                    style: t.label.copyWith(color: c.textSecondary),
                  ),
                  const SizedBox(height: RfSpace.s16),
                  RfButton(
                    label: l10n.settingsDone,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    if (value != current && context.mounted) {
      await _write(context, () => repo.setDefaultRest(value));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    final settings =
        ref.watch(trainingSettingsProvider).value ?? const TrainingSettings();
    final reminder = ref.watch(reminderPrefProvider).value;
    final notif = ref.watch(notificationPrefsProvider).value;
    final theme = ref.watch(appThemeModeProvider);
    final crash = ref.watch(crashReportsOnProvider);
    final repo = ref.read(settingsRepositoryProvider);
    final u = settings.units;
    final restored = ref.watch(authRestoredProvider);
    final user = ref.watch(currentUserProvider).value;
    final deleting = ref.watch(deletionPendingProvider).value ?? false;

    Widget row(Key key, String title, String value, VoidCallback onTap) =>
        ListTile(
          key: key,
          minTileHeight: RfSize.minTarget,
          contentPadding: const EdgeInsets.symmetric(horizontal: RfSpace.s16),
          title: Text(title, style: t.body.copyWith(color: c.textPrimary)),
          subtitle: Text(
            value,
            style: t.label.copyWith(color: c.textSecondary),
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        );

    Widget caption(String text) => ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.only(bottom: RfSpace.s4),
        child: Text(text, style: t.label.copyWith(color: c.textSecondary)),
      ),
    );

    // A Material, so the rows' ink shows on the card (UI-02 AC9).
    Widget group(String title, List<Widget> rows) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: RfSpace.s16, bottom: RfSpace.s8),
          child: Semantics(
            header: true,
            child: Text(title, style: t.overline.copyWith(color: c.textMuted)),
          ),
        ),
        Material(
          color: c.surface,
          borderRadius: BorderRadius.circular(RfRadius.lg),
          clipBehavior: Clip.antiAlias,
          child: Column(children: rows),
        ),
      ],
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabProfile)),
      // N12: until the saved session is read back, a null user is "not known
      // yet", and the account card would arrive late and push Settings down.
      body: !restored.hasValue && !restored.hasError
          ? const SizedBox.shrink()
          : ListView(
              children: [
                const AccountSection(),
                Padding(
                  padding: const EdgeInsets.all(RfSpace.s16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(l10n.settingsTitle, style: t.heading),
                      ),
                      const SizedBox(height: RfSpace.s12),
                      // F10: say what each switch sets; the control reads its own
                      // label, so this one is visual only.
                      caption(l10n.settingsUnits),
                      RfSegmented<UnitSystem>(
                        label: l10n.settingsUnits,
                        allowNone: false,
                        options: {
                          UnitSystem.metric: l10n.settingsUnitsMetric,
                          UnitSystem.imperial: l10n.settingsUnitsImperial,
                        },
                        selected: u,
                        onChanged: (v) {
                          if (v != null && v != u) {
                            _write(context, () => repo.setUnits(v));
                          }
                        },
                      ),
                      const SizedBox(height: RfSpace.s16),
                      caption(l10n.settingsTheme),
                      RfSegmented<ThemeMode>(
                        label: l10n.settingsTheme,
                        allowNone: false,
                        options: {
                          ThemeMode.system: l10n.settingsThemeSystem,
                          ThemeMode.light: l10n.settingsThemeLight,
                          ThemeMode.dark: l10n.settingsThemeDark,
                        },
                        selected: theme,
                        onChanged: (v) {
                          if (v != null) {
                            _write(
                              context,
                              () => ref
                                  .read(appThemeModeProvider.notifier)
                                  .set(v),
                            );
                          }
                        },
                      ),
                      const SizedBox(height: RfSpace.s8),
                      group(l10n.settingsTraining, [
                        // BOD-03 AC1.
                        row(
                          aboutKey,
                          l10n.onbAboutTitle,
                          switch (ref.watch(bodyProfileProvider).value) {
                                final p? => bodyDetailsSummary(l10n, p, u),
                                null => null,
                              } ??
                              l10n.profileAboutNone,
                          () => context.push(Routes.bodyDetails),
                        ),
                        row(
                          restKey,
                          l10n.settingsRest,
                          restText(settings.restSec),
                          () => _editRest(context, ref, settings.restSec),
                        ),
                        row(
                          platesKey,
                          l10n.settingsPlates,
                          l10n.settingsPlatesSummary(
                            plateWeight(l10n, inUnit(settings.barKg(u), u), u),
                            settings.platesKg(u).length,
                          ),
                          () => context.push(Routes.plates),
                        ),
                      ]),
                      group(l10n.settingsApp, [
                        // NTF-01 AC6.
                        row(
                          notificationsKey,
                          l10n.notificationsTitle,
                          l10n.settingsNotificationsSummary(
                            [
                              reminder?.on ?? false,
                              notif?.streakOn ?? false,
                              notif?.weeklyOn ?? false,
                              notif?.restOn ?? false,
                              notif?.goalOn ?? false,
                            ].where((on) => on).length,
                            5,
                          ),
                          () => context.push(Routes.notificationSettings),
                        ),
                        // SYN-01 AC9.
                        row(
                          backupKey,
                          l10n.backupTitle,
                          backedUpText(
                            l10n,
                            Localizations.localeOf(context).toString(),
                            ref.watch(syncStatusProvider).value?.backedUpAt,
                            ref.read(clockProvider)(),
                          ),
                          () => context.push(Routes.backup),
                        ),
                        // SYN-03 AC1.
                        row(
                          exportKey,
                          l10n.exportTitle,
                          l10n.exportSummary,
                          () => context.push(Routes.export),
                        ),
                        // NFR-09 AC4.
                        SwitchListTile(
                          key: crashKey,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: RfSpace.s16,
                          ),
                          title: Text(
                            l10n.crashTitle,
                            style: t.body.copyWith(color: c.textPrimary),
                          ),
                          subtitle: Text(
                            l10n.crashSummary,
                            style: t.label.copyWith(color: c.textSecondary),
                          ),
                          value: crash.value ?? false,
                          onChanged: crash.hasValue
                              ? (on) => _write(
                                  context,
                                  () => ref
                                      .read(crashReportsPrefProvider)
                                      .set(on),
                                )
                              : null,
                        ),
                      ]),
                      // DEL-01 AC1. With no session only an unfinished deletion
                      // has anything to act on.
                      if (user != null || deleting) ...[
                        const SizedBox(height: RfSpace.s32),
                        Material(
                          color: c.surface,
                          borderRadius: BorderRadius.circular(RfRadius.lg),
                          clipBehavior: Clip.antiAlias,
                          child: ListTile(
                            key: deleteKey,
                            minTileHeight: RfSize.minTarget,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: RfSpace.s16,
                            ),
                            leading: Icon(
                              Icons.delete_outline,
                              color: c.missedInk,
                            ),
                            title: Text(
                              deleting
                                  ? l10n.deleteFinish
                                  : user?.isGuest ?? false
                                  ? l10n.deleteTitleGuest
                                  : l10n.deleteTitle,
                              style: t.body.copyWith(color: c.missedInk),
                            ),
                            onTap: () => context.push(Routes.deleteAccount),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
