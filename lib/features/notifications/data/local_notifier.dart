import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../data/notifications/local_notifications.dart';
import '../../settings/domain/reminder_rules.dart';
import '../domain/notification_log.dart';
import '../domain/notifier.dart';

// Id blocks per type; the rest timer (LOG-03) uses 3001.
const _reminderIds = 4000;
const _streakId = 4100;
const _weeklyId = 4200;
const _goalIds = 4300;
const _goalWindow = 100;

class LocalNotifier implements Notifier {
  LocalNotifier([LocalNotifications? notifications])
    : _n = notifications ?? LocalNotifications.instance;

  final LocalNotifications _n;

  // AC6: one Android channel per type, so each can be muted on the phone.
  static NotificationDetails _details(NotificationType type) {
    final (id, name, about) = switch (type) {
      NotificationType.reminder => (
        'workout_reminder',
        'Workout reminder',
        'Reminds you on days your cycle plans a workout.',
      ),
      NotificationType.streak => (
        'streak_nudge',
        'Streak nudge',
        "Evening nudge when a training day's workout is still open.",
      ),
      NotificationType.weekly => (
        'weekly_report',
        'Weekly report',
        'Monday summary of your week.',
      ),
      NotificationType.goal => (
        'goal_alert',
        'Goal alerts',
        'When a goal starts drifting from its date.',
      ),
    };
    return NotificationDetails(
      android: AndroidNotificationDetails(
        id,
        name,
        channelDescription: about,
        category: AndroidNotificationCategory.reminder,
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBanner: true,
      ),
    );
  }

  @override
  Future<bool> allowed() => _n.allowed();

  @override
  Future<bool> request() => _n.request();

  // One replace at a time, in call order, so the latest list wins.
  Future<void> _last = Future.value();

  @override
  Future<void> replaceAll(List<PlannedNotification> planned) {
    final next = _last.catchError((Object _) {}).then((_) => _replace(planned));
    _last = next;
    return next;
  }

  Future<void> _replace(List<PlannedNotification> planned) async {
    await _n.ready();
    final exact = await _n.android?.canScheduleExactNotifications() ?? false;
    for (final id in [
      for (var i = 0; i < reminderWindow; i++) _reminderIds + i,
      _streakId,
      _weeklyId,
      for (var i = 0; i < _goalWindow; i++) _goalIds + i,
    ]) {
      await _n.plugin.cancel(id: id);
    }
    var reminders = 0;
    var goals = 0;
    for (final p in planned) {
      if (p.type == NotificationType.reminder && reminders == reminderWindow) {
        continue;
      }
      if (p.type == NotificationType.goal && goals == _goalWindow) continue;
      final id = switch (p.type) {
        NotificationType.reminder => _reminderIds + reminders++,
        NotificationType.streak => _streakId,
        NotificationType.weekly => _weeklyId,
        NotificationType.goal => _goalIds + goals++,
      };
      // A UTC instant, as the rest timer: no time zone database needed. A
      // clock change before it fires is fixed by the next re-plan (AC9).
      await _n.plugin.zonedSchedule(
        id: id,
        scheduledDate: tz.TZDateTime.from(p.at.toUtc(), tz.UTC),
        notificationDetails: _details(p.type),
        androidScheduleMode: exact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
        title: p.title,
        body: p.body,
        payload: p.target,
      );
    }
  }

  @override
  Future<void> openSettings() => _n.openSettings();
}
