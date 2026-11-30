import 'package:flutter/material.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/rf_scales.dart';
import '../../../app/theme/rf_tokens.dart';
import '../../../app/theme/rf_typography.dart';
import '../../../app/widgets/rf_button.dart';
import '../domain/workout_session.dart';

// UI-04 AC2: which exercise this is, and the ones either side.
class ExercisePager extends StatelessWidget {
  const ExercisePager({
    required this.rows,
    required this.index,
    required this.onGo,
    super.key,
  });

  static const nextKey = ValueKey('logger.next');
  static const previousKey = ValueKey('logger.previous');

  final List<SessionExercise> rows;
  final int index;
  final ValueChanged<SessionExercise> onGo;

  @override
  Widget build(BuildContext context) {
    if (rows.length < 2) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: RfSpace.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.loggerPosition(index + 1, rows.length),
            textAlign: TextAlign.center,
            style: t.label.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: RfSpace.s8),
          if (index < rows.length - 1)
            RfButton(
              key: nextKey,
              label: l10n.loggerNext(rows[index + 1].name),
              onPressed: () => onGo(rows[index + 1]),
            ),
          if (index > 0) ...[
            if (index < rows.length - 1) const SizedBox(height: RfSpace.s8),
            RfButton(
              key: previousKey,
              label: l10n.loggerPrevious(rows[index - 1].name),
              variant: RfButtonVariant.ghost,
              size: RfButtonSize.md,
              onPressed: () => onGo(rows[index - 1]),
            ),
          ],
        ],
      ),
    );
  }
}
