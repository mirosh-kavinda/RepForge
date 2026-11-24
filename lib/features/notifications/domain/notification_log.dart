// The kinds that go through the planner; the rest timer (LOG-03) doesn't.
enum NotificationType { reminder, streak, weekly }

// One notification still to come. [day] is the local date it is about, so
// a quiet-hours delay keeps its identity.
class PlannedNotification {
  const PlannedNotification({
    required this.type,
    required this.day,
    required this.at,
    required this.title,
    required this.body,
    required this.target,
  });

  final NotificationType type;
  final DateTime day;
  final DateTime at;
  final String title;
  final String body;
  // The route a tap opens.
  final String target;

  String get key =>
      '${type.name}:${day.year}-${_two(day.month)}-${_two(day.day)}';

  static String _two(int n) => n.toString().padLeft(2, '0');

  @override
  bool operator ==(Object other) =>
      other is PlannedNotification &&
      other.type == type &&
      other.day == day &&
      other.at == at &&
      other.title == title &&
      other.body == body &&
      other.target == target;

  @override
  int get hashCode => Object.hash(type, day, at, title, body, target);

  @override
  String toString() => 'PlannedNotification($key, $at, $title)';
}

class CentreEntry {
  const CentreEntry({
    required this.key,
    required this.type,
    required this.at,
    required this.title,
    required this.body,
    required this.target,
    required this.read,
  });

  final String key;
  final NotificationType type;
  final DateTime at;
  final String title;
  final String body;
  final String target;
  final bool read;
}

const centreDays = 30;

// AC7, AC8: what the planner scheduled; an entry shows in the centre once
// its time has passed, delivered or not (the phone can't tell us).
abstract interface class NotificationLog {
  // Replaces the entries still to come with [planned]; past entries stay.
  // Drops entries older than [centreDays].
  Future<void> sync(List<PlannedNotification> planned, DateTime now);

  // Newest first, the last [centreDays] days up to [now].
  Stream<List<CentreEntry>> watchCentre(DateTime now);

  Stream<int> watchUnread(DateTime now);

  Future<void> markAllRead(DateTime now);
}
