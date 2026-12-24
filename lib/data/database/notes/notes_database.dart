import 'dart:async';

import 'package:drift/drift.dart';

import '../../sync/sheet_api.dart';
import '../../sync/sync_record.dart';
import 'notes_database_connection.dart';
import 'notes_tables.dart';

/// The study space's database, `notes.db`: what the person made, and which of
/// it the sheet hasn't got yet. Read-write, and never replaced by an install,
/// unlike the content databases. Design: `docs/todo/notes/study-space-design.md`.
///
/// Drift without generated code, as `LocalDatabase`: no tables are declared to
/// Drift. Each is created, and later migrated, with plain SQL.
class NotesDatabase extends GeneratedDatabase {
  NotesDatabase(super.executor);

  /// This device's `notes.db`. Drift connects on the first query.
  factory NotesDatabase.open() =>
      NotesDatabase(DatabaseConnection.delayed(openNotesConnection()));

  final _edits = StreamController<void>.broadcast();

  @override
  Iterable<TableInfo> get allTables => const [];

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    // One transaction, so a failure leaves no half-made tables.
    onCreate: (m) => transaction(() async {
      for (final table in notesTables) {
        for (final statement in table.createStatements) {
          await customStatement(statement);
        }
      }
    }),
    // Drift also runs this when the file is newer than this app. Always throw
    // then: if it returned, Drift would set the file's version back.
    onUpgrade: (m, from, to) async {
      if (from > to) {
        _openedNewer = true;
        throw const OldTabException();
      }
      throw StateError('No migration of notes.db from $from to $to');
    },
  );

  /// The file was already newer when this app opened it. Remembered, because
  /// on web the error loses its type on its way through Drift's worker.
  bool _openedNewer = false;

  /// Runs [action] as one transaction, as every save and sync must: throws
  /// [OldTabException] once a newer app has changed the tables. Checked inside
  /// the transaction, so a migration can't land between the check and the
  /// write (`study-space-design.md`, *An old tab*).
  Future<T> writeTransaction<T>(Future<T> Function() action) async {
    try {
      return await transaction(() async {
        if (await _fileIsNewer()) throw const OldTabException();
        return action();
      });
    } catch (_) {
      if (_openedNewer) throw const OldTabException();
      rethrow;
    }
  }

  Future<bool> _fileIsNewer() async {
    final row = await customSelect('PRAGMA user_version').getSingle();
    return row.read<int>('user_version') > schemaVersion;
  }

  /// Runs [query], a read: throws [OldTabException] when it fails because a
  /// newer app has changed the tables, and its own error otherwise.
  Future<T> read<T>(Future<T> Function() query) async {
    try {
      return await query();
    } catch (_) {
      // Not asked of a file that didn't open: that would only fail again.
      if (_openedNewer || await _fileIsNewer()) throw const OldTabException();
      rethrow;
    }
  }

  /// What [query] gives now, and again after each change to [table], one the
  /// sync brings in too. An error doesn't end the stream.
  Stream<T> watch<T>(NotesTable table, Future<T> Function() query) =>
      Stream<void>.multi((changes) {
        // Listens before the first read, so no change falls between the two.
        final updates = tableUpdates(TableUpdateQuery.onTableName(table.name))
            .listen(changes.add, onDone: changes.close);
        changes
          ..onCancel = updates.cancel
          ..add(null);
      }).asyncMap((_) => query());

  /// Fires after each edit made on this device, for the sync's scheduler.
  /// Records that arrive from the sheet don't count.
  Stream<void> get edits => _edits.stream;

  /// Saves an edit made on this device to record [id] of [table]: a version
  /// stamped later than the one it replaces, by [writer], and unsent. An edit
  /// gives every column in [values]; the row is replaced whole. A delete
  /// blanks the record's own columns, so every device learns of it and no text
  /// is left behind.
  ///
  /// Nothing is saved, or synced, when there is no live row to delete, or when
  /// the live one passes [keepIf]. Checked inside the transaction, so no other
  /// save or sync falls between the check and the write.
  Future<void> saveEdit(
    NotesTable table,
    String id, {
    required String writer,
    required bool deleted,
    Map<String, Object?> values = const {},
    bool Function(Map<String, Object?> row)? keepIf,
  }) async {
    assert(
      deleted ||
          (values.length == table.columns.length &&
              table.columnNames.every(values.containsKey)),
      'An edit gives every column of ${table.name}, not ${values.keys}',
    );
    final saved = await writeTransaction(() async {
      final found = await customSelect(
        'SELECT * FROM ${table.name} WHERE id = ?',
        variables: [Variable.withString(id)],
      ).getSingleOrNull();
      final kept = found?.data;
      final live = kept != null && kept['deleted'] == 0;
      if (deleted && !live) return false;
      if (live && keepIf != null && keepIf(kept)) return false;
      final stamp = nextStamp(
        DateTime.now().millisecondsSinceEpoch,
        kept?['updated_at'] as int?,
      );
      await customStatement(table.upsert, [
        id,
        stamp,
        writer,
        deleted ? 1 : 0,
        1,
        for (final column in table.columnNames) deleted ? null : values[column],
      ]);
      notifyUpdates({TableUpdate(table.name)});
      return true;
    });
    if (saved) _edits.add(null);
  }

  @override
  Future<void> close() async {
    await _edits.close();
    await super.close();
  }
}

/// This tab runs an older app than the one that last changed `notes.db`'s
/// tables. It must reload before it can save or sync.
class OldTabException extends SyncNeedsPerson {
  const OldTabException() : super(PersonStep.reloadTab);
}
