import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/features/notifications/domain/notification_prefs.dart';
import 'package:repforge/features/notifications/presentation/notifications_settings_screen.dart';
import 'package:repforge/features/schedule/domain/cycle.dart';
import 'package:repforge/features/settings/domain/settings.dart';
import 'package:repforge/features/settings/presentation/profile_screen.dart';

import '../../settings/fake_settings_repository.dart';
import '../../settings/settings_app.dart';
import '../fake_notifier.dart';
import '../notification_fakes.dart';

typedef S = NotificationsSettingsScreen;

final cycle = Cycle(
  id: 'c',
  name: 'Two',
  days: const [
    CycleDay(id: 'a', workoutId: 'push'),
    CycleDay(id: 'off'),
  ],
  isActive: true,
  startDate: DateTime.utc(2026, 11, 24),
  startDayIndex: 0,
);

Future<void> openNotifications(
  WidgetTester tester, {
  FakeSettingsRepository? repo,
  FakeNotifier? alarm,
  FakeNotificationPrefs? notif,
  List<Cycle>? cycles,
  double textScale = 1,
}) async {
  await pumpProfile(
    tester,
    repo: repo,
    alarm: alarm,
    notif: notif,
    cycles: cycles ?? [cycle],
    textScale: textScale,
  );
  await scrollTo(tester, find.byKey(ProfileScreen.notificationsKey));
  await tester.ensureVisible(find.byKey(ProfileScreen.notificationsKey));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(ProfileScreen.notificationsKey));
  await tester.pumpAndSettle();
}

Future<void> tapKey(WidgetTester tester, Key key) async {
  await tester.scrollUntilVisible(find.byKey(key), 200);
  await tester.tap(find.byKey(key));
  await tester.pumpAndSettle();
}

// The time picker in text mode: hours, minutes, OK.
Future<void> typeTime(WidgetTester tester, String h, String m) async {
  await tester.tap(find.byIcon(Icons.keyboard_outlined));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField).first, h);
  await tester.enterText(find.byType(TextField).last, m);
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
}

void main() {
  group('NTF-01 notifications settings', () {
    testWidgets('AC6 the Settings row counts what is on', (tester) async {
      await pumpProfile(tester, cycles: [cycle]);
      await scrollTo(tester, find.byKey(ProfileScreen.notificationsKey));
      // Defaults: streak, weekly, rest, goal alerts on; the reminder off.
      expect(find.text('4 of 5 on'), findsOneWidget);
    });

    testWidgets('AC6 each type turns off and is saved', (tester) async {
      await openNotifications(tester);
      await tapKey(tester, S.streakKey);
      await tapKey(tester, S.weeklyKey);
      await tapKey(tester, S.restKey);
      await tapKey(tester, S.goalKey);
      await tapKey(tester, S.quietKey);
      expect(
        notificationPrefs.prefs,
        const NotificationPrefs(
          streakOn: false,
          weeklyOn: false,
          restOn: false,
          goalOn: false,
          quietOn: false,
        ),
      );
      await tester.pageBack();
      await tester.pumpAndSettle();
      await scrollTo(tester, find.byKey(ProfileScreen.notificationsKey));
      expect(find.text('0 of 5 on'), findsOneWidget);
    });

    testWidgets('GOL-02 AC7 Goal alerts: on by default, with its hint', (
      tester,
    ) async {
      await openNotifications(tester);
      await scrollTo(tester, find.byKey(S.goalKey));
      expect(find.text('Goal alerts'), findsOneWidget);
      expect(find.text('Tell me when a goal drifts'), findsOneWidget);
      expect(
        find.text(
          'After the weekly check-in. Check-ins and badges continue either way.',
        ),
        findsOneWidget,
      );
      expect(notificationPrefs.prefs.goalOn, isTrue);
      await tapKey(tester, S.goalKey);
      expect(notificationPrefs.prefs.goalOn, isFalse);
    });

    testWidgets('AC6 streak nudge time and quiet hours are set', (
      tester,
    ) async {
      await openNotifications(tester);
      expect(find.text('7:00 PM'), findsOneWidget);
      await tapKey(tester, S.streakTimeKey);
      await typeTime(tester, '8', '30');
      expect(notificationPrefs.prefs.streakMinutes, 20 * 60 + 30);
      await tapKey(tester, S.quietStartKey);
      // The picker keeps the PM of 10:00 PM.
      await typeTime(tester, '11', '00');
      expect(notificationPrefs.prefs.quietStart, 23 * 60);
      expect(find.text('6:00 AM'), findsOneWidget);
    });

    testWidgets('SET-01 AC8 the workout reminder turns on with its time', (
      tester,
    ) async {
      await openNotifications(
        tester,
        repo: FakeSettingsRepository(
          reminder: const ReminderPref(minutes: 7 * 60),
        ),
      );
      await tapKey(tester, S.reminderKey);
      expect(settings.reminder.on, isTrue);
      await tapKey(tester, S.reminderTimeKey);
      await typeTime(tester, '9', '30');
      expect(settings.reminder.minutes, 9 * 60 + 30);
      expect(find.text('9:30 AM'), findsOneWidget);
    });

    testWidgets('AC8 blocked: asks once on turning on, then says so', (
      tester,
    ) async {
      final alarm = FakeNotifier(enabled: false, grant: false);
      await openNotifications(
        tester,
        alarm: alarm,
        notif: FakeNotificationPrefs(
          const NotificationPrefs(
            streakOn: false,
            weeklyOn: false,
            restOn: false,
            goalOn: false,
          ),
        ),
      );
      expect(find.byType(BlockedNotice), findsNothing);
      await tapKey(tester, S.streakKey);
      expect(alarm.requests, 1);
      expect(notificationPrefs.prefs.streakOn, isTrue);
      await tester.scrollUntilVisible(find.byType(BlockedNotice), -200);
      expect(
        find.text('Notifications are turned off for RepForge on this phone.'),
        findsOneWidget,
      );
      await tapKey(tester, S.openSettingsKey);
      expect(alarm.settingsOpened, 1);
    });

    testWidgets('SET-01 edge no cycle yet says nothing will fire', (
      tester,
    ) async {
      await openNotifications(
        tester,
        cycles: const [],
        repo: FakeSettingsRepository(reminder: const ReminderPref(on: true)),
      );
      expect(find.text('No cycle yet'), findsOneWidget);
    });

    testWidgets('a failed save says so', (tester) async {
      await openNotifications(
        tester,
        notif: FakeNotificationPrefs()..failWith = StateError('db'),
      );
      await tapKey(tester, S.weeklyKey);
      expect(
        find.text("Couldn't save that change. Try again."),
        findsOneWidget,
      );
    });

    testWidgets('NFR-06 fits at 200 % text; rows are 48 dp', (tester) async {
      await openNotifications(tester, textScale: 2);
      expect(tester.takeException(), isNull);
      await tester.scrollUntilVisible(find.byKey(S.quietEndKey), 200);
      expect(
        tester.getSize(find.byKey(S.quietEndKey)).height,
        greaterThanOrEqualTo(48),
      );
    });
  });
}
