import 'package:repforge/features/notifications/domain/notification_log.dart';
import 'package:repforge/features/notifications/domain/notifier.dart';

class FakeNotifier implements Notifier {
  FakeNotifier({this.enabled = true, this.grant = true});

  bool enabled;
  // What the permission prompt answers.
  bool grant;
  var requests = 0;
  var settingsOpened = 0;
  var replaced = 0;
  List<PlannedNotification> scheduled = const [];

  List<PlannedNotification> of(NotificationType type) => [
    for (final p in scheduled)
      if (p.type == type) p,
  ];

  @override
  Future<bool> allowed() async => enabled;

  @override
  Future<bool> request() async {
    requests++;
    enabled = grant;
    return grant;
  }

  @override
  Future<void> replaceAll(List<PlannedNotification> planned) async {
    replaced++;
    scheduled = planned;
  }

  @override
  Future<void> openSettings() async => settingsOpened++;
}
