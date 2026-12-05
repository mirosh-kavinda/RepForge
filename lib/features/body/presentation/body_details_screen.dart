import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/rf_scales.dart';
import '../../../app/theme/rf_tokens.dart';
import '../../../app/theme/rf_typography.dart';
import '../../../app/widgets/rf_button.dart';
import '../../../app/widgets/rf_segmented.dart';
import '../../../core/clock.dart';
import '../../../core/metrics/body.dart';
import '../../../core/metrics/display.dart';
import '../../../core/metrics/estimate.dart';
import '../../../core/metrics/units.dart';
import '../../auth/presentation/auth_messages.dart';
import '../../onboarding/data/providers.dart';
import '../data/providers.dart';
import '../domain/body_snapshot.dart';

enum _SexChoice { male, female, preferNot }

String _fmt(double v) =>
    v == v.roundToDouble() ? '${v.round()}' : '${displayOneDecimal(v)}';

double? _number(String text) {
  final t = text.trim().replaceAll(',', '.');
  return t.isEmpty ? null : double.tryParse(t);
}

// BOD-03 AC1: "Male · 1990 · 178 cm", or null when nothing is set.
String? bodyDetailsSummary(
  AppLocalizations l10n,
  BodyProfile p,
  UnitSystem units,
) {
  final cm = p.heightCm;
  final parts = [
    ?switch (p.sex) {
      Sex.male => l10n.sexMale,
      Sex.female => l10n.sexFemale,
      null => null,
    },
    ?p.birthYear?.toString(),
    ?(cm == null
        ? null
        : units == UnitSystem.metric
        ? l10n.bodyCm(_fmt(cm))
        : switch (cmToIn(cm).round()) {
            // Rounded before the split, so 182.8 cm is 6 ft 0 in, not 5 ft 12.
            final total => l10n.profileFtIn(
              total ~/ inchesPerFoot,
              total % inchesPerFoot,
            ),
          }),
  ];
  return parts.isEmpty ? null : parts.join(' · ');
}

// BOD-03: sex, birth year and height after onboarding (screen 23).
class BodyDetailsScreen extends ConsumerWidget {
  const BodyDetailsScreen({super.key});

  static const birthYearKey = ValueKey('bodyDetails.birthYear');
  static const heightKey = ValueKey('bodyDetails.height');
  static const heightInchesKey = ValueKey('bodyDetails.heightInches');
  static const saveKey = ValueKey('bodyDetails.save');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(bodyProfileProvider).value;
    final units = ref.watch(unitSystemProvider).value;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.onbAboutTitle)),
      body: profile == null || units == null
          ? const SizedBox.shrink()
          // Re-keyed so a unit change shows the height in the new units.
          : _Form(key: ValueKey(units), profile: profile, units: units),
    );
  }
}

class _Form extends ConsumerStatefulWidget {
  const _Form({required this.profile, required this.units, super.key});

  final BodyProfile profile;
  final UnitSystem units;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  late _SexChoice? _sex = switch (widget.profile.sex) {
    Sex.male => _SexChoice.male,
    Sex.female => _SexChoice.female,
    null => null,
  };
  late final _birthYear = TextEditingController(
    text: widget.profile.birthYear?.toString() ?? '',
  );
  late final TextEditingController _height;
  late final TextEditingController _inches;
  late final String _heightShown;
  late final String _inchesShown;
  var _badBirthYear = false;
  var _badHeight = false;
  var _saving = false;

  bool get _imperial => widget.units == UnitSystem.imperial;

  @override
  void initState() {
    super.initState();
    final cm = widget.profile.heightCm;
    if (cm == null) {
      _heightShown = '';
      _inchesShown = '';
    } else if (_imperial) {
      // To 0.1 in before the split, so the inches never show as 12.
      final tenths = (cmToIn(cm) * 10).round();
      final feet = tenths ~/ (inchesPerFoot * 10);
      _heightShown = '$feet';
      _inchesShown = _fmt((tenths - feet * inchesPerFoot * 10) / 10);
    } else {
      _heightShown = _fmt(cm);
      _inchesShown = '';
    }
    _height = TextEditingController(text: _heightShown);
    _inches = TextEditingController(text: _inchesShown);
  }

  @override
  void dispose() {
    _birthYear.dispose();
    _height.dispose();
    _inches.dispose();
    super.dispose();
  }

  // Null with ok: blank. Not ok: unreadable or out of range (AC2).
  ({bool ok, double? cm}) _readHeight() {
    // Untouched fields keep the exact saved height, not its rounded text.
    if (_height.text == _heightShown && _inches.text == _inchesShown) {
      return (ok: true, cm: widget.profile.heightCm);
    }
    final main = _number(_height.text);
    final inches = _number(_inches.text);
    if ((_height.text.trim().isNotEmpty && main == null) ||
        (_inches.text.trim().isNotEmpty && inches == null)) {
      return (ok: false, cm: null);
    }
    double? cm;
    if (!_imperial) {
      cm = main;
    } else if (main != null || inches != null) {
      if (main != null && main != main.roundToDouble()) {
        return (ok: false, cm: null);
      }
      if (inches != null && (inches < 0 || inches >= 12)) {
        return (ok: false, cm: null);
      }
      cm = feetInchesToCm((main ?? 0).floor(), inches ?? 0);
    }
    if (cm != null && !Measure.heightCm.accepts(cm)) {
      return (ok: false, cm: null);
    }
    return (ok: true, cm: cm);
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final today = ref.read(clockProvider)();
    final yearText = _birthYear.text.trim();
    final year = yearText.isEmpty ? null : int.tryParse(yearText);
    final badYear =
        (yearText.isNotEmpty && year == null) ||
        (year != null &&
            !Measure.age.accepts(ageFromBirthYear(year, today).toDouble()));
    final height = _readHeight();
    setState(() {
      _badBirthYear = badYear;
      _badHeight = !height.ok;
    });
    if (badYear || !height.ok) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(bodyRepositoryProvider)
          .saveDetails(
            sex: switch (_sex) {
              _SexChoice.male => Sex.male,
              _SexChoice.female => Sex.female,
              _SexChoice.preferNot || null => null,
            },
            birthYear: year,
            heightCm: height.cm,
          );
      navigator.pop();
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(l10n.settingsSaveFailed)));
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);

    Widget field({
      required Key key,
      required TextEditingController controller,
      required String label,
      String? error,
      bool decimal = true,
    }) => TextField(
      key: key,
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: decimal),
      inputFormatters: [
        FilteringTextInputFormatter.allow(
          RegExp(decimal ? '[0-9.,]' : '[0-9]'),
        ),
      ],
      decoration: InputDecoration(
        labelText: label,
        errorText: error,
        errorMaxLines: 3,
      ),
    );

    final height = _imperial
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: field(
                  key: BodyDetailsScreen.heightKey,
                  controller: _height,
                  label: l10n.onbHeightFt,
                  decimal: false,
                ),
              ),
              const SizedBox(width: RfSpace.s12),
              Expanded(
                child: field(
                  key: BodyDetailsScreen.heightInchesKey,
                  controller: _inches,
                  label: l10n.onbHeightIn,
                ),
              ),
            ],
          )
        : field(
            key: BodyDetailsScreen.heightKey,
            controller: _height,
            label: l10n.onbHeightCm,
          );

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          RfSpace.s20,
          0,
          RfSpace.s20,
          RfSpace.s24,
        ),
        children: [
          Text(
            l10n.onbAboutHint,
            style: t.body.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: RfSpace.s16),
          RfSegmented<_SexChoice>(
            label: l10n.onbSexLabel,
            options: {
              _SexChoice.male: l10n.sexMale,
              _SexChoice.female: l10n.sexFemale,
              _SexChoice.preferNot: l10n.sexPreferNot,
            },
            selected: _sex,
            onChanged: (s) => setState(() => _sex = s),
          ),
          const SizedBox(height: RfSpace.s16),
          field(
            key: BodyDetailsScreen.birthYearKey,
            controller: _birthYear,
            label: l10n.onbBirthYear,
            decimal: false,
            error: _badBirthYear ? l10n.onbBirthYearError : null,
          ),
          const SizedBox(height: RfSpace.s16),
          height,
          if (_badHeight) AuthMessage(l10n.onbHeightError),
          const SizedBox(height: RfSpace.s24),
          RfButton(
            key: BodyDetailsScreen.saveKey,
            label: l10n.bodySave,
            loading: _saving,
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
    );
  }
}
