import 'package:dartz/dartz.dart';
import 'package:drift/drift.dart' show TableUpdate, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_wisdom_project/data/database/notes/notes_database.dart';
import 'package:the_wisdom_project/data/database/notes/notes_sync_store.dart';
import 'package:the_wisdom_project/data/database/notes/notes_tables.dart';
import 'package:the_wisdom_project/data/repositories/bookmark_repository_impl.dart';
import 'package:the_wisdom_project/data/sync/sheet_sync.dart';
import 'package:the_wisdom_project/data/sync/sync_record.dart';
import 'package:the_wisdom_project/domain/entities/failure.dart';
import 'package:the_wisdom_project/domain/entities/study/bookmark.dart';

import '../sync/fake_sheet.dart';

const _tab = '_bookmarks';
const _sutta = 'dn-1-1';
const _vagga = 'dn-1';

void main() {
  // Each device has a database of its own.
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  tearDownAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = false);

  late FakeSheet sheet;
  late _Device phone;

  setUp(() {
    sheet = FakeSheet([_tab]);
    phone = _Device('phone', sheet);
  });

  group('on one device', () {
    test('a sutta and its vagga are two bookmarks', () async {
      await phone.add(_sutta);
      await phone.add(_vagga);

      expect(await phone.keys(), unorderedEquals([_sutta, _vagga]));
    });

    test('an entry already bookmarked keeps that bookmark, with nothing to '
        'sync', () async {
      await phone.add(_sutta);
      final first = await phone.bookmarks();
      var edits = 0;
      phone.db.edits.listen((_) => edits++);
      await pumpEventQueue();

      await phone.add(_sutta);

      await pumpEventQueue();
      expect(await phone.bookmarks(), first);
      expect(edits, 0);
    });

    test('a removed bookmark is gone, and its entry can be bookmarked '
        'again', () async {
      await phone.add(_sutta);
      await phone.remove(_sutta);
      expect(await phone.keys(), isEmpty);

      await phone.add(_sutta);
      expect(await phone.keys(), [_sutta]);
    });

    test('two quick taps end as the last one says', () async {
      // Neither waits for the other.
      await Future.wait([phone.add(_sutta), phone.remove(_sutta)]);
      expect(await phone.keys(), isEmpty);

      await phone.add(_sutta);
      await Future.wait([phone.remove(_sutta), phone.add(_sutta)]);
      expect(await phone.keys(), [_sutta]);
    });

    test('one put back has its old date, so its old place in the '
        'list', () async {
      await phone.receive('dn-1-1', [1000, 'dn-1-1', '2026-10-19']);
      await phone.receive('dn-1-2', [2000, 'dn-1-2', '2026-10-19']);
      final before = await phone.bookmarks();

      await phone.remove('dn-1-1');
      await phone.putBack(before.last);

      expect(await phone.bookmarks(), before);
    });

    test('an old tab is asked to reload for every save, and still '
        'reads', () async {
      await phone.add(_sutta);
      // As a newer tab's migration leaves it.
      await phone.db.customStatement('PRAGMA user_version = 2');

      for (final save in [
        phone.repository.addBookmark(_vagga),
        phone.repository.removeBookmark(_sutta),
      ]) {
        expect(_failure(await save), isA<ReloadNeededFailure>());
      }
      expect(await phone.keys(), [_sutta]);
    });
  });

  group('the list', () {
    late List<Either<Failure, List<Bookmark>>> lists;

    /// Listens to [phone]'s bookmarks, each list going into [lists].
    Future<void> listen() async {
      lists = [];
      final listening = phone.repository.watchBookmarks().listen(lists.add);
      addTearDown(listening.cancel);
      await pumpEventQueue();
    }

    List<String> latest() => [
      for (final bookmark in _right(lists.last)) bookmark.nodeKey,
    ];

    test('follows each change made here, and each row from the '
        'sheet', () async {
      await listen();
      expect(latest(), isEmpty);

      await phone.add(_sutta);
      await pumpEventQueue();
      expect(latest(), [_sutta]);

      await phone.receive(_vagga, [1000, _vagga]);
      await pumpEventQueue();
      expect(latest(), [_sutta, _vagga]);

      await phone.remove(_sutta);
      await pumpEventQueue();
      expect(latest(), [_vagga]);
    });

    test('comes back after a read that failed', () async {
      await phone.add(_sutta);
      await listen();

      await phone.db.customStatement('ALTER TABLE bookmarks RENAME TO away');
      phone.db.notifyUpdates({const TableUpdate('bookmarks')});
      await pumpEventQueue();
      expect(_failure(lists.last), isA<DataLoadFailure>());

      await phone.db.customStatement('ALTER TABLE away RENAME TO bookmarks');
      phone.db.notifyUpdates({const TableUpdate('bookmarks')});
      await pumpEventQueue();
      expect(latest(), [_sutta]);
    });

    test('of an old tab asks for a reload once a newer app has changed the '
        'table', () async {
      await phone.db.customStatement(
        'ALTER TABLE bookmarks RENAME COLUMN created TO made',
      );
      await phone.db.customStatement('PRAGMA user_version = 2');
      await listen();

      expect(_failure(lists.last), isA<ReloadNeededFailure>());
      // Throws on a Left whose right side is typed Never.
      expect(lists.last.getOrElse(() => const []), isEmpty);
    });
  });

  group('from the sheet', () {
    test('are listed newest first', () async {
      await phone.receive('dn-1-1', [2000, 'dn-1-1']);
      await phone.receive('dn-1-3', [3000, 'dn-1-3']);
      await phone.receive('dn-1-2', [1000, 'dn-1-2']);

      expect(await phone.keys(), ['dn-1-3', 'dn-1-1', 'dn-1-2']);
    });

    test('one whose nodeKey was changed by hand goes by its id, so it can '
        'be removed', () async {
      await phone.receive('dn-1-1', [1000, null]);
      await phone.receive('dn-1-2', [2000, 'mn-1-1-1']);
      expect(await phone.keys(), ['dn-1-2', 'dn-1-1']);

      await phone.remove('dn-1-2');
      expect(await phone.keys(), ['dn-1-1']);
    });

    test('a created too big to be a date doesn\'t hide the others', () async {
      await phone.receive('dn-1-1', [1000, 'dn-1-1']);
      await phone.receive('dn-1-2', [10000000000000000, 'dn-1-2']);

      final created = {
        for (final b in await phone.bookmarks())
          b.nodeKey: b.created.millisecondsSinceEpoch,
      };

      expect(created, {'dn-1-1': 1000, 'dn-1-2': 0});
    });
  });

  group('across devices', () {
    late _Device laptop;
    setUp(() => laptop = _Device('laptop', sheet));

    /// Every record on the sheet, deletes included.
    List<SyncRecord> onSheet() => sheet.rows[_tab]!.nonNulls.toList();

    test(
      'the same entry bookmarked on both, offline, is one bookmark',
      () async {
        await phone.add(_sutta);
        await laptop.add(_sutta);

        await phone.sync();
        await laptop.sync();
        await phone.sync();

        expect(onSheet(), hasLength(1));
        expect(await phone.bookmarks(), hasLength(1));
        expect(await laptop.bookmarks(), await phone.bookmarks());
      },
    );

    test('one removed on the laptop goes from the phone, and leaves no text '
        'on the sheet', () async {
      await phone.add(_sutta);
      await phone.sync();
      await laptop.sync();

      await laptop.remove(_sutta);
      await laptop.sync();
      await phone.sync();

      expect(await phone.bookmarks(), isEmpty);
      expect(onSheet().single.deleted, isTrue);
      expect(onSheet().single.cells, everyElement(isNull));
    });

    test('one removed, then added again on the other device, is back on '
        'both, on its own row', () async {
      await phone.add(_sutta);
      await phone.sync();
      await phone.remove(_sutta);
      await phone.sync();
      await laptop.sync();

      await laptop.add(_sutta);
      await laptop.sync();
      await phone.sync();

      expect(await phone.keys(), [_sutta]);
      expect(await phone.bookmarks(), await laptop.bookmarks());
      expect(onSheet(), hasLength(1));
    });

    test('one put back after its removal synced is back on both, with its old '
        'date', () async {
      await phone.add(_sutta);
      await phone.sync();
      final before = await phone.bookmarks();
      await phone.remove(_sutta);
      await phone.sync();
      await laptop.sync();
      expect(await laptop.bookmarks(), isEmpty);

      await phone.putBack(before.single);
      await phone.sync();
      await laptop.sync();

      expect(await phone.bookmarks(), before);
      expect(await laptop.bookmarks(), before);
    });
  });
}

T _right<T>(Either<Failure, T> result) =>
    result.fold((failure) => fail('$failure'), (value) => value);

/// The failure, or null when there is none.
Failure? _failure(Either<Failure, Object?> result) =>
    result.fold((failure) => failure, (_) => null);

/// One device: its `notes.db`, its bookmarks and its sync with the sheet.
class _Device {
  _Device(this.name, this._sheet) {
    addTearDown(db.close);
  }

  final String name;
  final FakeSheet _sheet;
  final db = NotesDatabase(NativeDatabase.memory());
  late final store = NotesSyncStore(db, notesTables);
  late final repository = BookmarkRepositoryImpl(
    db,
    deviceId: () async => name,
  );
  late final _sync = SheetSync(
    api: _sheet.clientFor(name),
    store: store,
    tabs: const [_tab],
    layout: 1,
  );

  Future<void> add(String nodeKey) async =>
      _right(await repository.addBookmark(nodeKey));

  Future<void> remove(String nodeKey) async =>
      _right(await repository.removeBookmark(nodeKey));

  Future<void> putBack(Bookmark bookmark) async =>
      _right(await repository.putBack(bookmark));

  Future<List<Bookmark>> bookmarks() async =>
      _right(await repository.watchBookmarks().first);

  /// What is bookmarked, newest first.
  Future<List<String>> keys() async => [
    for (final bookmark in await bookmarks()) bookmark.nodeKey,
  ];

  /// A live row another device wrote: [cells] in the sheet's column order, the
  /// last ones left out as Google leaves them out.
  Future<void> receive(String id, List<Object?> cells) => store.transaction(
    (txn) => txn.putFromSheet(
      _tab,
      SyncRecord(
        id: id,
        version: const SyncVersion(1765000000000, 'laptop'),
        deleted: false,
        cells: cells,
      ),
    ),
  );

  /// One whole sync, each request landing as it is sent.
  Future<void> sync() async {
    var running = true;
    final pass = _sync.syncOnce().whenComplete(() => running = false);
    while (running) {
      await pumpEventQueue();
      while (_sheet.pending.isNotEmpty) {
        _sheet.pending.removeAt(0).land();
      }
    }
    await pass;
  }
}
