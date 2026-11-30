import 'package:flutter/material.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/rf_scales.dart';
import '../../../app/theme/rf_typography.dart';
import '../../../app/widgets/rf_button.dart';
import '../domain/workout_session.dart';

// LOG-04 AC1: Working / Warm-up / Drop set and To failure, each 48 dp.
class SetKindPicker extends StatelessWidget {
  const SetKindPicker({
    required this.value,
    required this.onChanged,
    super.key,
  });

  final SetMark value;
  final ValueChanged<SetMark> onChanged;

  static ValueKey<String> kindKey(SetKind k) => ValueKey('setKind.${k.name}');
  static const failureKey = ValueKey('setKind.failure');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = RfTextStyles.of(context);
    return RadioGroup<SetKind>(
      groupValue: value.kind,
      onChanged: (k) => onChanged(value.copyWith(kind: k ?? value.kind)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (k, label, hint) in [
            (SetKind.working, l10n.loggerKindWorking, null),
            (SetKind.warmUp, l10n.loggerKindWarmUp, l10n.loggerKindWarmUpHint),
            (SetKind.drop, l10n.loggerKindDrop, l10n.loggerKindDropHint),
          ])
            RadioListTile<SetKind>(
              key: kindKey(k),
              value: k,
              minTileHeight: RfSize.minTarget,
              contentPadding: EdgeInsets.zero,
              title: Text(label, style: t.body),
              subtitle: hint == null ? null : Text(hint, style: t.label),
            ),
          SwitchListTile(
            key: failureKey,
            minTileHeight: RfSize.minTarget,
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.loggerToFailure, style: t.body),
            value: value.toFailure,
            onChanged: (on) => onChanged(value.copyWith(toFailure: on)),
          ),
        ],
      ),
    );
  }
}

// LOG-04 AC1: the type of one set; null when dismissed.
Future<SetMark?> pickSetKind(
  BuildContext context, {
  required String title,
  required SetMark current,
}) {
  var mark = current;
  return showModalBottomSheet<SetMark>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      final t = RfTextStyles.of(context);
      return StatefulBuilder(
        builder: (context, setState) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              RfSpace.s20,
              0,
              RfSpace.s20,
              RfSpace.s20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(header: true, child: Text(title, style: t.heading)),
                const SizedBox(height: RfSpace.s8),
                SetKindPicker(
                  value: mark,
                  onChanged: (m) => setState(() => mark = m),
                ),
                const SizedBox(height: RfSpace.s12),
                RfButton(
                  label: l10n.editorSave,
                  onPressed: () => Navigator.of(context).pop(mark),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
