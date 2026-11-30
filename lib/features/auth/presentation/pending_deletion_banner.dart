import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/router.dart';
import '../../../app/theme/rf_scales.dart';
import '../../../app/theme/rf_tokens.dart';
import '../../../app/theme/rf_typography.dart';
import '../../../app/widgets/rf_button.dart';
import '../data/deletion_providers.dart';

// DEL-01 edge: a deletion cut short is offered again on the next start.
class PendingDeletionBanner extends ConsumerWidget {
  const PendingDeletionBanner({super.key});

  static const finishKey = ValueKey('delete.finish');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!(ref.watch(deletionPendingProvider).value ?? false)) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    return Semantics(
      container: true,
      child: Container(
        margin: const EdgeInsets.all(RfSpace.s16),
        padding: const EdgeInsets.all(RfSpace.s16),
        decoration: BoxDecoration(
          color: c.missedTint,
          borderRadius: BorderRadius.circular(RfRadius.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.error_outline, color: c.missedOnTint),
                const SizedBox(width: RfSpace.s8),
                Expanded(
                  child: Text(
                    l10n.deleteUnfinished,
                    style: t.body.copyWith(color: c.missedOnTint),
                  ),
                ),
              ],
            ),
            const SizedBox(height: RfSpace.s12),
            RfButton(
              key: finishKey,
              label: l10n.deleteFinish,
              size: RfButtonSize.md,
              variant: RfButtonVariant.danger,
              onPressed: () => context.push(Routes.deleteAccount),
            ),
          ],
        ),
      ),
    );
  }
}
