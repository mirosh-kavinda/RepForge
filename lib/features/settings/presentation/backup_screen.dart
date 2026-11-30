import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/router.dart';
import '../../../app/theme/rf_scales.dart';
import '../../../app/theme/rf_tokens.dart';
import '../../../app/theme/rf_typography.dart';
import '../../../app/widgets/rf_button.dart';
import '../../../core/clock.dart';
import '../../../data/sync/providers.dart';
import '../../../data/sync/remote_store.dart';
import '../../auth/data/deletion_providers.dart';
import '../../auth/data/providers.dart';
import '../../auth/presentation/restore_card.dart';

// SYN-01 AC9: "Backed up 5 min ago" and the like.
String backedUpText(
  AppLocalizations l10n,
  String locale,
  DateTime? at,
  DateTime now,
) {
  if (at == null) return l10n.backupNever;
  final ago = now.difference(at);
  if (ago.inMinutes < 1) return l10n.backupJustNow;
  if (ago.inHours < 1) return l10n.backupMinutes(ago.inMinutes);
  if (ago.inDays < 1) return l10n.backupHours(ago.inHours);
  return l10n.backupOn(DateFormat.yMMMd(locale).format(at));
}

String _reason(AppLocalizations l10n, SyncErrorKind k) => switch (k) {
  SyncErrorKind.offline => l10n.backupOffline,
  SyncErrorKind.signedOut => l10n.backupSignedOut,
  SyncErrorKind.server || SyncErrorKind.rejected => l10n.backupServer,
};

// Screen 24 (AC9, AC10).
class BackupScreen extends ConsumerWidget {
  const BackupScreen({super.key});

  static const nowKey = ValueKey('backup.now');
  static const exportKey = ValueKey('backup.export');
  static const stateKey = ValueKey('backup.state');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    final locale = Localizations.localeOf(context).toString();
    final user = ref.watch(currentUserProvider).value;
    final status = ref.watch(syncStatusProvider).value;
    final restoring = ref.watch(restoreProgressProvider).value;
    final deleting = ref.watch(deletionPendingProvider).value ?? false;
    final can = (user?.canBackUp ?? false) && !deleting;
    final now = ref.read(clockProvider)();

    // UI-03 AC6: the text beside it always says the same in words.
    final error = status?.error;
    final (icon, role) = !can
        ? (Icons.cloud_off_outlined, RfRole.rest)
        : error != null
        ? (Icons.error_outline, RfRole.missed)
        : restoring != null ||
              status == null ||
              status.backedUpAt == null ||
              status.waiting > 0
        ? (Icons.cloud_upload_outlined, RfRole.rest)
        : (Icons.cloud_done_outlined, RfRole.success);

    Widget line(String text, {bool strong = false}) => Padding(
      padding: const EdgeInsets.only(bottom: RfSpace.s8),
      child: Text(
        text,
        style: strong
            ? t.heading.copyWith(color: c.textPrimary)
            : t.body.copyWith(color: c.textSecondary),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.backupTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(RfSpace.s16),
          children: [
            Container(
              key: stateKey,
              padding: const EdgeInsets.all(RfSpace.s16),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(RfRadius.lg),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, color: c.ink(role)),
                  const SizedBox(width: RfSpace.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (deleting)
                          line(l10n.deleteBackupStopped, strong: true)
                        else if (user == null || user.isGuest)
                          line(l10n.backupGuest, strong: true)
                        else if (!can)
                          line(l10n.accountBackupAfterVerify, strong: true)
                        else
                          line(
                            backedUpText(l10n, locale, status?.backedUpAt, now),
                            strong: true,
                          ),
                        // SYN-02 AC3.
                        if (restoring != null)
                          line(
                            l10n.restoringProgress(
                              restoring.done,
                              restoring.total,
                            ),
                          ),
                        if (status != null && status.waiting > 0)
                          line(l10n.backupWaiting(status.waiting))
                        // Never beside "not backed up yet" or "sign in".
                        else if (can &&
                            restoring == null &&
                            status?.backedUpAt != null)
                          line(l10n.backupAllDone)
                        else if (status != null)
                          line(l10n.backupNoneWaiting),
                        if (can && error != null) ...[
                          line(l10n.backupFailed),
                          line(_reason(l10n, error)),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // SYN-02 AC1: still undecided, choose here.
            RestoreCard(onDone: () {}),
            const SizedBox(height: RfSpace.s12),
            line(l10n.backupPhoneFirst),
            const SizedBox(height: RfSpace.s16),
            RfButton(
              key: nowKey,
              label: l10n.backupNow,
              onPressed: can
                  ? () => ref.read(syncSchedulerProvider).backUpNow()
                  : null,
            ),
            const SizedBox(height: RfSpace.s8),
            RfButton(
              key: exportKey,
              label: l10n.exportTitle,
              variant: RfButtonVariant.secondary,
              onPressed: () => context.push(Routes.export),
            ),
          ],
        ),
      ),
    );
  }
}
