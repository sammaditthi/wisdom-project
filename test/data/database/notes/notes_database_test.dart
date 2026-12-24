import 'dart:io';

import 'package:drift/drift.dart' show Variable, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_wisdom_project/data/database/notes/notes_database.dart';
import 'package:the_wisdom_project/data/database/notes/notes_sync_store.dart';
import 'package:the_wisdom_project/data/database/notes/notes_tables.dart';
import 'package:the_wisdom_project/data/sync/sheet_api.dart';
import 'package:the_wisdom_project/data/sync/sync_record.dart';

const _id = 'dn-1-1';

Map<String, Object?> _values({String canon = '2026-10-19'}) => {
  'created': 1765000000000,
  'node_key': 'dn-1-1',
  'canon': canon,
};

Future<void> _save(NotesDatabase db, {String canon = '2026-10-19'}) =>
    db.saveEdit(
      bookmarksTable,
      _id,
      writer: 'phone',
      deleted: false,
      values: _values(canon: canon),
    );

Future<Map<String, Object?>> _row(NotesDatabase db) async {
  final row = await db
      .customSelect(
        'SELECT * FROM bookmarks WHERE id = ?',
        variables: [Variable.withString(_id)],
      )
      .getSingle();
  return row.data;
}

Future<int> _version(NotesDatabase db) async =>
    (await db.customSelect('PRAGMA user_version').getSingle()).read(
      'user_version',
    );

void main() {
  group('an edit', () {
    late NotesDatabase db;
    setUp(() => db = NotesDatabase(NativeDatabase.memory()));
    tearDown(() => db.close());

    test('is stamped later than a version from a clock far ahead', () async {
      final ahead = DateTime.now()
          .add(const Duration(days: 365))
          .millisecondsSinceEpoch;
      await NotesSyncStore(db, notesTables).transaction(
        (txn) => txn.putFromSheet(
          '_bookmarks',
          SyncRecord(
            id: _id,
            version: SyncVersion(ahead, 'laptop'),
            deleted: false,
            cells: _values().values.toList(),
          ),
        ),
      );

      await _save(db, canon: '2027-01-15');

      final row = await _row(db);
      expect(row['updated_at'], ahead + 1);
      expect(row['writer'], 'phone');
      expect(row['canon'], '2027-01-15');
      expect(row['unsent'], 1);
    });

    test('that deletes leaves the id and the flag, and no text', () async {
      await _save(db);
      await db.saveEdit(
        bookmarksTable,
        _id,
        writer: 'phone',
        deleted: true,
        // Given, and still not kept.
        values: _values(),
      );

      final row = await _row(db);
      expect(row['deleted'], 1);
      expect(row['unsent'], 1);
      for (final column in _values().keys) {
        expect(row[column], isNull, reason: column);
      }
    });

    test('that deletes what is already gone changes nothing, and syncs '
        'nothing', () async {
      Future<void> delete() =>
          db.saveEdit(bookmarksTable, _id, writer: 'phone', deleted: true);
      await _save(db);
      await delete();
      final deleted = await _row(db);
      var edits = 0;
      db.edits.listen((_) => edits++);
      await pumpEventQueue();

      await delete();
      // Never there at all.
      await db.saveEdit(
        bookmarksTable,
        'dn-1-2',
        writer: 'phone',
        deleted: true,
      );

      await pumpEventQueue();
      expect(await _row(db), deleted);
      expect(
        await db.customSelect('SELECT id FROM bookmarks').get(),
        hasLength(1),
      );
      expect(edits, 0);
    });

    test('tells the scheduler; a row from the sheet does not', () async {
      var edits = 0;
      db.edits.listen((_) => edits++);

      await NotesSyncStore(db, notesTables).transaction(
        (txn) => txn.putFromSheet(
          '_bookmarks',
          SyncRecord(
            id: _id,
            version: const SyncVersion(1765000000000, 'laptop'),
            deleted: false,
            cells: _values().values.toList(),
          ),
        ),
      );
      await pumpEventQueue();
      expect(edits, 0);

      await _save(db);
      await pumpEventQueue();
      expect(edits, 1);
    });
  });

  // Two connections on one file, as two web tabs on one `notes.db`. Setting
  // `user_version` stands in for a newer app's migration.
  group('on one file', () {
    // Drift warns about a second connection; here it is the point.
    setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
    tearDownAll(
      () => driftRuntimeOptions.dontWarnAboutMultipleDatabases = false,
    );

    late Directory folder;
    final opened = <NotesDatabase>[];

    NotesDatabase open({bool inBackground = false}) {
      final file = File('${folder.path}/notes.db');
      final db = NotesDatabase(
        inBackground
            ? NativeDatabase.createInBackground(file)
            : NativeDatabase(file),
      );
      opened.add(db);
      return db;
    }

    setUp(() => folder = Directory.systemTemp.createTempSync('notes_db_'));
    tearDown(() async {
      for (final db in opened) {
        await db.close();
      }
      opened.clear();
      folder.deleteSync(recursive: true);
    });

    test('an app killed before its first version was written keeps the '
        'rows', () async {
      final killed = open();
      await _save(killed);
      await killed.customStatement('PRAGMA user_version = 0');
      await killed.close();
      opened.remove(killed);

      final db = open();
      expect((await _row(db))['canon'], '2026-10-19');
      expect(await _version(db), 1);
    });

    test('an old tab saves nothing once a newer one has migrated', () async {
      final oldTab = open();
      await _save(oldTab);
      var edits = 0;
      oldTab.edits.listen((_) => edits++);
      await pumpEventQueue();
      final newTab = open();
      await newTab.customStatement('PRAGMA user_version = 2');

      await expectLater(
        _save(oldTab, canon: '2027-01-15'),
        throwsA(
          isA<SyncNeedsPerson>().having(
            (e) => e.step,
            'step',
            PersonStep.reloadTab,
          ),
        ),
      );

      await pumpEventQueue();
      expect((await _row(newTab))['canon'], '2026-10-19');
      expect(edits, 0);
    });

    test('an old tab syncs nothing either', () async {
      final oldTab = open();
      await _save(oldTab);
      final newTab = open();
      await newTab.customStatement('PRAGMA user_version = 2');

      await expectLater(
        NotesSyncStore(
          oldTab,
          notesTables,
        ).transaction((txn) => txn.mark('_bookmarks', _id, unsent: false)),
        throwsA(isA<SyncNeedsPerson>()),
      );

      expect((await _row(newTab))['unsent'], 1);
    });

    // Drift writes its own version once `onUpgrade` returns, so one that let
    // an older app through would also set the version back. In the background,
    // because an error loses its type on the way back, as on web.
    test('an older app that opens a newer file changes nothing', () async {
      final newer = open();
      await _save(newer);
      await newer.customStatement('PRAGMA user_version = 2');

      await expectLater(
        _save(open(inBackground: true), canon: '2027-01-15'),
        throwsA(isA<OldTabException>()),
      );

      expect(await _version(newer), 2);
      expect((await _row(newer))['canon'], '2026-10-19');
    });
  });
}
