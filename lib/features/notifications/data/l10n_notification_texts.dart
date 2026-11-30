import '../../../app/l10n/generated/app_localizations.dart';
import '../domain/notification_planner.dart';

class L10nNotificationTexts implements NotificationTexts {
  const L10nNotificationTexts(this._l10n);

  final AppLocalizations _l10n;

  @override
  String reminderTitle(String? workout) =>
      _l10n.reminderTitle(workout ?? _l10n.reminderWorkout);

  @override
  String reminderBody() => _l10n.reminderBody;

  @override
  String streakTitle(String? workout) =>
      _l10n.notifStreakTitle(workout ?? _l10n.reminderWorkout);

  @override
  String streakBody(int streak) => _l10n.notifStreakBody(streak);

  @override
  String weeklyTitle() => _l10n.notifWeeklyTitle;

  @override
  String weeklyBody(int done, int planned, int prs) =>
      _l10n.notifWeeklyBody(done, planned, prs);

  @override
  String goalTitle(String? lift) => lift == null
      ? _l10n.notifGoalWeightTitle
      : _l10n.notifGoalLiftTitle(lift);

  @override
  String goalBody() => _l10n.notifGoalBody;
}
