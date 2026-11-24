import 'notification_log.dart';

// NTF-01 (and SET-01 AC8–AC10): the phone's scheduled notifications.
abstract interface class Notifier {
  Future<bool> allowed();

  // Asks once; returns whether alerts are allowed.
  Future<bool> request();

  // Replaces everything scheduled with [planned] (none cancels all).
  Future<void> replaceAll(List<PlannedNotification> planned);

  Future<void> openSettings();
}
