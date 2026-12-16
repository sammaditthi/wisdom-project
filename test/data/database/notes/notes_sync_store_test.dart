import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_wisdom_project/data/database/notes/notes_database.dart';
import 'package:the_wisdom_project/data/database/notes/notes_sync_store.dart';
import 'package:the_wisdom_project/data/database/notes/notes_tables.dart';
import 'package:the_wisdom_project/data/sync/sync_record.dart';

// Rows as Google hands them over. The sync's own steps run on this store in
// `test/data/sync/sheet_sync_test.dart`.

const _tab = '_bookmarks';

void main() {
  late NotesDatabase db;
  late NotesSyncStore store;

  setUp(() {
    db = NotesDatabase(NativeDatabase.memory());
    store = NotesSyncStore(db, notesTables);
  });
  tearDown(() => db.close());

  Future<SyncRecord?> keep(SyncRecord record) => store.transaction((txn) async {
    await txn.putFromSheet(_tab, record);
    return txn.record(_tab, record.id);
  });

  test('a row from the sheet has nothing to send', () async {
    await keep(
      const SyncRecord(
        id: 'dn-1-1',
        version: SyncVersion(1765000000000, 'laptop'),
        deleted: false,
        cells: [1765000000000, 'dn-1-1'],
      ),
    );

    final states = await store.transaction((txn) => txn.states(_tab));
    expect(states.single.unsent, isFalse);
  });

  test('a row with its last cells left out has them blank', () async {
    final kept = await keep(
      const SyncRecord(
        id: 'dn-1-1',
        version: SyncVersion(1765000000000, 'laptop'),
        deleted: false,
        cells: [1765000000000, 'dn-1-1'],
      ),
    );

    expect(kept!.cells, [1765000000000, 'dn-1-1', null, null, null, null]);
  });

  test('a shorter row replaces a longer one whole', () async {
    await keep(
      const SyncRecord(
        id: 'dn-1-1',
        version: SyncVersion(1765000000000, 'laptop'),
        deleted: false,
        cells: [1765000000000, 'dn-1-1', '0.6', 'pi', 'එවං', '2026-10-19'],
      ),
    );
    final kept = await keep(
      const SyncRecord(
        id: 'dn-1-1',
        version: SyncVersion(1765000001000, 'laptop'),
        deleted: false,
        cells: [1765000000000, 'dn-1-1'],
      ),
    );

    expect(kept!.cells, [1765000000000, 'dn-1-1', null, null, null, null]);
  });

  test('a delete keeps no text, even when the row still holds some', () async {
    final kept = await keep(
      const SyncRecord(
        id: 'dn-1-1',
        version: SyncVersion(1765000000000, 'laptop'),
        deleted: true,
        cells: [1765000000000, 'dn-1-1', null, 'pi', 'එවං මෙ සුතං'],
      ),
    );

    expect(kept!.deleted, isTrue);
    expect(kept.cells, everyElement(isNull));
  });
}
