import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/rf_scales.dart';
import '../../../app/theme/rf_tokens.dart';
import '../../../app/theme/rf_typography.dart';
import '../../schedule/data/providers.dart';
import '../../settings/data/providers.dart';
import '../../settings/domain/settings.dart';
import '../../settings/presentation/plates_text.dart';
import '../data/providers.dart';
import '../domain/notification_prefs.dart';

// NTF-01 AC6, AC8 (and SET-01 AC8, AC10): each type on or off, its time,
// quiet hours, and a notice when the phone blocks notifications.
class NotificationsSettingsScreen extends ConsumerStatefulWidget {
  const NotificationsSettingsScreen({super.key});

  static const reminderKey = ValueKey('notif.reminder');
  static const reminderTimeKey = ValueKey('notif.reminderTime');
  static const streakKey = ValueKey('notif.streak');
  static const streakTimeKey = ValueKey('notif.streakTime');
  static const weeklyKey = ValueKey('notif.weekly');
  static const restKey = ValueKey('notif.rest');
  static const goalKey = ValueKey('notif.goal');
  static const quietKey = ValueKey('notif.quiet');
  static const quietStartKey = ValueKey('notif.quietStart');
  static const quietEndKey = ValueKey('notif.quietEnd');
  static const openSettingsKey = ValueKey('notif.openSettings');

  @override
  ConsumerState<NotificationsSettingsScreen> createState() =>
      _NotificationsSettingsScreenState();
}

class _NotificationsSettingsScreenState
    extends ConsumerState<NotificationsSettingsScreen>
    with WidgetsBindingObserver {
  bool? _allowed;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Back from the phone's settings.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _check();
  }

  Future<void> _check() async {
    final ok = await ref.read(notifierProvider).allowed();
    if (mounted) setState(() => _allowed = ok);
  }

  Future<void> _guard(Future<void> Function() save) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await save();
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(l10n.settingsSaveFailed)));
    }
  }

  // AC8: turning a type on asks once; the switch stays on either way.
  Future<void> _askIfOn(bool on) async {
    if (!on) return;
    final n = ref.read(notifierProvider);
    final ok = await n.allowed() || await n.request();
    if (mounted) setState(() => _allowed = ok);
  }

  Future<void> _reminder(ReminderPref p) async {
    await _guard(() => ref.read(settingsRepositoryProvider).setReminder(p));
  }

  Future<void> _prefs(NotificationPrefs p) async {
    await _guard(() => ref.read(notificationPrefsRepositoryProvider).save(p));
  }

  Future<int?> _pick(int minutes) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
    );
    return picked == null ? null : picked.hour * 60 + picked.minute;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    final reminder = ref.watch(reminderPrefProvider).value;
    final prefs = ref.watch(notificationPrefsProvider).value;
    final cycle = ref.watch(activeCycleProvider);

    Widget header(String text) => Padding(
      padding: const EdgeInsets.only(top: RfSpace.s24, bottom: RfSpace.s4),
      child: Semantics(
        header: true,
        child: Text(text, style: t.label.copyWith(color: c.textSecondary)),
      ),
    );

    Widget toggle(
      Key key,
      String title,
      String? subtitle,
      bool value,
      ValueChanged<bool> onChanged,
    ) => SwitchListTile(
      key: key,
      contentPadding: EdgeInsets.zero,
      title: Text(title, style: t.body.copyWith(color: c.textPrimary)),
      subtitle: subtitle == null
          ? null
          : Text(subtitle, style: t.label.copyWith(color: c.textSecondary)),
      value: value,
      onChanged: onChanged,
    );

    Widget time(
      Key key,
      String title,
      int minutes, {
      required bool enabled,
      required ValueChanged<int> onPicked,
    }) => ListTile(
      key: key,
      minTileHeight: RfSize.minTarget,
      contentPadding: EdgeInsets.zero,
      enabled: enabled,
      title: Text(title, style: t.body.copyWith(color: c.textPrimary)),
      subtitle: Text(
        reminderTime(context, minutes),
        style: t.label.copyWith(color: c.textSecondary),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () async {
        final m = await _pick(minutes);
        if (m != null) onPicked(m);
      },
    );

    Widget note(String text) => Padding(
      padding: const EdgeInsets.only(top: RfSpace.s4),
      child: Text(text, style: t.body.copyWith(color: c.textSecondary)),
    );

    if (reminder == null || prefs == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.notificationsSettingsTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final anyOn =
        reminder.on ||
        prefs.streakOn ||
        prefs.weeklyOn ||
        prefs.restOn ||
        prefs.goalOn;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.notificationsSettingsTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(RfSpace.s16),
          children: [
            if (anyOn && _allowed == false)
              BlockedNotice(
                onOpen: () => ref.read(notifierProvider).openSettings(),
              ),
            header(l10n.settingsReminder),
            toggle(
              NotificationsSettingsScreen.reminderKey,
              l10n.reminderSwitch,
              null,
              reminder.on,
              (on) async {
                await _reminder(reminder.copyWith(on: on));
                await _askIfOn(on);
              },
            ),
            time(
              NotificationsSettingsScreen.reminderTimeKey,
              l10n.reminderTime,
              reminder.minutes,
              enabled: reminder.on,
              onPicked: (m) => _reminder(reminder.copyWith(minutes: m)),
            ),
            if (reminder.on && cycle.hasValue && cycle.value == null)
              note(l10n.reminderNoCycle),
            header(l10n.notifStreakHeader),
            toggle(
              NotificationsSettingsScreen.streakKey,
              l10n.notifStreakSwitch,
              l10n.notifStreakHint,
              prefs.streakOn,
              (on) async {
                await _prefs(prefs.copyWith(streakOn: on));
                await _askIfOn(on);
              },
            ),
            time(
              NotificationsSettingsScreen.streakTimeKey,
              l10n.reminderTime,
              prefs.streakMinutes,
              enabled: prefs.streakOn,
              onPicked: (m) => _prefs(prefs.copyWith(streakMinutes: m)),
            ),
            header(l10n.notifWeeklyHeader),
            toggle(
              NotificationsSettingsScreen.weeklyKey,
              l10n.notifWeeklySwitch,
              l10n.notifWeeklyHint(reminderTime(context, 8 * 60)),
              prefs.weeklyOn,
              (on) async {
                await _prefs(prefs.copyWith(weeklyOn: on));
                await _askIfOn(on);
              },
            ),
            // GOL-02 AC7.
            header(l10n.notifGoalHeader),
            toggle(
              NotificationsSettingsScreen.goalKey,
              l10n.notifGoalSwitch,
              l10n.notifGoalHint,
              prefs.goalOn,
              (on) async {
                await _prefs(prefs.copyWith(goalOn: on));
                await _askIfOn(on);
              },
            ),
            header(l10n.notifRestHeader),
            toggle(
              NotificationsSettingsScreen.restKey,
              l10n.notifRestSwitch,
              l10n.notifRestHint,
              prefs.restOn,
              (on) async {
                await _prefs(prefs.copyWith(restOn: on));
                await _askIfOn(on);
              },
            ),
            header(l10n.notifQuietHeader),
            toggle(
              NotificationsSettingsScreen.quietKey,
              l10n.notifQuietSwitch,
              l10n.notifQuietHint,
              prefs.quietOn,
              (on) => _prefs(prefs.copyWith(quietOn: on)),
            ),
            time(
              NotificationsSettingsScreen.quietStartKey,
              l10n.notifQuietFrom,
              prefs.quietStart,
              enabled: prefs.quietOn,
              onPicked: (m) => _prefs(prefs.copyWith(quietStart: m)),
            ),
            time(
              NotificationsSettingsScreen.quietEndKey,
              l10n.notifQuietTo,
              prefs.quietEnd,
              enabled: prefs.quietOn,
              onPicked: (m) => _prefs(prefs.copyWith(quietEnd: m)),
            ),
          ],
        ),
      ),
    );
  }
}

// AC8: shared by Settings and the centre.
class BlockedNotice extends StatelessWidget {
  const BlockedNotice({required this.onOpen, super.key});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    return Container(
      padding: const EdgeInsets.all(RfSpace.s12),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(color: c.border, width: RfStroke.thin),
        borderRadius: BorderRadius.circular(RfRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.notifications_off_outlined, color: c.textPrimary),
              const SizedBox(width: RfSpace.s8),
              Expanded(
                child: Text(
                  l10n.notifBlocked,
                  style: t.body.copyWith(color: c.textPrimary),
                ),
              ),
            ],
          ),
          TextButton(
            key: NotificationsSettingsScreen.openSettingsKey,
            style: TextButton.styleFrom(
              minimumSize: const Size(RfSize.minTarget, RfSize.minTarget),
            ),
            onPressed: onOpen,
            child: Text(l10n.restOpenSettings),
          ),
        ],
      ),
    );
  }
}
