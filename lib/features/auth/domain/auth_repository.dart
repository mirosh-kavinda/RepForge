import 'auth_failure.dart';
import 'auth_user.dart';

// gone: the server doesn't know the account any more; expired: it no longer
// accepts this session; signedOut: there is none; unknown: no answer.
enum AccountState { exists, gone, expired, signedOut, unknown }

// Every action returns null on success or the failure to show; nothing throws.
abstract interface class AuthRepository {
  Stream<AuthUser?> userChanges();

  AuthUser? get currentUser;

  // Completes once the saved session has been read back (or there is no
  // backend): before that, a null user means "not known yet", not signed out.
  Future<void> get restored;

  // False offline or when this build has no backend (AC9).
  Future<bool> isOnline();

  Future<AuthFailure?> continueAsGuest();

  Future<AuthFailure?> signInWithGoogle();

  Future<AuthFailure?> signInWithApple();

  Future<AuthFailure?> signUpWithEmail(String email, String password);

  Future<AuthFailure?> signInWithEmail(String email, String password);

  Future<AuthFailure?> sendPasswordReset(String email);

  Future<AuthFailure?> resendVerification();

  // Reloads the user so a verification done elsewhere shows up (AC5).
  Future<void> refresh();

  Future<AuthFailure?> completeExistingAccount(
    PendingCredential pending, {
    required bool keepGuestData,
  });

  Future<void> signOut();

  // DEL-01 AC5: the person signs in again with the account's own provider.
  Future<AuthFailure?> reauthenticate({String? password});

  // Asks the server.
  Future<AccountState> accountState();

  // Deletes [uid]'s sign-in; the phone is left as it is.
  Future<AuthFailure?> deleteSignIn(String uid);

  // DEL-01 AC8.
  Future<void> eraseGuest();
}
