import 'package:drift/drift.dart';

import '../../../data/local/app_database.dart';
import '../domain/notification_prefs.dart';

// NTF-01 AC6: in app_meta, so they stay on this phone.
class DriftNotificationPrefs implements NotificationPrefsRepository {
  DriftNotificationPrefs(this._db);

  final AppDatabase _db;

  static const _prefix = 'notif.';
  static const _streakOn = '${_prefix}streakOn';
  static const _streakMinutes = '${_prefix}streakMinutes';
  static const _weeklyOn = '${_prefix}weeklyOn';
  static const _restOn = '${_prefix}restOn';
  static const _goalOn = '${_prefix}goalOn';
  static const _quietOn = '${_prefix}quietOn';
  static const _quietStart = '${_prefix}quietStart';
  static const _quietEnd = '${_prefix}quietEnd';

  @override
  Stream<NotificationPrefs> watch() =>
      (_db.select(
        _db.appMeta,
      )..where((m) => m.key.like('$_prefix%'))).watch().map((rows) {
        final m = {for (final r in rows) r.key: r.value};
        const d = NotificationPrefs();
        bool flag(String k, bool or) => m[k] == null ? or : m[k] == 'true';
        int time(String k, int or) => int.tryParse(m[k] ?? '') ?? or;
        return NotificationPrefs(
          streakOn: flag(_streakOn, d.streakOn),
          streakMinutes: time(_streakMinutes, d.streakMinutes),
          weeklyOn: flag(_weeklyOn, d.weeklyOn),
          restOn: flag(_restOn, d.restOn),
          goalOn: flag(_goalOn, d.goalOn),
          quietOn: flag(_quietOn, d.quietOn),
          quietStart: time(_quietStart, d.quietStart),
          quietEnd: time(_quietEnd, d.quietEnd),
        );
      }).distinct();

  @override
  Future<void> save(NotificationPrefs p) => _db.transaction(() async {
    for (final (k, v) in [
      (_streakOn, p.streakOn),
      (_streakMinutes, p.streakMinutes),
      (_weeklyOn, p.weeklyOn),
      (_restOn, p.restOn),
      (_goalOn, p.goalOn),
      (_quietOn, p.quietOn),
      (_quietStart, p.quietStart),
      (_quietEnd, p.quietEnd),
    ]) {
      await _db.writeMeta(k, '$v');
    }
  });
}
