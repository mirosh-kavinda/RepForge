import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/data/local/app_database.dart';
import 'package:repforge/data/local/local_data_wiper.dart';
import 'package:repforge/features/notifications/data/drift_notification_log.dart';
import 'package:repforge/features/notifications/data/drift_notification_prefs.dart';
import 'package:repforge/features/notifications/domain/notification_log.dart';
import 'package:repforge/features/notifications/domain/notification_prefs.dart';

final now = DateTime.utc(2026, 11, 24, 12);

PlannedNotification planned(
  NotificationType type,
  DateTime at, {
  String title = 't',
}) => PlannedNotification(
  type: type,
  day: DateTime(at.year, at.month, at.day),
  at: at,
  title: title,
  body: 'b',
  target: '/home',
);

void main() {
  late AppDatabase db;
  late DriftNotificationLog log;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    log = DriftNotificationLog(db);
  });
  tearDown(() => db.close());

  Future<List<String>> centre([DateTime? at]) async => [
    for (final e in await log.watchCentre(at ?? now).first) e.key,
  ];

  group('NTF-01 notification log', () {
    test(
      'AC7 the centre shows entries whose time has passed, newest first',
      () async {
        final earlier = planned(
          NotificationType.reminder,
          DateTime.utc(2026, 11, 23, 18),
        );
        final today = planned(
          NotificationType.streak,
          DateTime.utc(2026, 11, 24, 11),
        );
        final later = planned(
          NotificationType.weekly,
          DateTime.utc(2026, 11, 30, 8),
        );
        await log.sync([earlier, today, later], DateTime.utc(2026, 11, 23));
        expect(await centre(), [today.key, earlier.key]);
        expect(await centre(DateTime.utc(2026, 12)), [
          later.key,
          today.key,
          earlier.key,
        ]);
      },
    );

    test('AC7 a re-plan drops future entries, never past ones', () async {
      final past = planned(
        NotificationType.reminder,
        DateTime.utc(2026, 11, 24, 8),
      );
      final future = planned(
        NotificationType.streak,
        DateTime.utc(2026, 11, 24, 19),
      );
      await log.sync([past, future], DateTime.utc(2026, 11, 24, 7));
      await log.sync(const [], now);
      expect(await centre(DateTime.utc(2026, 12)), [past.key]);
    });

    test(
      'AC7 a shown entry keeps its time and text when planned again',
      () async {
        final shown = planned(
          NotificationType.reminder,
          DateTime.utc(2026, 11, 24, 8),
        );
        await log.sync([shown], DateTime.utc(2026, 11, 24, 7));
        await log.sync([
          planned(
            NotificationType.reminder,
            DateTime.utc(2026, 11, 24, 9),
            title: 'new',
          ),
        ], now);
        final entries = await log.watchCentre(now).first;
        expect((entries.single.at, entries.single.title), (shown.at, 't'));
      },
    );

    test('AC7 unread count; opening marks them read', () async {
      await log.sync([
        planned(NotificationType.reminder, DateTime.utc(2026, 11, 23, 8)),
        planned(NotificationType.streak, DateTime.utc(2026, 11, 23, 19)),
        planned(NotificationType.reminder, DateTime.utc(2026, 11, 25, 8)),
      ], DateTime.utc(2026, 11, 22));
      expect(await log.watchUnread(now).first, 2);
      await log.markAllRead(now);
      expect(await log.watchUnread(now).first, 0);
      expect((await log.watchCentre(now).first).every((e) => e.read), isTrue);
      expect(await log.watchUnread(DateTime.utc(2026, 11, 26)).first, 1);
    });

    test('AC7 entries older than 30 days go', () async {
      final old = planned(
        NotificationType.reminder,
        DateTime.utc(2026, 10, 1, 8),
      );
      await log.sync([old], DateTime.utc(2026, 9, 30));
      expect(await centre(DateTime.utc(2026, 10, 2)), [old.key]);
      expect(await centre(), isEmpty);
      await log.sync(const [], now);
      expect(await db.select(db.notificationEntries).get(), isEmpty);
    });

    test('edge sign-out clears the centre', () async {
      await log.sync([
        planned(NotificationType.reminder, DateTime.utc(2026, 11, 23, 8)),
      ], DateTime.utc(2026, 11, 22));
      await LocalDataWiper(db).wipeUserData();
      expect(await centre(), isEmpty);
    });
  });

  test(
    'GOL-02 AC6 shown goal keys: only those whose time has passed',
    () async {
      PlannedNotification goal(String id, DateTime at) => PlannedNotification(
        type: NotificationType.goal,
        day: DateTime.utc(2026, 11, 16),
        at: at,
        title: 't',
        body: 'b',
        target: '/progress/goals',
        subject: id,
      );
      final t = DateTime.utc(2026, 11, 23, 9);
      await log.sync([
        goal('a', t),
        goal('b', t.add(const Duration(hours: 2))),
        planned(NotificationType.weekly, t),
      ], t.subtract(const Duration(minutes: 1)));
      expect(
        await log.shownKeys(
          NotificationType.goal,
          t.add(const Duration(hours: 1)),
        ),
        {'goal:a:2026-11-16'},
      );
    },
  );

  group('NTF-01 notification prefs', () {
    test('AC6 defaults: on, 19:00, quiet 22:00–06:00', () async {
      expect(
        await DriftNotificationPrefs(db).watch().first,
        const NotificationPrefs(),
      );
      const d = NotificationPrefs();
      expect(
        (d.streakOn, d.weeklyOn, d.restOn, d.quietOn),
        (true, true, true, true),
      );
      expect((d.streakMinutes, d.quietStart, d.quietEnd), (1140, 1320, 360));
    });

    test('AC6 saved prefs read back; they stay on this phone', () async {
      final prefs = DriftNotificationPrefs(db);
      const p = NotificationPrefs(
        streakOn: false,
        streakMinutes: 20 * 60 + 30,
        weeklyOn: false,
        restOn: false,
        quietOn: false,
        quietStart: 23 * 60,
        quietEnd: 7 * 60,
      );
      await prefs.save(p);
      expect(await prefs.watch().first, p);
      expect(await db.select(db.outbox).get(), isEmpty);
    });

    test('GOL-02 AC7 goal alerts: on by default, saved off', () async {
      final prefs = DriftNotificationPrefs(db);
      expect((await prefs.watch().first).goalOn, isTrue);
      await prefs.save(const NotificationPrefs(goalOn: false));
      expect((await prefs.watch().first).goalOn, isFalse);
    });
  });

  test('NTF-01 v16 -> v17 adds notification_entries', () async {
    final dir = await Directory.systemTemp.createTemp('rf_migration');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/app.db');

    final v16 = AppDatabase(NativeDatabase(file));
    await v16.customStatement('DROP TABLE notification_entries');
    await v16.customStatement('PRAGMA user_version = 16');
    await v16.close();

    final v17 = AppDatabase(NativeDatabase(file));
    addTearDown(v17.close);
    expect(await v17.select(v17.notificationEntries).get(), isEmpty);
  });
}
