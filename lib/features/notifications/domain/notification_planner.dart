import '../../../core/metrics/adherence.dart' as m;
import '../../progress/domain/adherence_rules.dart';
import '../../settings/domain/reminder_rules.dart';
import '../../settings/domain/settings.dart';
import 'notification_log.dart';
import 'notification_prefs.dart';
import 'quiet_hours.dart';
import 'week_report.dart';

// Where a tap goes (the app's routes; checked against the router in tests).
const homeTarget = '/home';
const goalsTarget = '/progress/goals';

String reportTarget(DateTime monday) =>
    '/report/${monday.year}-${_two(monday.month)}-${_two(monday.day)}';

String _two(int n) => n.toString().padLeft(2, '0');

const weeklyAtMinutes = 8 * 60;
const maxNudgesPerDay = 2;

// The words; the app fills them from its translations.
abstract interface class NotificationTexts {
  String reminderTitle(String? workout);
  String reminderBody();
  String streakTitle(String? workout);
  String streakBody(int streak);
  String weeklyTitle();
  String weeklyBody(int done, int planned, int prs);
  // GOL-02 AC6, NFR-04: no values; [lift] is null for body weight.
  String goalTitle(String? lift);
  String goalBody();
}

// GOL-02 AC6: a goal that became drifting at its check-in for [week]
// (Monday), recorded at [checkedAt].
class GoalAlert {
  const GoalAlert({
    required this.goalId,
    required this.week,
    required this.checkedAt,
    this.lift,
  });

  final String goalId;
  final DateTime week;
  final DateTime checkedAt;
  final String? lift;
}

// Just after the check-in that found it, or just after now if planning ran
// late, so it is always still ahead when scheduled.
const goalAlertDelay = Duration(minutes: 1);

DateTime _at(DateTime day, int minutes) =>
    DateTime(day.year, day.month, day.day, minutes ~/ 60, minutes % 60);

bool _sameDay(DateTime local, DateTime day) =>
    local.year == day.year && local.month == day.month && local.day == day.day;

// AC2: the next Monday 08:00 strictly after [now] (local).
DateTime nextReportAt(DateTime now) {
  final back = (now.weekday - DateTime.monday) % 7;
  final monday = _at(DateTime(now.year, now.month, now.day - back), 0);
  final at = _at(monday, weeklyAtMinutes);
  return at.isAfter(now)
      ? at
      : _at(monday.add(const Duration(days: 7)), weeklyAtMinutes);
}

// The week the next report sums up: the Monday before [nextReportAt].
DateTime reportedWeek(DateTime now) {
  final at = nextReportAt(now);
  return DateTime.utc(at.year, at.month, at.day - 7);
}

// AC1: today's streak plus the rest days before the next open training day
// (they extend it); null when no nudge is due.
int? projectedStreak({
  required List<DatedStatus> history,
  required DateTime today,
  required DateTime nextOpen,
}) {
  final now = m.cycleStreak([for (final x in history) x.status]);
  final between = nextOpen.difference(today).inDays - 1;
  final streak = now + (between > 0 ? between : 0);
  return streak >= 1 ? streak : null;
}

// NTF-01 AC1, AC2, AC4, AC5 and SET-01 AC8: every notification to come,
// oldest first. [trainingDays] are the open planned workout days from today
// ([reminderDays]); [weekly] is the report for [reportedWeek].
List<PlannedNotification> planNotifications({
  required DateTime now,
  required DateTime today,
  required ReminderPref reminder,
  required NotificationPrefs prefs,
  required List<ReminderDay> trainingDays,
  required List<DatedStatus> history,
  required Map<String, String> workoutNames,
  required WeekReport? weekly,
  required NotificationTexts texts,
  List<GoalAlert> goalAlerts = const [],
  Set<String> shown = const {},
}) {
  final out = <PlannedNotification>[];

  // A nudge is about its own day: moved past it by quiet hours, it's gone.
  void nudge(
    NotificationType type,
    DateTime day,
    DateTime at,
    String title,
    String body,
  ) {
    final when = afterQuiet(at, prefs);
    if (!when.isAfter(now) || !_sameDay(when, day)) return;
    out.add(
      PlannedNotification(
        type: type,
        day: day,
        at: when,
        title: title,
        body: body,
        target: homeTarget,
      ),
    );
  }

  if (reminder.on) {
    for (final d in trainingDays) {
      nudge(
        NotificationType.reminder,
        d.date,
        _at(d.date, reminder.minutes),
        texts.reminderTitle(workoutNames[d.workoutId]),
        texts.reminderBody(),
      );
    }
  }

  if (prefs.streakOn && trainingDays.isNotEmpty) {
    final next = trainingDays.first;
    final streak = projectedStreak(
      history: history,
      today: today,
      nextOpen: next.date,
    );
    if (streak != null) {
      nudge(
        NotificationType.streak,
        next.date,
        _at(next.date, prefs.streakMinutes),
        texts.streakTitle(workoutNames[next.workoutId]),
        texts.streakBody(streak),
      );
    }
  }

  // AC5: the reminder first, then the nudge; the rest of a day is dropped.
  final perDay = <DateTime, int>{};
  out
    ..sort((a, b) {
      final byDay = a.day.compareTo(b.day);
      return byDay != 0 ? byDay : a.type.index.compareTo(b.type.index);
    })
    ..retainWhere((p) {
      final n = perDay[p.day] = (perDay[p.day] ?? 0) + 1;
      return n <= maxNudgesPerDay;
    });

  if (prefs.weeklyOn && weekly != null && !weekly.isEmpty) {
    final at = afterQuiet(nextReportAt(now), prefs);
    final monday = DateTime.utc(
      weekly.start.year,
      weekly.start.month,
      weekly.start.day + 7,
    );
    out.add(
      PlannedNotification(
        type: NotificationType.weekly,
        day: monday,
        at: at,
        title: texts.weeklyTitle(),
        body: texts.weeklyBody(weekly.done, weekly.planned, weekly.prs),
        target: reportTarget(weekly.start),
      ),
    );
  }

  // GOL-02 AC6: one per goal per week (the key), outside the daily cap.
  // [shown] are the log's keys whose time has passed: those are done.
  if (prefs.goalOn) {
    for (final g in goalAlerts) {
      final alert = PlannedNotification(
        type: NotificationType.goal,
        day: g.week,
        at: afterQuiet(
          (g.checkedAt.isAfter(now) ? g.checkedAt : now).add(goalAlertDelay),
          prefs,
        ),
        title: texts.goalTitle(g.lift),
        body: texts.goalBody(),
        target: goalsTarget,
        subject: g.goalId,
      );
      if (!shown.contains(alert.key)) out.add(alert);
    }
  }

  return out..sort((a, b) => a.at.compareTo(b.at));
}
