// NTF-01 AC6: on the phone only. Times are minutes after local midnight.
class NotificationPrefs {
  const NotificationPrefs({
    this.streakOn = true,
    this.streakMinutes = 19 * 60,
    this.weeklyOn = true,
    this.restOn = true,
    this.quietOn = true,
    this.quietStart = 22 * 60,
    this.quietEnd = 6 * 60,
  });

  final bool streakOn;
  final int streakMinutes;
  final bool weeklyOn;
  final bool restOn;
  final bool quietOn;
  final int quietStart;
  final int quietEnd;

  NotificationPrefs copyWith({
    bool? streakOn,
    int? streakMinutes,
    bool? weeklyOn,
    bool? restOn,
    bool? quietOn,
    int? quietStart,
    int? quietEnd,
  }) => NotificationPrefs(
    streakOn: streakOn ?? this.streakOn,
    streakMinutes: streakMinutes ?? this.streakMinutes,
    weeklyOn: weeklyOn ?? this.weeklyOn,
    restOn: restOn ?? this.restOn,
    quietOn: quietOn ?? this.quietOn,
    quietStart: quietStart ?? this.quietStart,
    quietEnd: quietEnd ?? this.quietEnd,
  );

  @override
  bool operator ==(Object other) =>
      other is NotificationPrefs &&
      other.streakOn == streakOn &&
      other.streakMinutes == streakMinutes &&
      other.weeklyOn == weeklyOn &&
      other.restOn == restOn &&
      other.quietOn == quietOn &&
      other.quietStart == quietStart &&
      other.quietEnd == quietEnd;

  @override
  int get hashCode => Object.hash(
    streakOn,
    streakMinutes,
    weeklyOn,
    restOn,
    quietOn,
    quietStart,
    quietEnd,
  );
}

abstract interface class NotificationPrefsRepository {
  Stream<NotificationPrefs> watch();

  Future<void> save(NotificationPrefs prefs);
}
