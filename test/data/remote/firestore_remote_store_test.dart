// Firestore marks these sealed; mocking them is the only way in.
// ignore_for_file: subtype_of_sealed_class

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:repforge/data/remote/firestore_remote_store.dart';
import 'package:repforge/data/sync/remote_store.dart';

typedef Json = Map<String, dynamic>;

class MockDb extends Mock implements FirebaseFirestore {}

class MockCol extends Mock implements CollectionReference<Json> {}

class MockDoc extends Mock implements DocumentReference<Json> {}

class FakeSnap extends Fake implements QuerySnapshot<Json> {
  FakeSnap(this.docs);

  @override
  final List<QueryDocumentSnapshot<Json>> docs;
}

class FakeHit extends Fake implements QueryDocumentSnapshot<Json> {
  FakeHit(this.reference);

  @override
  final DocumentReference<Json> reference;
}

class FakeRef extends Fake implements DocumentReference<Json> {
  FakeRef(this.col, this.key);

  final String col;
  final int key;
}

// One collection's documents, read a page at a time.
class FakeQuery extends Fake implements Query<Json> {
  FakeQuery(this.cloud, this.col, this.size);

  final Cloud cloud;
  final String col;
  final int size;

  @override
  Future<QuerySnapshot<Json>> get([GetOptions? options]) async {
    // As the SDK does with the server out of reach: an error when asked for
    // the server, else the (empty) cache.
    if (cloud.unreachable) {
      if (options?.source != Source.server) return FakeSnap([]);
      throw FirebaseException(plugin: 'firestore', code: 'unavailable');
    }
    cloud.reads++;
    return FakeSnap([
      for (final k in cloud.docs[col]!.take(size)) FakeHit(FakeRef(col, k)),
    ]);
  }
}

class FakeBatch extends Fake implements WriteBatch {
  FakeBatch(this.cloud);

  final Cloud cloud;
  final refs = <FakeRef>[];

  @override
  void delete(DocumentReference<Object?> document) =>
      refs.add(document as FakeRef);

  @override
  Future<void> commit() async {
    expect(refs.length, lessThanOrEqualTo(maxBatch));
    for (final r in refs) {
      cloud.docs[r.col]!.remove(r.key);
    }
    cloud.onCommit?.call(refs.first.col);
  }
}

class Cloud {
  final docs = <String, Set<int>>{};
  var unreachable = false;
  var rootDeleted = false;
  var reads = 0;
  void Function(String col)? onCommit;
}

void main() {
  late Cloud cloud;
  late FirestoreRemoteStore store;

  setUp(() {
    cloud = Cloud();
    final db = MockDb();
    final users = MockCol();
    final root = MockDoc();
    when(() => db.collection('users')).thenReturn(users);
    when(() => users.doc('u1')).thenReturn(root);
    when(root.delete).thenAnswer((_) async => cloud.rootDeleted = true);
    for (final c in ['goals', 'sessions']) {
      final col = MockCol();
      cloud.docs[c] = {};
      when(() => root.collection(c)).thenReturn(col);
      when(() => col.limit(any())).thenAnswer(
        (i) => FakeQuery(cloud, c, i.positionalArguments.single as int),
      );
    }
    when(db.batch).thenAnswer((_) => FakeBatch(cloud));
    store = FirestoreRemoteStore(Future.value(db));
  });

  Future<void> erase() => store.deleteAll('u1', ['goals', 'sessions']);
  int left() => cloud.docs.values.fold(0, (n, s) => n + s.length);

  test('DEL-01 AC6 every page of every collection, then the root', () async {
    cloud.docs['goals']!.addAll(List.generate(pageSize * 2 + 1, (i) => i));
    cloud.docs['sessions']!.add(1);
    await erase();
    expect(left(), 0);
    expect(cloud.rootDeleted, isTrue);
  });

  test('DEL-01 AC7 an unreachable server is never read as empty', () async {
    cloud.docs['goals']!.add(1);
    cloud.unreachable = true;
    await expectLater(erase(), throwsA(isA<SyncFailure>()));
    expect(cloud.rootDeleted, isFalse);
  });

  test('DEL-01 edge sent by another phone meanwhile: swept again', () async {
    cloud.docs['sessions']!.add(1);
    var late = true;
    cloud.onCommit = (c) {
      if (late) cloud.docs['goals']!.add(9);
      late = false;
    };
    await erase();
    expect(left(), 0);
  });

  test('DEL-01 edge a phone that never stops fails, not loops', () async {
    var n = 100;
    cloud.docs['sessions']!.add(1);
    // Each one lands in the collection already passed.
    cloud.onCommit = (c) =>
        cloud.docs[c == 'goals' ? 'sessions' : 'goals']!.add(n++);
    await expectLater(erase(), throwsA(isA<SyncFailure>()));
    expect(cloud.rootDeleted, isFalse);
  });
}
