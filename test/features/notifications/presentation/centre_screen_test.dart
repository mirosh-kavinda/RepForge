import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/app/app.dart';
import 'package:repforge/core/clock.dart';
import 'package:repforge/features/home/presentation/home_screen.dart';
import 'package:repforge/features/library/data/providers.dart';
import 'package:repforge/features/notifications/domain/notification_log.dart';
import 'package:repforge/features/notifications/presentation/bell_button.dart';
import 'package:repforge/features/notifications/presentation/centre_screen.dart';
import 'package:repforge/features/notifications/presentation/notifications_settings_screen.dart';

import '../../../helpers/app_overrides.dart';
import '../../library/library_fakes.dart';
import '../fake_notifier.dart';
import '../notification_fakes.dart';

final now = DateTime(2026, 11, 24, 8);

CentreEntry entry(
  String key,
  NotificationType type,
  DateTime at, {
  String title = 'Title',
  String target = '/home',
  bool read = false,
}) => CentreEntry(
  key: key,
  type: type,
  at: at.toUtc(),
  title: title,
  body: 'Body',
  target: target,
  read: read,
);

late FakeNotificationLog log;

Future<void> pumpHome(
  WidgetTester tester, {
  List<CentreEntry> entries = const [],
  FakeNotifier? alarm,
  double textScale = 1,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(390, 844);
  addTearDown(tester.view.reset);
  log = FakeNotificationLog(entries);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...signedInOverrides(notificationLog: log, reminder: alarm),
        exerciseCatalogProvider.overrideWith((ref) async => LibraryCatalog()),
        clockProvider.overrideWithValue(() => now),
      ],
      child: MediaQuery.withClampedTextScaling(
        minScaleFactor: textScale,
        maxScaleFactor: textScale,
        child: const RepForgeApp(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> openCentre(WidgetTester tester) async {
  await tester.tap(find.byKey(BellButton.bellKey));
  await tester.pumpAndSettle();
}

void main() {
  final entries = [
    entry(
      'reminder:2026-11-23',
      NotificationType.reminder,
      DateTime(2026, 11, 23, 18),
      title: 'Push day today',
      read: true,
    ),
    entry(
      'weekly:2026-11-23',
      NotificationType.weekly,
      DateTime(2026, 11, 23, 8),
      title: 'Your week',
      target: '/progress',
    ),
    entry(
      'streak:2026-11-22',
      NotificationType.streak,
      DateTime(2026, 11, 22, 19),
      title: 'Pull day not done yet',
    ),
    // Not yet due.
    entry(
      'streak:2026-11-24',
      NotificationType.streak,
      DateTime(2026, 11, 24, 19),
      title: 'Later',
    ),
    // Older than 30 days.
    entry(
      'reminder:2026-10-01',
      NotificationType.reminder,
      DateTime(2026, 10, 1, 18),
      title: 'Old',
    ),
  ];

  group('NTF-01 centre', () {
    testWidgets('AC7 the bell shows the unread count in its label', (
      tester,
    ) async {
      await pumpHome(tester, entries: entries);
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byTooltip('Notifications, 2 new'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('AC7 newest first, last 30 days, due ones only', (
      tester,
    ) async {
      await pumpHome(tester, entries: entries);
      await openCentre(tester);
      expect(find.byType(CentreScreen), findsOneWidget);
      final titles = [
        for (final t in tester.widgetList<ListTile>(find.byType(ListTile)))
          (t.title! as Text).data,
      ];
      expect(titles, ['Push day today', 'Your week', 'Pull day not done yet']);
      expect(find.text('Later'), findsNothing);
      expect(find.text('Old'), findsNothing);
    });

    testWidgets('AC7 unread marked "New"; opening marks them read', (
      tester,
    ) async {
      await pumpHome(tester, entries: entries);
      await openCentre(tester);
      expect(find.text('New'), findsNWidgets(2));
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('centre.reminder:2026-11-23')),
          matching: find.text('New'),
        ),
        findsNothing,
      );
      expect(log.marked, 1);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byTooltip('Notifications'), findsOneWidget);
      expect(find.text('2'), findsNothing);
    });

    testWidgets('AC7 tapping an entry opens what it is about', (tester) async {
      await pumpHome(tester, entries: entries);
      await openCentre(tester);
      await tester.tap(find.text('Push day today'));
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('AC7 empty says what will show here', (tester) async {
      await pumpHome(tester);
      await openCentre(tester);
      expect(
        find.text(
          'Nothing yet. Reminders, streak nudges and weekly reports will '
          'show here.',
        ),
        findsOneWidget,
      );
      expect(log.marked, 0);
    });

    testWidgets('AC8 blocked: says so, still lists, opens settings', (
      tester,
    ) async {
      final alarm = FakeNotifier(enabled: false);
      await pumpHome(tester, entries: entries, alarm: alarm);
      await openCentre(tester);
      expect(find.byType(BlockedNotice), findsOneWidget);
      expect(find.text('Your week'), findsOneWidget);
      await tester.tap(find.byKey(NotificationsSettingsScreen.openSettingsKey));
      expect(alarm.settingsOpened, 1);
    });

    testWidgets('AC6 the gear opens notification settings', (tester) async {
      await pumpHome(tester);
      await openCentre(tester);
      await tester.tap(find.byKey(CentreScreen.settingsKey));
      await tester.pumpAndSettle();
      expect(find.byType(NotificationsSettingsScreen), findsOneWidget);
    });

    testWidgets('NFR-06 fits at 200 % text', (tester) async {
      await pumpHome(tester, entries: entries, textScale: 2);
      expect(
        tester.getSize(find.byKey(BellButton.bellKey)).height,
        greaterThanOrEqualTo(48),
      );
      await openCentre(tester);
      expect(tester.takeException(), isNull);
    });
  });
}
