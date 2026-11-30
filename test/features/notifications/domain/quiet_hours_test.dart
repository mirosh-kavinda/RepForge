import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/features/notifications/domain/notification_prefs.dart';
import 'package:repforge/features/notifications/domain/quiet_hours.dart';

DateTime at(int day, int h, [int m = 0]) => DateTime(2026, 11, day, h, m);

void main() {
  const p = NotificationPrefs();

  group('NTF-01 quiet hours', () {
    test('AC4 outside quiet hours a time is kept', () {
      expect(afterQuiet(at(24, 19), p), at(24, 19));
      expect(afterQuiet(at(24, 6), p), at(24, 6));
      expect(afterQuiet(at(24, 21, 59), p), at(24, 21, 59));
    });

    test('AC4 edge spanning midnight: late moves to next morning', () {
      expect(afterQuiet(at(24, 22), p), at(25, 6));
      expect(afterQuiet(at(24, 23, 30), p), at(25, 6));
    });

    test('AC4 edge spanning midnight: early moves to the same morning', () {
      expect(afterQuiet(at(24, 0), p), at(24, 6));
      expect(afterQuiet(at(24, 5, 59), p), at(24, 6));
    });

    test('AC4 a window within one day', () {
      const day = NotificationPrefs(quietStart: 13 * 60, quietEnd: 15 * 60);
      expect(afterQuiet(at(24, 14), day), at(24, 15));
      expect(afterQuiet(at(24, 12, 59), day), at(24, 12, 59));
      expect(afterQuiet(at(24, 15), day), at(24, 15));
    });

    test('edge start = end, or quiet hours off, is no window', () {
      const same = NotificationPrefs(quietStart: 600, quietEnd: 600);
      expect(inQuiet(at(24, 10), same), isFalse);
      const off = NotificationPrefs(quietOn: false);
      expect(afterQuiet(at(24, 23), off), at(24, 23));
    });
  });
}
