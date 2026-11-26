import 'package:drift/drift.dart';

import '../../../data/local/app_database.dart';
import '../domain/notification_log.dart';

class DriftNotificationLog implements NotificationLog {
  DriftNotificationLog(this._db);

  final AppDatabase _db;

  $NotificationEntriesTable get _t => _db.notificationEntries;

  @override
  Future<void> sync(List<PlannedNotification> planned, DateTime now) {
    final at = now.toUtc();
    final keys = {for (final p in planned) p.key};
    return _db.transaction(() async {
      await (_db.delete(_t)..where(
            (e) =>
                (e.at.isBiggerThanValue(at) & e.key.isNotIn(keys)) |
                e.at.isSmallerThanValue(
                  at.subtract(const Duration(days: centreDays)),
                ),
          ))
          .go();
      for (final p in planned) {
        // A reminder already shown keeps the time it was shown at.
        final had = await (_db.select(
          _t,
        )..where((e) => e.key.equals(p.key))).getSingleOrNull();
        if (had != null && !had.at.isAfter(at)) continue;
        await _db
            .into(_t)
            .insertOnConflictUpdate(
              NotificationEntriesCompanion.insert(
                key: p.key,
                type: p.type.name,
                at: p.at.toUtc(),
                title: p.title,
                body: p.body,
                target: p.target,
              ),
            );
      }
    });
  }

  SimpleSelectStatement<$NotificationEntriesTable, NotificationEntryRow> _shown(
    DateTime now,
  ) {
    final at = now.toUtc();
    return _db.select(_t)..where(
      (e) =>
          e.at.isSmallerOrEqualValue(at) &
          e.at.isBiggerOrEqualValue(
            at.subtract(const Duration(days: centreDays)),
          ),
    );
  }

  @override
  Stream<List<CentreEntry>> watchCentre(DateTime now) =>
      (_shown(now)..orderBy([
            (e) => OrderingTerm.desc(e.at),
            (e) => OrderingTerm.desc(e.key),
          ]))
          .watch()
          .map((rows) => [for (final r in rows) ?_entry(r)]);

  @override
  Stream<int> watchUnread(DateTime now) => (_shown(
    now,
  )..where((e) => e.readAt.isNull())).watch().map((rows) => rows.length);

  @override
  Future<void> markAllRead(DateTime now) {
    final at = now.toUtc();
    return (_db.update(_t)
          ..where((e) => e.at.isSmallerOrEqualValue(at) & e.readAt.isNull()))
        .write(NotificationEntriesCompanion(readAt: Value(at)));
  }

  @override
  Future<Set<String>> shownKeys(NotificationType type, DateTime now) async => {
    for (final r
        in await (_db.select(_t)..where(
              (e) =>
                  e.type.equals(type.name) &
                  e.at.isSmallerOrEqualValue(now.toUtc()),
            ))
            .get())
      r.key,
  };

  static CentreEntry? _entry(NotificationEntryRow r) {
    final type = NotificationType.values.asNameMap()[r.type];
    if (type == null) return null;
    return CentreEntry(
      key: r.key,
      type: type,
      at: r.at,
      title: r.title,
      body: r.body,
      target: r.target,
      read: r.readAt != null,
    );
  }
}
