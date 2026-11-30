import 'notification_log.dart';

enum CentreGroup { today, thisWeek, earlier }

// UI-03 AC4: [today] is the phone's calendar day as a UTC midnight.
CentreGroup centreGroup(DateTime at, DateTime today) {
  final local = at.toLocal();
  final day = DateTime.utc(local.year, local.month, local.day);
  final ago = today.difference(day).inDays;
  if (ago <= 0) return CentreGroup.today;
  return ago <= 6 ? CentreGroup.thisWeek : CentreGroup.earlier;
}

// Keeps the entries' order; empty groups are left out.
List<(CentreGroup, List<CentreEntry>)> groupEntries(
  List<CentreEntry> entries,
  DateTime today,
) => [
  for (final g in CentreGroup.values)
    if ([
          for (final e in entries)
            if (centreGroup(e.at, today) == g) e,
        ]
        case final list when list.isNotEmpty)
      (g, list),
];
