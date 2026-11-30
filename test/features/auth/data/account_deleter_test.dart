import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repforge/data/local/app_database.dart';
import 'package:repforge/data/local/local_data_wiper.dart';
import 'package:repforge/data/sync/deletion_marker.dart';
import 'package:repforge/data/sync/restore.dart';
import 'package:repforge/features/auth/data/account_deleter.dart';
import 'package:repforge/features/auth/domain/account_deletion.dart';
import 'package:repforge/features/auth/domain/auth_failure.dart';
import 'package:repforge/features/auth/domain/auth_repository.dart';
import 'package:repforge/features/auth/domain/auth_user.dart';

import '../../../data/sync/fake_remote_store.dart';
import '../fake_auth_repository.dart';

const me = AuthUser(
  uid: 'u1',
  kind: AuthKind.account,
  providers: {SignInProvider.google},
);

void main() {
  late AppDatabase db;
  late FakeAuthRepository auth;
  late FakeRemoteStore remote;
  late DeletionMarker marker;
  late List<String> log;

  AccountDeleter make({AuthUser? user = me}) {
    auth = FakeAuthRepository(user: user)
      ..onWipe = () => LocalDataWiper(db).wipeUserData();
    return AccountDeleter(
      auth: auth,
      remote: remote,
      marker: marker,
      backup: (
        stop: () async => log.add(
          'stop with ${remote.all('u1', 'sessions').length} in the cloud',
        ),
        resume: () => log.add('resume'),
      ),
    );
  }

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    remote = FakeRemoteStore();
    marker = DeletionMarker(db);
    log = [];
    for (final c in allCollections) {
      remote.put('u1', c, 'a', {'updatedAt': 1});
    }
    remote.put('u2', 'sessions', 'b', {'updatedAt': 1});
  });
  tearDown(() => db.close());

  int left() =>
      allCollections.fold(0, (n, c) => n + remote.all('u1', c).length);

  test('DEL-01 AC6 backup stops, documents, sign-in, then the phone', () async {
    final d = make();
    expect(await d.delete(), DeletionOutcome.done);
    expect(log, ['stop with 1 in the cloud', 'resume']);
    expect(auth.calls, ['reauth:', 'deleteSignIn:u1', 'signOut']);
    expect(left(), 0);
    expect(remote.all('u2', 'sessions'), hasLength(1));
    expect(await marker.read(), isNull);
  });

  test('DEL-01 AC4 offline nothing is asked or deleted', () async {
    final d = make();
    auth.online = false;
    expect(await d.delete(), DeletionOutcome.offline);
    expect(auth.calls, isEmpty);
    expect(left(), allCollections.length);
    expect(await marker.read(), isNull);
  });

  for (final (failure, outcome) in [
    (const AuthFailure.cancelled(), DeletionOutcome.cancelled),
    (const AuthFailure.offline(), DeletionOutcome.offline),
    (const AuthFailure.wrongPassword(), DeletionOutcome.wrongPassword),
    (const AuthFailure.unknown('user-mismatch'), DeletionOutcome.wrongAccount),
    (const AuthFailure.unknown('x'), DeletionOutcome.notConfirmed),
  ]) {
    test(
      'DEL-01 AC5 not confirmed (${outcome.name}) deletes nothing',
      () async {
        final d = make();
        auth.results['reauth'] = failure;
        expect(await d.delete(), outcome);
        expect(left(), allCollections.length);
        expect(log, isEmpty);
        expect(await marker.read(), isNull);
      },
    );
  }

  test(
    'DEL-01 AC7 failing part way keeps the sign-in; retry finishes',
    () async {
      final d = make();
      remote.failDeleteAfter = 3;
      expect(await d.delete(), DeletionOutcome.incomplete);
      expect(auth.calls, ['reauth:']);
      expect(await marker.read(), (stage: DeletionStage.erasing, uid: 'u1'));
      expect(log.last, 'resume');
      remote.failDeleteAfter = null;
      expect(await d.delete(), DeletionOutcome.done);
      expect(left(), 0);
      expect(await marker.read(), isNull);
    },
  );

  test('DEL-01 AC7 a refused sign-in deletion: the phone is kept', () async {
    final d = make();
    auth.results['deleteSignIn'] = const AuthFailure.unknown('x');
    expect(await d.delete(), DeletionOutcome.incomplete);
    expect(await marker.read(), (stage: DeletionStage.erased, uid: 'u1'));
    expect(auth.currentUser, me);
    // The session ends later, the account still exists: never wiped.
    auth
      ..emit(null)
      ..state = AccountState.signedOut;
    expect(await d.delete(), DeletionOutcome.needsSignIn);
    expect(auth.calls, isNot(contains('signOut')));
  });

  test('DEL-01 edge no reply, and the sign-in did go: finishes', () async {
    final d = make();
    auth.results['deleteSignIn'] = const AuthFailure.offline();
    expect(await d.delete(), DeletionOutcome.incomplete);
    expect(await marker.read(), (stage: DeletionStage.leaving, uid: 'u1'));
    // The SDK kept its session; confirming could never succeed.
    auth.state = AccountState.gone;
    auth.calls.clear();
    expect(await d.delete(), DeletionOutcome.done);
    expect(auth.calls, ['signOut']);
    expect(await marker.read(), isNull);
  });

  test('DEL-01 edge a gone account never skips a first confirmation', () async {
    final d = make();
    auth.state = AccountState.gone;
    auth.results['reauth'] = const AuthFailure.unknown('x');
    expect(await d.delete(), DeletionOutcome.notConfirmed);
    expect(auth.calls, ['reauth:']);
  });

  test(
    'DEL-01 edge closed after the sign-in went: only the phone left',
    () async {
      final d = make(user: null);
      auth.state = AccountState.signedOut;
      await marker.write(DeletionStage.leaving, 'u1');
      expect(await d.delete(), DeletionOutcome.done);
      expect(auth.calls, ['signOut']);
      expect(await marker.read(), isNull);
    },
  );

  test('DEL-01 edge the session not restored yet wipes nothing', () async {
    final d = make(user: null);
    await marker.write(DeletionStage.leaving, 'u1');
    for (final s in [
      AccountState.exists,
      AccountState.expired,
      AccountState.gone,
      AccountState.unknown,
    ]) {
      auth.state = s;
      expect(await d.delete(), DeletionOutcome.incomplete);
    }
    expect(auth.calls, isEmpty);
  });

  for (final stage in [DeletionStage.erasing, DeletionStage.erased]) {
    test('DEL-01 edge signed out at ${stage.name}: sign in', () async {
      final d = make(user: null);
      auth.state = AccountState.signedOut;
      await marker.write(stage, 'u1');
      expect(await d.delete(), DeletionOutcome.needsSignIn);
      expect(auth.calls, isEmpty);
      expect(await marker.read(), isNotNull);
    });
  }

  for (final other in [
    const AuthUser(uid: 'u2', kind: AuthKind.account),
    AuthUser.localGuest(id: 'g'),
  ]) {
    test('DEL-01 edge ${other.kind.name} over a pending deletion: nothing is '
        'deleted', () async {
      final d = make(user: other);
      await marker.write(DeletionStage.leaving, 'u1');
      expect(await d.delete(), DeletionOutcome.needsSignIn);
      expect(auth.calls, isEmpty);
      expect(remote.all('u2', 'sessions'), hasLength(1));
      expect(await marker.read(), isNotNull);
    });
  }

  test('DEL-01 edge signed out while erasing: no marker comes back', () async {
    final d = make();
    remote.onDelete = () async {
      await LocalDataWiper(db).wipeUserData();
      auth.emit(null);
    };
    expect(await d.delete(), DeletionOutcome.incomplete);
    expect(auth.calls, ['reauth:']);
    expect(await marker.read(), isNull);
  });

  test('DEL-01 AC6 a second delete joins the first', () async {
    final d = make();
    final both = await Future.wait([d.delete(), d.delete()]);
    expect(both, [DeletionOutcome.done, DeletionOutcome.done]);
    expect(auth.calls.where((c) => c == 'reauth:'), hasLength(1));
  });

  test('DEL-01 AC8 a guest is erased offline, cloud untouched', () async {
    final d = make(user: AuthUser.localGuest(id: 'g'));
    auth.online = false;
    expect(await d.delete(), DeletionOutcome.done);
    expect(auth.calls, ['eraseGuest']);
    expect(left(), allCollections.length);
  });

  test('DEL-01 pending from the first delete until done', () async {
    final d = make();
    final seen = <String?>[];
    final sub = d.watchPending().listen(seen.add);
    await pumpEventQueue();
    remote.failDeleteAfter = 0;
    await d.delete();
    await pumpEventQueue();
    remote.failDeleteAfter = null;
    await d.delete();
    await pumpEventQueue();
    expect(seen.first, isNull);
    expect(seen, contains('u1'));
    expect(seen.last, isNull);
    await sub.cancel();
  });
}
