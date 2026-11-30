import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/features/notifications/domain/centre_groups.dart';
import 'package:repforge/features/notifications/domain/notification_log.dart';

final today = DateTime.utc(2026, 11, 24);

CentreEntry entry(String key, DateTime at) => CentreEntry(
  key: key,
  type: NotificationType.streak,
  at: at,
  title: key,
  body: '',
  target: '/home',
  read: true,
);

void main() {
  group('UI-03 centre groups', () {
    for (final (at, group) in [
      (DateTime(2026, 11, 24, 0, 0), CentreGroup.today),
      (DateTime(2026, 11, 24, 23, 59), CentreGroup.today),
      (DateTime(2026, 11, 25, 9), CentreGroup.today),
      (DateTime(2026, 11, 23, 23, 59), CentreGroup.thisWeek),
      (DateTime(2026, 11, 18, 0, 0), CentreGroup.thisWeek),
      (DateTime(2026, 11, 17, 23, 59), CentreGroup.earlier),
    ]) {
      test('AC4 $at is ${group.name}, by the local date', () {
        expect(centreGroup(at, today), group);
        expect(centreGroup(at.toUtc(), today), group);
      });
    }

    test('AC4 keeps order; leaves out empty groups', () {
      final groups = groupEntries([
        entry('a', DateTime(2026, 11, 24, 9)),
        entry('b', DateTime(2026, 11, 24, 8)),
        entry('c', DateTime(2026, 11, 1)),
      ], today);
      expect(groups.map((g) => (g.$1, g.$2.map((e) => e.key).join())), [
        (CentreGroup.today, 'ab'),
        (CentreGroup.earlier, 'c'),
      ]);
      expect(groupEntries(const [], today), isEmpty);
    });
  });
}
