import 'dart:async';

import 'package:drift/drift.dart';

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
  );

  /// Fires after each edit made on this device, for the sync's scheduler.
  /// Records that arrive from the sheet don't count.
  Stream<void> get edits => _edits.stream;

  /// Saves an edit made on this device to record [id] of [table]: a version
  /// stamped later than the one it replaces, by [writer], and unsent. An edit
  /// gives every column in [values]; the row is replaced whole. A delete
  /// blanks the record's own columns, so every device learns of it and no text
  /// is left behind.
  Future<void> saveEdit(
    NotesTable table,
    String id, {
    required String writer,
    required bool deleted,
    Map<String, Object?> values = const {},
  }) async {
    assert(
      deleted ||
          (values.length == table.columns.length &&
              table.columnNames.every(values.containsKey)),
      'An edit gives every column of ${table.name}, not ${values.keys}',
    );
    await transaction(() async {
      final kept = await customSelect(
        'SELECT updated_at FROM ${table.name} WHERE id = ?',
        variables: [Variable.withString(id)],
      ).getSingleOrNull();
      final stamp = nextStamp(
        DateTime.now().millisecondsSinceEpoch,
        kept?.data['updated_at'] as int?,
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
    });
    _edits.add(null);
  }

  @override
  Future<void> close() async {
    await _edits.close();
    await super.close();
  }
}
