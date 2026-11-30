import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/router.dart';
import '../../../app/theme/rf_scales.dart';
import '../../../app/theme/rf_tokens.dart';
import '../../../app/theme/rf_typography.dart';
import '../../../app/widgets/rf_button.dart';
import '../../body/data/providers.dart';
import '../../logger/data/providers.dart';
import '../data/deletion_providers.dart';
import '../data/providers.dart';
import '../domain/account_deletion.dart';
import '../domain/auth_user.dart';
import 'account_section.dart';
import 'auth_messages.dart';

// DEL-01: says what goes, then deletes. Reached from Profile, or from Home
// when a deletion was cut short.
class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});

  static const wordKey = ValueKey('delete.word');
  static const passwordKey = ValueKey('delete.password');
  static const deleteKey = ValueKey('delete.delete');
  static const exportKey = ValueKey('delete.export');
  static const signInKey = ValueKey('delete.signIn');
  static const signOutKey = ValueKey('delete.signOut');

  @override
  ConsumerState<DeleteAccountScreen> createState() =>
      _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  final _word = TextEditingController();
  final _password = TextEditingController();
  var _busy = false;
  // The sign-in goes before the phone is wiped; the screen keeps describing
  // the account it was opened for meanwhile.
  AuthUser? _deleting;
  DeletionOutcome? _outcome;

  @override
  void dispose() {
    _word.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete(AuthUser? user) async {
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _deleting = user;
      _outcome = null;
    });
    final outcome = await ref
        .read(accountDeletionProvider)
        .delete(password: _password.text.isEmpty ? null : _password.text);
    // Done: the wipe cleared the sign-in choice, so the router has left.
    if (!mounted) return;
    setState(() {
      _busy = outcome == DeletionOutcome.done;
      _deleting = null;
      _outcome = outcome;
    });
  }

  static String? _message(AppLocalizations l10n, DeletionOutcome? o) =>
      switch (o) {
        null || DeletionOutcome.done || DeletionOutcome.cancelled => null,
        DeletionOutcome.offline => l10n.deleteOffline,
        DeletionOutcome.wrongPassword => l10n.deleteWrongPassword,
        DeletionOutcome.wrongAccount => l10n.deleteWrongAccount,
        DeletionOutcome.notConfirmed => l10n.deleteNotConfirmed,
        DeletionOutcome.needsSignIn => l10n.deleteNeedsSignIn,
        DeletionOutcome.incomplete => l10n.deleteIncomplete,
      };

  @override
  Widget build(BuildContext context) {
    ref.watch(hasProgressPhotosProvider);
    final l10n = AppLocalizations.of(context);
    final c = RfColors.of(context);
    final t = RfTextStyles.of(context);
    final user = _deleting ?? ref.watch(currentUserProvider).value;
    final guest = user?.isGuest ?? false;
    final pending = ref.watch(deletionPendingProvider).value ?? false;
    final workout = ref.watch(activeSessionProvider).value != null;
    final withPassword = !guest && user?.confirmWith == SignInProvider.password;
    final message = _message(l10n, _outcome);
    final title = guest ? l10n.deleteTitleGuest : l10n.deleteTitle;

    Widget text(String s) => Padding(
      padding: const EdgeInsets.only(bottom: RfSpace.s12),
      child: Text(s, style: t.body.copyWith(color: c.textSecondary)),
    );

    Widget gone(String s) => Padding(
      padding: const EdgeInsets.only(bottom: RfSpace.s8),
      child: MergeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.remove, size: RfSpace.s20, color: c.missedInk),
            const SizedBox(width: RfSpace.s8),
            Expanded(
              child: Text(s, style: t.body.copyWith(color: c.textPrimary)),
            ),
          ],
        ),
      ),
    );

    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(title: Text(title)),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(RfSpace.s16),
            children: [
              if (pending && !_busy && _outcome == null)
                AuthMessage(l10n.deleteUnfinished),
              Semantics(
                header: true,
                child: Text(
                  l10n.deleteWhat,
                  style: t.heading.copyWith(color: c.textPrimary),
                ),
              ),
              const SizedBox(height: RfSpace.s12),
              if (!guest) gone(l10n.deleteItemBackup),
              gone(l10n.deleteItemWorkouts),
              gone(l10n.deleteItemBody),
              gone(l10n.deleteItemGoals),
              gone(l10n.deleteItemPhotos),
              if (!guest) gone(l10n.deleteItemSignIn),
              if (workout) gone(l10n.deleteItemActive),
              const SizedBox(height: RfSpace.s8),
              Text(
                l10n.deleteForever,
                style: t.labelStrong.copyWith(color: c.missedInk),
              ),
              const SizedBox(height: RfSpace.s16),
              text(l10n.deleteExportFirst),
              RfButton(
                key: DeleteAccountScreen.exportKey,
                label: l10n.exportTitle,
                variant: RfButtonVariant.secondary,
                onPressed: _busy
                    ? null
                    : () => context.push(Routes.deleteExport),
              ),
              const SizedBox(height: RfSpace.s24),
              TextField(
                key: DeleteAccountScreen.wordKey,
                controller: _word,
                enabled: !_busy,
                autocorrect: false,
                enableSuggestions: false,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: l10n.deleteType(l10n.deleteWord),
                ),
              ),
              if (withPassword) ...[
                const SizedBox(height: RfSpace.s16),
                TextField(
                  key: DeleteAccountScreen.passwordKey,
                  controller: _password,
                  enabled: !_busy,
                  obscureText: true,
                  autofillHints: const [AutofillHints.password],
                  decoration: InputDecoration(labelText: l10n.passwordField),
                ),
              ] else if (!guest && user != null) ...[
                const SizedBox(height: RfSpace.s12),
                text(l10n.deleteConfirmNext),
              ],
              if (message != null) AuthMessage(message),
              const SizedBox(height: RfSpace.s16),
              ListenableBuilder(
                listenable: Listenable.merge([_word, _password]),
                builder: (context, _) {
                  final ready =
                      _word.text.trim() == l10n.deleteWord &&
                      (!withPassword || _password.text.isNotEmpty);
                  return RfButton(
                    key: DeleteAccountScreen.deleteKey,
                    label: guest ? l10n.deleteConfirmGuest : l10n.deleteConfirm,
                    variant: RfButtonVariant.danger,
                    loading: _busy,
                    onPressed: ready ? () => _delete(user) : null,
                  );
                },
              ),
              if (_outcome == DeletionOutcome.needsSignIn) ...[
                const SizedBox(height: RfSpace.s12),
                RfButton(
                  key: DeleteAccountScreen.signInKey,
                  label: l10n.deleteSignIn,
                  variant: RfButtonVariant.secondary,
                  onPressed: () => context.push(Routes.signIn),
                ),
                const SizedBox(height: RfSpace.s12),
                // The account may be gone for good: without a session Profile
                // has no Sign out, and this is the only way on.
                RfButton(
                  key: DeleteAccountScreen.signOutKey,
                  label: l10n.accountSignOut,
                  variant: RfButtonVariant.ghost,
                  onPressed: () => confirmSignOut(context, ref),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
