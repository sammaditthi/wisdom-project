import 'package:dartz/dartz.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_wisdom_project/data/database/notes/notes_database.dart';
import 'package:the_wisdom_project/data/database/notes/notes_sync_store.dart';
import 'package:the_wisdom_project/data/database/notes/notes_tables.dart';
import 'package:the_wisdom_project/data/repositories/bookmark_repository_impl.dart';
import 'package:the_wisdom_project/data/sync/sheet_sync.dart';
import 'package:the_wisdom_project/data/sync/sync_record.dart';
import 'package:the_wisdom_project/domain/entities/content/content_language.dart';
import 'package:the_wisdom_project/domain/entities/failure.dart';
import 'package:the_wisdom_project/domain/entities/study/bookmark.dart';
import 'package:the_wisdom_project/domain/entities/study/text_place.dart';

import '../sync/fake_sheet.dart';

const _tab = '_bookmarks';
const _sutta = TextPlace(nodeKey: 'dn-1-1');
const _paragraph = TextPlace(
  nodeKey: 'dn-1-1',
  from: EntryRef(page: 0, entry: 6),
  language: ContentLanguage.pali,
  words: 'එවං මෙ සුතං',
);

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
    test('a paragraph\'s bookmark is read back as it was returned', () async {
      final added = await phone.add(_paragraph);

      expect(added.place, _paragraph);
      expect(await phone.bookmarks(), [added]);
    });

    test('a sutta and its paragraph are two bookmarks', () async {
      await phone.add(_sutta);
      await phone.add(_paragraph);

      expect(
        (await phone.bookmarks()).map((b) => b.place),
        unorderedEquals([_sutta, _paragraph]),
      );
    });

    test('a run of paragraphs is refused', () async {
      final result = await phone.repository.addBookmark(
        _paragraph.copyWith(to: const EntryRef(page: 0, entry: 8)),
      );

      expect(
        result.fold((f) => f, (_) => null),
        isA<InvalidOperationFailure>(),
      );
      expect(await phone.bookmarks(), isEmpty);
    });

    test('a run that ends where it starts is one paragraph', () async {
      final added = await phone.add(
        _paragraph.copyWith(to: const EntryRef(page: 0, entry: 6)),
      );

      expect(added.place, _paragraph);
    });

    test('a place already bookmarked returns that bookmark, unchanged, with '
        'nothing to sync', () async {
      final first = await phone.add(_paragraph);
      var edits = 0;
      phone.db.edits.listen((_) => edits++);
      await pumpEventQueue();

      // The same paragraph, picked on the Sinhala side.
      final again = await phone.add(
        _paragraph.copyWith(
          language: ContentLanguage.sinhala,
          words: 'මා විසින් මෙසේ අසන ලදී',
        ),
      );

      await pumpEventQueue();
      expect(again, first);
      expect(await phone.bookmarks(), [first]);
      expect(edits, 0);
    });

    test('so does a whole sutta', () async {
      final first = await phone.add(_sutta);
      var edits = 0;
      phone.db.edits.listen((_) => edits++);
      await pumpEventQueue();

      expect(await phone.add(_sutta), first);

      await pumpEventQueue();
      expect(edits, 0);
    });

    test('long words are cut to the first 500 characters', () async {
      final added = await phone.add(
        _paragraph.copyWith(words: '${'ක' * 500}ඛ'),
      );

      expect(added.place.words, 'ක' * 500);
      expect(await phone.bookmarks(), [added]);
    });

    test('a removed bookmark is gone, and its place can be bookmarked '
        'again', () async {
      await phone.remove(await phone.add(_paragraph));
      expect(await phone.bookmarks(), isEmpty);

      final again = await phone.add(_paragraph);
      expect(await phone.bookmarks(), [again]);
    });

    test('an old tab gets a failure for every save, and still reads', () async {
      final kept = await phone.add(_paragraph);
      // As a newer tab's migration leaves it.
      await phone.db.customStatement('PRAGMA user_version = 2');

      expect((await phone.repository.addBookmark(_sutta)).isLeft(), isTrue);
      expect((await phone.repository.removeBookmark(kept)).isLeft(), isTrue);
      expect(await phone.bookmarks(), [kept]);
    });
  });

  group('from the sheet', () {
    test('are listed newest first', () async {
      await phone.receive('dn-1-1', [2000, 'dn-1-1']);
      await phone.receive('dn-1-3', [3000, 'dn-1-3']);
      await phone.receive('dn-1-2', [1000, 'dn-1-2']);

      expect((await phone.bookmarks()).map((b) => b.id), [
        'dn-1-3',
        'dn-1-1',
        'dn-1-2',
      ]);
    });

    test('a sutta lists its own and its paragraphs\', no other\'s', () async {
      await phone.receive('dn-1-1', [1000, 'dn-1-1']);
      await phone.receive('dn-1-1@0.6', [2000, 'dn-1-1', '0.6']);
      await phone.receive('dn-1-10', [3000, 'dn-1-10']);

      final found = await phone.repository.getBookmarksIn('dn-1-1');

      expect(_right(found).map((b) => b.id), ['dn-1-1@0.6', 'dn-1-1']);
    });

    // After a canon update a bookmark's paragraph can move; its id stays.
    test('one that moved is found by its place, not its id', () async {
      await phone.receive('dn-1-1@0.6', [1000, 'dn-1-1', '0.8']);

      final found = await phone.add(
        _paragraph.copyWith(from: const EntryRef(page: 0, entry: 8)),
      );

      expect(found.id, 'dn-1-1@0.6');
      expect(await phone.bookmarks(), hasLength(1));
    });

    test('a row that names no sutta is left out', () async {
      await phone.receive('dn-1-1', [1000, 'dn-1-1']);
      await phone.receive('dn-1-2', [2000, null]);
      await phone.receive('dn-1-3', [3000, '']);

      expect((await phone.bookmarks()).map((b) => b.id), ['dn-1-1']);
    });

    test('a created too big to be a date doesn\'t hide the others', () async {
      await phone.receive('dn-1-1', [1000, 'dn-1-1']);
      await phone.receive('dn-1-2', [10000000000000000, 'dn-1-2']);

      final created = {
        for (final b in await phone.bookmarks())
          b.id: b.created.millisecondsSinceEpoch,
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
      'the same place bookmarked on both, offline, is one bookmark',
      () async {
        await phone.add(_paragraph);
        await laptop.add(_paragraph);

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
      await phone.add(_paragraph);
      await phone.sync();
      await laptop.sync();

      await laptop.remove((await laptop.bookmarks()).single);
      await laptop.sync();
      await phone.sync();

      expect(await phone.bookmarks(), isEmpty);
      expect(onSheet().single.deleted, isTrue);
      expect(onSheet().single.cells, everyElement(isNull));
    });

    test('one removed, then added again on the other device, is back on '
        'both, on its own row', () async {
      await phone.add(_paragraph);
      await phone.sync();
      await phone.remove((await phone.bookmarks()).single);
      await phone.sync();
      await laptop.sync();

      final again = await laptop.add(_paragraph);
      await laptop.sync();
      await phone.sync();

      expect(await phone.bookmarks(), [again]);
      expect(onSheet(), hasLength(1));
    });
  });
}

T _right<T>(Either<Failure, T> result) =>
    result.fold((failure) => fail('$failure'), (value) => value);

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

  Future<Bookmark> add(TextPlace place) async =>
      _right(await repository.addBookmark(place));

  Future<void> remove(Bookmark bookmark) async =>
      _right(await repository.removeBookmark(bookmark));

  Future<List<Bookmark>> bookmarks() async =>
      _right(await repository.getBookmarks());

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
