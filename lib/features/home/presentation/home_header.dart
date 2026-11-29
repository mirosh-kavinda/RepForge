import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/rf_scales.dart';
import '../../../app/theme/rf_tokens.dart';
import '../../../app/theme/rf_typography.dart';
import '../../../core/clock.dart';
import '../../notifications/presentation/bell_button.dart';

// UI-01 AC3.
class HomeHeader extends ConsumerWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    final locale = Localizations.localeOf(context).toString();
    final date = DateFormat.MMMMEEEEd(locale).format(ref.watch(todayProvider));
    final greeting = switch (ref.watch(hourOfDayProvider)) {
      >= 5 && < 12 => l10n.homeMorning,
      >= 12 && < 17 => l10n.homeAfternoon,
      _ => l10n.homeEvening,
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        RfSpace.s20,
        RfSpace.s16,
        RfSpace.s12,
        0,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(date, style: t.label.copyWith(color: c.textMuted)),
                Semantics(header: true, child: Text(greeting, style: t.title)),
              ],
            ),
          ),
          const BellButton(),
        ],
      ),
    );
  }
}
