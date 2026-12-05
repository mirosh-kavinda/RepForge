import 'dart:async';
import 'dart:ui';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../app/l10n/app_locale.dart';
import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/router.dart';
import '../../../core/clock.dart';
import '../../../data/local/database_provider.dart';
import '../../auth/data/providers.dart';
import '../../body/data/providers.dart';
import '../../goals/data/providers.dart';
import '../../goals/domain/goal.dart';
import '../../logger/data/providers.dart';
import '../../progress/data/providers.dart';
import '../../progress/domain/progress_rules.dart';
import '../../schedule/data/providers.dart';
import '../../schedule/domain/cycle.dart';
import '../../settings/data/providers.dart';
import '../../settings/domain/reminder_rules.dart';
import '../../workout/data/providers.dart';
import '../domain/notification_log.dart';
import '../domain/notification_planner.dart';
import '../domain/notification_prefs.dart';
import '../domain/notifier.dart';
import '../domain/week_report.dart';
import 'drift_notification_log.dart';
import 'drift_notification_prefs.dart';
import 'l10n_notification_texts.dart';
import 'local_notifier.dart';

part 'providers.g.dart';

@Riverpod(keepAlive: true)
NotificationPrefsRepository notificationPrefsRepository(Ref ref) =>
    DriftNotificationPrefs(ref.watch(appDatabaseProvider));

// NTF-01 AC6.
@riverpod
Stream<NotificationPrefs> notificationPrefs(Ref ref) =>
    ref.watch(notificationPrefsRepositoryProvider).watch();

@Riverpod(keepAlive: true)
NotificationLog notificationLog(Ref ref) =>
    DriftNotificationLog(ref.watch(appDatabaseProvider));

// AC7: entries become due as time passes; a resume or a new day re-reads.
DateTime _now(Ref ref) {
  ref
    ..watch(resumeTickProvider)
    ..watch(todayProvider);
  return ref.read(clockProvider)();
}

@riverpod
Stream<List<CentreEntry>> centreEntries(Ref ref) =>
    ref.watch(notificationLogProvider).watchCentre(_now(ref));

@riverpod
Stream<int> unreadCount(Ref ref) =>
    ref.watch(notificationLogProvider).watchUnread(_now(ref));

// AC3: the week of [weekOf]. The week in progress counts its training days
// still to come as planned, as the Monday notification will.
Future<DateTime?> _firstDay(Ref ref, String cycleId) async => (await ref.watch(
  dayRecordsProvider(cycleId, DateTime.utc(2000)).future,
)).firstOrNull?.date;

@riverpod
Future<WeekReport> weekSummary(Ref ref, DateTime weekOf) async {
  final start = weekStart(weekOf);
  // A finished workout changes the sets.
  ref.watch(activeSessionProvider);
  final h = ref.watch(statusHistoryProvider);
  if (h case AsyncError(:final error, :final stackTrace)) {
    Error.throwWithStackTrace(error, stackTrace);
  }
  // Stays loading; the history arriving rebuilds this.
  if (!h.hasValue) return Completer<WeekReport>().future;
  final history = h.value!;
  final t = ref.watch(cycleTodayProvider).value;
  final sets = await ref
      .watch(sessionRepositoryProvider)
      .finishedSetsSince(DateTime.utc(start.year, start.month, start.day - 7));
  return weekReport(
    weekOf: start,
    history: history,
    stillPlanned: [
      for (final d in reminderDays(
        active: t?.cycle,
        rolled: t?.today,
        records: t?.records ?? const [],
        today: ref.watch(todayProvider),
      ))
        d.date,
    ],
    sets: sets,
    snapshots: await ref.watch(bodySnapshotsProvider.future),
    rolling: switch (t?.cycle) {
      final c? when c.mode == CycleMode.rolling => (
        training: c.days.where((d) => !d.isRest).length,
        length: c.days.length,
        // Its first record; startDate moves with re-anchoring.
        since: await _firstDay(ref, c.id) ?? ref.watch(todayProvider),
      ),
      _ => null,
    },
  );
}

@Riverpod(keepAlive: true)
Notifier notifier(Ref ref) => LocalNotifier();

// NTF-01 AC1, AC2, AC4–AC6, AC9, SET-01 AC8 and GOL-02 AC6: keeps what is scheduled,
// and the centre's log, in step with the plan, the day records, workouts,
// settings and the clock. Re-runs on any change; replacing is idempotent.
@riverpod
Future<void> notificationScheduler(Ref ref) async {
  ref.watch(resumeTickProvider);
  // Edge: signed out, nothing of that account may fire.
  final user = ref.watch(currentUserProvider);
  if (user.hasValue && user.value == null) {
    try {
      await ref.read(notifierProvider).replaceAll(const []);
    } on Object {
      // Retried on the next change.
    }
    return;
  }
  final reminder = await ref.watch(reminderPrefProvider.future);
  final prefs = await ref.watch(notificationPrefsProvider.future);
  final active = ref.watch(cycleTodayProvider);
  final history = ref.watch(statusHistoryProvider);
  if (!active.hasValue || !history.hasValue) return;
  final t = active.value;
  final today = ref.watch(todayProvider);
  final now = ref.read(clockProvider)();
  try {
    final templates = await ref.watch(templatesProvider.future);
    final weekly = prefs.weeklyOn
        ? await ref.watch(weekSummaryProvider(reportedWeek(now)).future)
        : null;
    final goalAlerts = prefs.goalOn
        ? [
            for (final (g, c) in await ref.watch(
              goalsNewlyDriftingProvider.future,
            ))
              GoalAlert(
                goalId: g.id,
                week: c.week,
                checkedAt: c.createdAt,
                lift: g.type == GoalType.strength
                    ? await ref.watch(
                        goalLiftNameProvider(g.exerciseId!).future,
                      )
                    : null,
              ),
          ]
        : const <GoalAlert>[];
    // A newer run has started: its plan is the one that counts.
    if (!ref.mounted) return;
    final planned = planNotifications(
      now: now,
      today: today,
      reminder: reminder,
      prefs: prefs,
      trainingDays: t == null
          ? const []
          : reminderDays(
              active: t.cycle,
              rolled: t.today,
              records: t.records,
              today: t.date,
            ),
      history: history.value!,
      workoutNames: {for (final w in templates) w.id: w.name},
      weekly: weekly,
      texts: L10nNotificationTexts(
        lookupAppLocalizations(
          resolveAppLocale(PlatformDispatcher.instance.locales, appLocales),
        ),
      ),
      goalAlerts: goalAlerts,
      shown: goalAlerts.isEmpty
          ? const {}
          : await ref
                .read(notificationLogProvider)
                .shownKeys(NotificationType.goal, now),
    );
    await ref.read(notifierProvider).replaceAll(planned);
    await ref.read(notificationLogProvider).sync(planned, now);
  } on Object {
    // Retried on the next change.
  }
}

// SET-01 AC9, NTF-01 AC3: a tap opens its route ("home" from SET-01
// reminders scheduled before NTF-01).
void openFromNotification(String? payload, void Function(String) go) {
  if (payload == 'home') {
    go(Routes.home);
  } else if (payload != null && payload.startsWith('/')) {
    go(payload);
  }
}
