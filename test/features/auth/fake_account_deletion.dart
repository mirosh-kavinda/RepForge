import 'dart:async';

import 'package:repforge/features/auth/domain/account_deletion.dart';

class FakeAccountDeletion implements AccountDeletion {
  FakeAccountDeletion({this.pendingUid, this.outcome = DeletionOutcome.done});

  String? pendingUid;
  DeletionOutcome outcome;
  Completer<void>? gate;
  final calls = <String?>[];

  @override
  Stream<String?> watchPending() => Stream.value(pendingUid);

  @override
  Future<DeletionOutcome> delete({String? password}) async {
    calls.add(password);
    await gate?.future;
    return outcome;
  }
}
