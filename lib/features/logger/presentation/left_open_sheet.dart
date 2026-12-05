import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/rf_scales.dart';
import '../../../app/theme/rf_tokens.dart';
import '../../../app/theme/rf_typography.dart';
import '../../../app/widgets/rf_button.dart';
import '../domain/workout_session.dart';

enum LeftOpenChoice { finish, discard, keepGoing }

String openSince(BuildContext context, DateTime at) {
  final locale = Localizations.localeOf(context).toString();
  return DateFormat.MMMEd(locale).add_jm().format(at.toLocal());
}

// LOG-07 AC2–AC5: null when dismissed, which keeps going.
Future<LeftOpenChoice?> askLeftOpen(BuildContext context, WorkoutSession s) {
  return showModalBottomSheet<LeftOpenChoice>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      final t = RfTextStyles.of(context);
      final c = RfColors.of(context);
      final locale = Localizations.localeOf(context).toString();
      final last = s.sets.isEmpty ? null : s.lastSetAt;
      final lastTime = last == null
          ? null
          : DateFormat.jm(locale).format(last.toLocal());
      void pick(LeftOpenChoice x) => Navigator.of(context).pop(x);
      return SafeArea(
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
              Semantics(
                header: true,
                child: Text(l10n.loggerLeftOpenTitle, style: t.heading),
              ),
              const SizedBox(height: RfSpace.s8),
              Text(
                l10n.loggerLeftOpenStarted(openSince(context, s.startedAt)),
                style: t.body.copyWith(color: c.textSecondary),
              ),
              if (lastTime != null)
                Text(
                  l10n.loggerLeftOpenLastSet(lastTime),
                  style: t.body.copyWith(color: c.textSecondary),
                ),
              const SizedBox(height: RfSpace.s16),
              if (lastTime != null)
                RfButton(
                  label: l10n.loggerLeftOpenFinishAt(lastTime),
                  onPressed: () => pick(LeftOpenChoice.finish),
                )
              else
                RfButton(
                  label: l10n.loggerLeftOpenDiscard,
                  variant: RfButtonVariant.danger,
                  onPressed: () => pick(LeftOpenChoice.discard),
                ),
              const SizedBox(height: RfSpace.s8),
              RfButton(
                label: l10n.loggerKeepGoing,
                variant: RfButtonVariant.secondary,
                onPressed: () => pick(LeftOpenChoice.keepGoing),
              ),
            ],
          ),
        ),
      );
    },
  );
}
