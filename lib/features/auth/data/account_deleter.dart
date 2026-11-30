import '../../../data/sync/deletion_marker.dart';
import '../../../data/sync/remote_store.dart';
import '../../../data/sync/restore.dart';
import '../domain/account_deletion.dart';
import '../domain/auth_error_codes.dart';
import '../domain/auth_failure.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_user.dart';

typedef BackupSwitch = ({Future<void> Function() stop, void Function() resume});

class AccountDeleter implements AccountDeletion {
  AccountDeleter({
    required AuthRepository auth,
    required RemoteStore remote,
    required DeletionMarker marker,
    required BackupSwitch backup,
  }) : _auth = auth,
       _remote = remote,
       _marker = marker,
       _backup = backup;

  final AuthRepository _auth;
  final RemoteStore _remote;
  final DeletionMarker _marker;
  final BackupSwitch _backup;

  @override
  Stream<String?> watchPending() => _marker.watch().map((m) => m?.uid);

  Future<DeletionOutcome>? _running;

  @override
  Future<DeletionOutcome> delete({String? password}) =>
      _running ??= _delete(password).whenComplete(() => _running = null);

  Future<DeletionOutcome> _delete(String? password) async {
    try {
      final user = _auth.currentUser;
      final pending = await _marker.read();
      if (pending != null && user?.uid != pending.uid) {
        return await _withoutSession(pending, user);
      }
      if (user == null) return DeletionOutcome.needsSignIn;
      if (user.isGuest) {
        await _auth.eraseGuest();
        return DeletionOutcome.done;
      }
      return await _account(user, password, resuming: pending != null);
    } on Object {
      return DeletionOutcome.incomplete;
    }
  }

  // The cloud copy and sign-in are out of reach, so only a deletion that was
  // past both may go on to wipe the phone.
  Future<DeletionOutcome> _withoutSession(
    PendingDeletion pending,
    AuthUser? user,
  ) async {
    if (user != null || pending.stage != DeletionStage.leaving) {
      return DeletionOutcome.needsSignIn;
    }
    if (!await _auth.isOnline()) return DeletionOutcome.offline;
    // Firebase may not have restored the session yet when the app just began.
    if (await _auth.accountState() != AccountState.signedOut) {
      return DeletionOutcome.incomplete;
    }
    await _auth.signOut();
    return DeletionOutcome.done;
  }

  Future<DeletionOutcome> _account(
    AuthUser user,
    String? password, {
    required bool resuming,
  }) async {
    if (!await _auth.isOnline()) return DeletionOutcome.offline;
    // Gone already (a lost reply, or another phone finished it): confirming
    // could never succeed, and there's nothing left to protect.
    if (resuming && await _auth.accountState() == AccountState.gone) {
      await _auth.signOut();
      return DeletionOutcome.done;
    }
    switch (await _auth.reauthenticate(password: password)) {
      case null:
        break;
      case AuthCancelled():
        return DeletionOutcome.cancelled;
      case AuthOffline():
        return DeletionOutcome.offline;
      case AuthWrongPassword():
        return DeletionOutcome.wrongPassword;
      case AuthUnknown(code: userMismatch):
        return DeletionOutcome.wrongAccount;
      case _:
        return DeletionOutcome.notConfirmed;
    }
    // Signed out or switched meanwhile: the marker went with the wipe, and
    // writing it again would hold up whoever signs in next.
    bool still() => _auth.currentUser?.uid == user.uid;
    if (!still()) return DeletionOutcome.needsSignIn;
    await _marker.write(DeletionStage.erasing, user.uid);
    try {
      await _backup.stop();
      await _remote.deleteAll(user.uid, allCollections);
      if (!still()) return DeletionOutcome.incomplete;
      await _marker.write(DeletionStage.leaving, user.uid);
      switch (await _auth.deleteSignIn(user.uid)) {
        case null:
          await _auth.signOut();
          return DeletionOutcome.done;
        case AuthOffline():
          // No answer: it may have gone.
          return DeletionOutcome.incomplete;
        case _:
          if (still()) await _marker.write(DeletionStage.erased, user.uid);
          return DeletionOutcome.incomplete;
      }
    } finally {
      // The marker keeps the backup quiet until it's all done.
      _backup.resume();
    }
  }
}
