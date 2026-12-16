import 'package:drift/drift.dart';

import '../../sync/sync_record.dart';
import '../../sync/sync_store.dart';
import 'notes_database.dart';
import 'notes_tables.dart';

/// [SyncStore] on `notes.db`: each data tab is one of [NotesTable]'s tables,
/// and each transaction one Drift transaction.
class NotesSyncStore implements SyncStore {
  NotesSyncStore(this._db, Iterable<NotesTable> tables)
    : _tables = {for (final table in tables) table.tab: table};

  final NotesDatabase _db;
  final Map<String, NotesTable> _tables;

  @override
  Future<T> transaction<T>(Future<T> Function(SyncTxn txn) action) =>
      _db.writeTransaction(() => action(_NotesSyncTxn(_db, _tables)));
}

final class _NotesSyncTxn implements SyncTxn {
  _NotesSyncTxn(this._db, this._tables);

  final NotesDatabase _db;
  final Map<String, NotesTable> _tables;

  NotesTable _table(String tab) =>
      _tables[tab] ??
      (throw ArgumentError.value(tab, 'tab', 'No notes.db table syncs to it'));

  @override
  Future<List<LocalSyncState>> states(String tab) async {
    final rows = await _db
        .customSelect(
          'SELECT id, updated_at, writer, unsent FROM ${_table(tab).name}',
        )
        .get();
    return [
      for (final QueryRow(:data) in rows)
        LocalSyncState(
          id: data['id'] as String,
          version: SyncVersion(
            data['updated_at'] as int,
            data['writer'] as String,
          ),
          unsent: data['unsent'] != 0,
        ),
    ];
  }

  @override
  Future<SyncRecord?> record(String tab, String id) async {
    final table = _table(tab);
    final row = await _db
        .customSelect(
          'SELECT * FROM ${table.name} WHERE id = ?',
          variables: [Variable.withString(id)],
        )
        .getSingleOrNull();
    if (row == null) return null;
    final data = row.data;
    return SyncRecord(
      id: id,
      version: SyncVersion(data['updated_at'] as int, data['writer'] as String),
      deleted: data['deleted'] != 0,
      cells: [for (final column in table.columnNames) data[column]],
    );
  }

  @override
  Future<void> putFromSheet(String tab, SyncRecord record) async {
    final table = _table(tab);
    final cells = record.cells;
    await _db.customStatement(table.upsert, [
      record.id,
      record.version.updatedAt,
      record.version.writer,
      record.deleted ? 1 : 0,
      0,
      // Google leaves out empty cells at the end of a row.
      for (var i = 0; i < table.columns.length; i++)
        record.deleted || i >= cells.length ? null : cells[i],
    ]);
    _db.notifyUpdates({TableUpdate(table.name)});
  }

  @override
  Future<void> mark(String tab, String id, {required bool unsent}) async {
    final table = _table(tab);
    await _db.customStatement(
      'UPDATE ${table.name} SET unsent = ? WHERE id = ?',
      [if (unsent) 1 else 0, id],
    );
    _db.notifyUpdates({TableUpdate(table.name)});
  }
}
