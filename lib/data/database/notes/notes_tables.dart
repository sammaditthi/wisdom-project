/// One data tab's table in `notes.db`: the sync's columns, `unsent`, then the
/// record's own. Rules: `docs/todo/notes/sheet-sync-design.md`, *What each side
/// keeps*.
final class NotesTable {
  const NotesTable({
    required this.name,
    required this.tab,
    required this.columns,
    required this.sheetColumns,
    this.indexes = const [],
  });

  final String name;

  /// The sheet's data tab this table mirrors.
  final String tab;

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

/// A bookmark: a sutta, or one paragraph (`study-space-design.md`, *Ids*).
/// `from_entry` is `page.entry`, blank for the whole sutta.
const bookmarksTable = NotesTable(
  name: 'bookmarks',
  tab: '_bookmarks',
  columns: [
    ('created', 'INTEGER'),
    ('node_key', 'TEXT'),
    ('from_entry', 'TEXT'),
    ('lang', 'TEXT'),
    ('words', 'TEXT'),
    ('canon', 'TEXT'),
  ],
  sheetColumns: [
    ('created', 'created'),
    ('nodeKey', 'node_key'),
    ('from', 'from_entry'),
    ('lang', 'lang'),
    ('words', 'words'),
    ('canon', 'canon'),
    ('date', null),
    ('sutta', null),
    ('path', null),
    ('link', null),
    ('tipitaka.lk', null),
  ],
  indexes: [
    'CREATE INDEX IF NOT EXISTS bookmarks_node_key ON bookmarks (node_key)',
  ],
);

/// The time a `created` cell holds, in milliseconds. Null when it was changed by
/// hand to text, or to a number past what [DateTime] takes, which would throw.
DateTime? storedTime(Object? cell) =>
    cell is int && cell.abs() <= 8640000000000000
    ? DateTime.fromMillisecondsSinceEpoch(cell)
    : null;

/// Every table in `notes.db`, in schema version 1.
const notesTables = [bookmarksTable];
