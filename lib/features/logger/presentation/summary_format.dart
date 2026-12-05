import 'package:intl/intl.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../core/metrics/units.dart';
import '../domain/summary.dart';

const _minus = '−';

String _two(int n) => n.toString().padLeft(2, '0');

// AC2 amendment: a timed total, "45 s", "2 min 30 s", "1 h 05 min".
String durationText(AppLocalizations l10n, Duration d) {
  final s = d.isNegative ? Duration.zero : d;
  if (s.inHours >= 1) {
    return l10n.summaryHoursMinutes(s.inHours, _two(s.inMinutes % 60));
  }
  if (s.inMinutes < 1) return l10n.loggerSeconds1(s.inSeconds);
  final sec = s.inSeconds % 60;
  return sec == 0
      ? l10n.summaryMinutes('${s.inMinutes}')
      : l10n.summaryMinutesSeconds(s.inMinutes, sec);
}

// The whole minutes a workout's length is shown as; a short one is 1, not 0.
int _shownMinutes(Duration d) {
  if (d <= Duration.zero) return 0;
  final m = (d.inSeconds / 60).round();
  return m == 0 ? 1 : m;
}

// AC2 amendment: a workout's length, "33 min", "1 h 05 min"; rounded once,
// so 59:40 is "1 h 00 min"; no cap (edge: "26 h 05 min").
String workoutLengthText(AppLocalizations l10n, Duration d) {
  final m = _shownMinutes(d);
  if (m < 60) return l10n.summaryMinutes('$m');
  return l10n.summaryHoursMinutes(m ~/ 60, _two(m % 60));
}

String _whole(num v) => NumberFormat.decimalPattern().format(v.round());

double _inUnit(double kg, UnitSystem units) =>
    units == UnitSystem.metric ? kg : kgToLb(kg);

// AC2: "1,250 kg" / "2,756 lb", whole numbers.
String volumeText(AppLocalizations l10n, double kg, UnitSystem units) {
  final v = _whole(_inUnit(kg, units));
  return units == UnitSystem.metric ? l10n.loggerKg(v) : l10n.loggerLb(v);
}

// One change from last time: what is shown, and what is read out (NFR-06).
typedef ChangeText = ({String text, String label});

ChangeText _change(
  AppLocalizations l10n,
  num delta,
  String Function(String) unit,
) {
  final size = _whole(delta.abs());
  if (size == '0') return (text: l10n.summarySame, label: l10n.summarySame);
  final amount = unit(size);
  return delta > 0
      ? (text: '+$amount', label: l10n.summaryUp(amount))
      : (text: '$_minus$amount', label: l10n.summaryDown(amount));
}

// AC5: "+1,250 kg", "−3 min", "same".
ChangeText weightChange(
  AppLocalizations l10n,
  double deltaKg,
  UnitSystem units,
) => _change(
  l10n,
  _inUnit(deltaKg, units),
  units == UnitSystem.metric ? l10n.loggerKg : l10n.loggerLb,
);

// With [now], the change between the two lengths as shown, so "33 min" and
// "31 min" last time never read "+3 min".
ChangeText minutesChange(
  AppLocalizations l10n,
  Duration delta, {
  Duration? now,
}) => _change(
  l10n,
  now == null
      ? delta.inSeconds / 60
      : _shownMinutes(now) - _shownMinutes(now - delta),
  l10n.summaryMinutes,
);

ChangeText setsChange(AppLocalizations l10n, int delta) =>
    _change(l10n, delta, (_) => l10n.summarySetsN(delta.abs()));

// AC5: a previous workout exists but one side has no weighted sets.
ChangeText noCompare(AppLocalizations l10n) =>
    (text: l10n.summaryNone, label: l10n.summaryNoCompare);

// AC3: an exercise's total by its measure.
String amountText(
  AppLocalizations l10n,
  Measure m,
  num amount,
  UnitSystem units,
) => switch (m) {
  Measure.volume => volumeText(l10n, amount.toDouble(), units),
  Measure.reps => l10n.summaryReps(_whole(amount)),
  Measure.time => durationText(l10n, Duration(seconds: amount.round())),
};

ChangeText amountChange(
  AppLocalizations l10n,
  Measure m,
  num delta,
  UnitSystem units,
) => switch (m) {
  Measure.volume => weightChange(l10n, delta.toDouble(), units),
  Measure.reps => _change(l10n, delta, l10n.summaryReps),
  Measure.time => _change(l10n, delta, l10n.summarySeconds),
};
