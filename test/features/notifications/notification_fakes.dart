import 'dart:async';

import 'package:repforge/features/notifications/domain/notification_log.dart';
import 'package:repforge/features/notifications/domain/notification_prefs.dart';

class FakeNotificationPrefs implements NotificationPrefsRepository {
  FakeNotificationPrefs([this.prefs = const NotificationPrefs()]);

  NotificationPrefs prefs;
  Object? failWith;
  final _changes = StreamController<NotificationPrefs>.broadcast();

  @override
  Stream<NotificationPrefs> watch() async* {
    yield prefs;
    yield* _changes.stream;
  }

  @override
  Future<void> save(NotificationPrefs p) async {
    if (failWith case final e?) throw e;
    prefs = p;
    _changes.add(p);
  }
}

// The log's rules on a list: due once [at] has passed, newest first.
class FakeNotificationLog implements NotificationLog {
  FakeNotificationLog([List<CentreEntry> entries = const []])
    : entries = [...entries];

  List<CentreEntry> entries;
  var marked = 0;
  List<PlannedNotification> synced = const [];
  final _changes = StreamController<void>.broadcast();

  List<CentreEntry> _due(DateTime now) => [
    for (final e in entries)
      if (!e.at.isAfter(now) &&
          !e.at.isBefore(now.subtract(const Duration(days: centreDays))))
        e,
  ]..sort((a, b) => b.at.compareTo(a.at));

  Stream<T> _watch<T>(T Function() read) async* {
    yield read();
    yield* _changes.stream.map((_) => read());
  }

  @override
  Future<void> sync(List<PlannedNotification> planned, DateTime now) async {
    synced = planned;
  }

  @override
  Future<Set<String>> shownKeys(NotificationType type, DateTime now) async => {
    for (final e in entries)
      if (e.type == type && !e.at.isAfter(now)) e.key,
  };

  @override
  Stream<List<CentreEntry>> watchCentre(DateTime now) =>
      _watch(() => _due(now));

  @override
  Stream<int> watchUnread(DateTime now) =>
      _watch(() => _due(now).where((e) => !e.read).length);

  @override
  Future<void> markAllRead(DateTime now) async {
    marked++;
    entries = [
      for (final e in entries)
        e.at.isAfter(now)
            ? e
            : CentreEntry(
                key: e.key,
                type: e.type,
                at: e.at,
                title: e.title,
                body: e.body,
                target: e.target,
                read: true,
              ),
    ];
    _changes.add(null);
  }
}
