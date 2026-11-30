enum DeletionOutcome {
  done,
  // Nothing was deleted by this attempt.
  cancelled,
  offline,
  wrongPassword,
  wrongAccount,
  notConfirmed,
  needsSignIn,
  // Part way; trying again finishes the rest.
  incomplete,
}

abstract interface class AccountDeletion {
  // The account's uid from the first delete until everything is gone.
  Stream<String?> watchPending();

  // [password] confirms an email account; the others confirm with their
  // provider. Guests are erased from this phone only.
  Future<DeletionOutcome> delete({String? password});
}
