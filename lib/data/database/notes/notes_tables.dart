/// One data tab's table in `notes.db`: the sync's columns, `unsent`, then the
/// record's own. Rules: `docs/todo/notes/sheet-sync-design.md`, *What each side
/// keeps*.
final class NotesTable {
  const NotesTable({
    required this.name,
    required this.tab,
    required this.dateColumn,
    required this.columns,
    required this.sheetColumns,
    this.indexes = const [],
  });

  final String name;

  /// The sheet's data tab this table mirrors.
  final String tab;

  /// The one of [columns] a person dates the record by, in milliseconds: lists
  /// are newest first by it, and the sheet's `date` shows it.
  final String dateColumn;

  /// The record's own columns, `(name, SQL type)`, after the sync's four.
  final List<(String, String)> columns;

  /// The data tab's columns after the sync's four, in the sheet's order: the
  /// heading there, and the one of [columns] it holds. Null is a column written
  /// for people and never read back. A new column goes last.
  final List<(String, String?)> sheetColumns;

  /// `CREATE INDEX IF NOT EXISTS` statements.
  final List<String> indexes;

  List<String> get columnNames => [for (final (name, _) in columns) name];

  /// `IF NOT EXISTS`, as Drift's own: Drift writes `user_version` only after
  /// `onCreate` commits, so an app killed in between runs it again.
  List<String> get createStatements => [
    'CREATE TABLE IF NOT EXISTS $name ('
        'id TEXT NOT NULL PRIMARY KEY, '
        'updated_at INTEGER NOT NULL, '
        'writer TEXT NOT NULL, '
        'deleted INTEGER NOT NULL, '
        'unsent INTEGER NOT NULL, '
        '${[for (final (column, type) in columns) '$column $type'].join(', ')})',
    ...indexes,
  ];

  /// Writes a whole record. Binds id, updated_at, writer, deleted, unsent,
  /// then [columns] in order.
  String get upsert =>
      'INSERT OR REPLACE INTO $name '
      '(id, updated_at, writer, deleted, unsent, ${columnNames.join(', ')}) '
      'VALUES (${List.filled(5 + columns.length, '?').join(', ')})';
}

/// A tree entry's bookmark (`study-space-design.md`, *Data columns*). Its id is
/// its `node_key`.
const bookmarksTable = NotesTable(
  name: 'bookmarks',
  tab: '_bookmarks',
  dateColumn: 'created',
  columns: [('created', 'INTEGER'), ('node_key', 'TEXT'), ('canon', 'TEXT')],
  sheetColumns: [
    ('created', 'created'),
    ('nodeKey', 'node_key'),
    ('canon', 'canon'),
    ('date', null),
    ('sutta', null),
    ('path', null),
    ('link', null),
    ('tipitaka.lk', null),
  ],
);

/// A tree entry's *Read later* or *Read*: `status` is `later` or `read`. Its id
/// is its `node_key`.
const readMarksTable = NotesTable(
  name: 'read_marks',
  tab: '_reading',
  dateColumn: 'since',
  columns: [
    ('node_key', 'TEXT'),
    ('status', 'TEXT'),
    ('since', 'INTEGER'),
    ('canon', 'TEXT'),
  ],
  sheetColumns: [
    ('nodeKey', 'node_key'),
    ('status', 'status'),
    ('since', 'since'),
    ('canon', 'canon'),
    ('date', null),
    ('sutta', null),
    ('path', null),
    ('link', null),
    ('tipitaka.lk', null),
  ],
);

/// The time a [NotesTable.dateColumn] cell holds. Null when it was changed by
/// hand to text, or to a number past what [DateTime] takes, which would throw.
DateTime? storedTime(Object? cell) =>
    cell is int && cell.abs() <= 8640000000000000
    ? DateTime.fromMillisecondsSinceEpoch(cell)
    : null;

/// The date of a record whose [storedTime] is null, so it is still listed.
final unknownTime = DateTime.fromMillisecondsSinceEpoch(0);

/// The text a cell holds; blank when it holds none, or was changed by hand.
String storedText(Object? cell) => cell is String ? cell : '';

/// Every table in `notes.db`, in schema version 1.
const notesTables = [bookmarksTable, readMarksTable];
