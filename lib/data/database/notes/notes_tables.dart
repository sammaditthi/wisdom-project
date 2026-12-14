/// One data tab's table in `notes.db`: the sync's columns, `unsent`, then the
/// record's own columns in the order they sit on the sheet. Rules:
/// `docs/todo/notes/sheet-sync-design.md`, *What each side keeps*.
final class NotesTable {
  const NotesTable({
    required this.name,
    required this.tab,
    required this.columns,
    this.indexes = const [],
  });

  final String name;

  /// The sheet's data tab this table mirrors.
  final String tab;

  /// The record's own columns, `(name, SQL type)`, after the sync's four.
  final List<(String, String)> columns;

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
  indexes: [
    'CREATE INDEX IF NOT EXISTS bookmarks_node_key ON bookmarks (node_key)',
  ],
);

/// Every table in `notes.db`, in schema version 1.
const notesTables = [bookmarksTable];
