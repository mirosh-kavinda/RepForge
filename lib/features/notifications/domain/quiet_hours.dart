import 'notification_prefs.dart';

int _minutes(DateTime t) => t.hour * 60 + t.minute;

// AC4, edges: [at] in local time. A window may span midnight; start = end
// is no window at all.
bool inQuiet(DateTime at, NotificationPrefs p) {
  if (!p.quietOn || p.quietStart == p.quietEnd) return false;
  final m = _minutes(at);
  return p.quietStart < p.quietEnd
      ? m >= p.quietStart && m < p.quietEnd
      : m >= p.quietStart || m < p.quietEnd;
}

// AC4: [at] itself, or the moment its quiet hours end.
DateTime afterQuiet(DateTime at, NotificationPrefs p) {
  if (!inQuiet(at, p)) return at;
  final endToday = DateTime(
    at.year,
    at.month,
    at.day,
    p.quietEnd ~/ 60,
    p.quietEnd % 60,
  );
  return endToday.isAfter(at)
      ? endToday
      : DateTime(
          at.year,
          at.month,
          at.day + 1,
          p.quietEnd ~/ 60,
          p.quietEnd % 60,
        );
}
