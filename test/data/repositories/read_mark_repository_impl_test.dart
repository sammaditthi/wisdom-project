import 'package:dartz/dartz.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_wisdom_project/data/database/notes/notes_database.dart';
import 'package:the_wisdom_project/data/database/notes/notes_sync_store.dart';
import 'package:the_wisdom_project/data/database/notes/notes_tables.dart';
import 'package:the_wisdom_project/data/repositories/read_mark_repository_impl.dart';
import 'package:the_wisdom_project/data/sync/sync_record.dart';
import 'package:the_wisdom_project/domain/entities/failure.dart';
import 'package:the_wisdom_project/domain/entities/study/read_mark.dart';

// What read marks do of their own. What they share with bookmarks (quick taps,
// failed reads, an old tab, two devices) is in
// `bookmark_repository_impl_test.dart`.

const _sutta = 'dn-1-1';
const _vagga = 'dn-1';

void main() {
  late NotesDatabase db;
  late ReadMarkRepositoryImpl repository;

  setUp(() {
    db = NotesDatabase(NativeDatabase.memory());
    repository = ReadMarkRepositoryImpl(db, deviceId: () async => 'phone');
  });
  tearDown(() => db.close());

  Future<void> set(String nodeKey, ReadStatus status) async =>
      _right(await repository.setReadMark(nodeKey, status));

  Future<List<ReadMark>> marks() async =>
      _right(await repository.watchReadMarks().first);

  /// What is marked, and as what.
  Future<Map<String, ReadStatus>> statuses() async => {
    for (final mark in await marks()) mark.nodeKey: mark.status,
  };

  /// A live row another device wrote.
  Future<void> receive(String nodeKey, String status, int since) =>
      NotesSyncStore(db, notesTables).transaction(
        (txn) => txn.putFromSheet(
          '_reading',
          SyncRecord(
            id: nodeKey,
            version: const SyncVersion(1765000000000, 'laptop'),
            deleted: false,
            cells: [nodeKey, status, since, '2026-10-19'],
          ),
        ),
      );

  test('Read takes the place of Read later, and a vagga\'s mark leaves its '
      'suttas alone', () async {
    await set(_sutta, ReadStatus.later);
    await set(_vagga, ReadStatus.later);

    await set(_vagga, ReadStatus.read);

    expect(await statuses(), {
      _sutta: ReadStatus.later,
      _vagga: ReadStatus.read,
    });
  });

  test(
    'the mark it already has keeps its date, with nothing to sync',
    () async {
      await receive(_sutta, 'read', 1000);
      final before = await marks();
      var edits = 0;
      db.edits.listen((_) => edits++);

      await set(_sutta, ReadStatus.read);

      await pumpEventQueue();
      expect(await marks(), before);
      expect(edits, 0);
    },
  );

  test('a removed mark is gone', () async {
    await set(_sutta, ReadStatus.read);

    _right(await repository.removeReadMark(_sutta));

    expect(await marks(), isEmpty);
  });

  test('Read later put back after Mark as read has its old date, so its old '
      'place in the list', () async {
    await receive(_sutta, 'later', 1000);
    await receive(_vagga, 'later', 2000);
    final before = await marks();
    expect(before.map((mark) => mark.nodeKey), [_vagga, _sutta]);

    await set(_sutta, ReadStatus.read);
    expect(await marks(), isNot(before));
    _right(await repository.putBack(before.last));

    expect(await marks(), before);
  });

  test('the list follows each change made here, and each row from the '
      'sheet', () async {
    final lists = <List<ReadMark>>[];
    final listening = repository.watchReadMarks().listen(
      (list) => lists.add(_right(list)),
    );
    addTearDown(listening.cancel);
    await pumpEventQueue();
    expect(lists.last, isEmpty);

    await set(_sutta, ReadStatus.later);
    await pumpEventQueue();
    expect(lists.last.single.nodeKey, _sutta);

    await receive(_vagga, 'read', 1000);
    await pumpEventQueue();
    expect(lists.last.last.nodeKey, _vagga);
  });

  test('a status this app doesn\'t know hides that mark only, and can be '
      'marked over', () async {
    await receive(_sutta, 'skimmed', 2000);
    await receive(_vagga, 'read', 1000);
    expect(await statuses(), {_vagga: ReadStatus.read});

    await set(_sutta, ReadStatus.later);

    expect(await statuses(), {
      _sutta: ReadStatus.later,
      _vagga: ReadStatus.read,
    });
  });

  test('a list that can\'t be read says so without naming its table', () async {
    await db.customStatement('DROP TABLE read_marks');

    final failure = (await repository.watchReadMarks().first).fold(
      (failure) => failure,
      (_) => null,
    );

    expect(failure, isA<DataLoadFailure>());
    expect(failure!.userMessage, isNot(contains('read_marks')));
  });
}

T _right<T>(Either<Failure, T> result) =>
    result.fold((failure) => fail('$failure'), (value) => value);
