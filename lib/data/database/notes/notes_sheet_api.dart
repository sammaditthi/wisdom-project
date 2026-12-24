import 'package:wisdom_shared/wisdom_shared.dart';

import '../../../domain/entities/content/content_language.dart';
import '../../../domain/entities/study/text_place.dart';
import '../../../domain/repositories/navigation_tree_repository.dart';
import '../../sync/sheet_api.dart';
import '../../sync/sync_record.dart';
import 'notes_tables.dart';

/// A [SheetApi] whose rows a person can read: each record written also gets
/// its date, its text's name and path, and two links. They are dropped when a
/// row is read, so `notes.db` and the sync never see them
/// (`docs/todo/notes/study-space-design.md`, *Data columns*).
class NotesSheetApi implements SheetApi {
  NotesSheetApi(
    this._api,
    Iterable<NotesTable> tables, {
    required this._tree,
    required this._linkBaseUrl,
  }) : assert(
         tables.every(
           (table) => table.columnNames.every(
             (name) => table.sheetColumns.any((on) => on.$2 == name),
           ),
         ),
         'A column with no place on the sheet would never sync',
       ),
       _tables = {for (final table in tables) table.tab: table};

  final SheetApi _api;
  final Map<String, NotesTable> _tables;
  final NavigationTreeRepository _tree;

  /// The public site, where `link` points.
  final String _linkBaseUrl;

  NotesTable _table(String tab) =>
      _tables[tab] ??
      (throw ArgumentError.value(tab, 'tab', 'No notes.db table syncs to it'));

  @override
  Future<SheetIndex> readIndex(List<String> tabs) => _api.readIndex(tabs);

  @override
  Future<Map<String, Map<int, SyncRecord?>>> readRows(
    Map<String, Set<int>> rows,
  ) async {
    final read = await _api.readRows(rows);
    return {
      for (final MapEntry(key: tab, value: found) in read.entries)
        tab: {
          for (final MapEntry(key: row, value: record) in found.entries)
            row: record == null ? null : _fromSheet(_table(tab), record),
        },
    };
  }

  @override
  Future<void> write(SheetWrite write) async => _api.write(
    SheetWrite(
      records: {
        for (final MapEntry(key: tab, value: rows) in write.records.entries)
          tab: {
            for (final MapEntry(key: row, value: record) in rows.entries)
              row: await _toSheet(_table(tab), record),
          },
      },
      blanks: write.blanks,
    ),
  );

  /// [record] with the sheet's cells, found by their column's name.
  static SyncRecord _fromSheet(NotesTable table, SyncRecord record) {
    final held = {
      for (final (i, (_, column)) in table.sheetColumns.indexed)
        // Google leaves out empty cells at the end of a row.
        if (column != null && i < record.cells.length) column: record.cells[i],
    };
    return _withCells(record, [
      for (final column in table.columnNames) held[column],
    ]);
  }

  Future<SyncRecord> _toSheet(NotesTable table, SyncRecord record) async {
    // A delete leaves no text, for people either.
    if (record.deleted) return _withCells(record, const []);
    final held = {
      for (final (i, column) in table.columnNames.indexed)
        column: record.cells[i],
    };
    final forPeople = await _forPeople(table, held);
    return _withCells(record, [
      for (final (heading, column) in table.sheetColumns)
        column == null ? forPeople[heading] : held[column],
    ]);
  }

  static SyncRecord _withCells(SyncRecord record, List<Object?> cells) =>
      SyncRecord(
        id: record.id,
        version: record.version,
        deleted: record.deleted,
        cells: cells,
      );

  /// The columns for people, by heading. Names are always Pali, in plain
  /// letters: joined ones hide characters a search would miss. Throws when the
  /// tree can't load, so the sync tries again: a blank name or a wrong link
  /// would stay until the record is next edited. A sutta this app doesn't know
  /// has neither.
  Future<Map<String, Object?>> _forPeople(
    NotesTable table,
    Map<String, Object?> record,
  ) async {
    final plan = (await _tree.loadSitePlan()).fold(
      (failure) => throw StateError(failure.userMessage),
      (plan) => plan,
    );
    final date = storedTime(record[table.dateColumn]);
    final node = plan.tree['${record['node_key']}'];
    // Only a record with a place has these: a highlight, once it is built.
    final from = EntryRef.tryParse('${record['from_entry']}');
    return {
      if (date != null) 'date': _sheetDate(date),
      if (node != null) ...{
        'sutta': node.paliName,
        'path': [
          for (final above in plan.tree.ancestorsOf(node.nodeKey).reversed)
            above.paliName,
        ].join(_pathSeparator),
        'link': plan
            .servingLink(
              TipitakaLink(
                nodeKey: node.nodeKey,
                pageIndex: from?.page,
                entryIndex: from?.entry,
              ),
            )
            .toUri(_linkBaseUrl)
            .toString(),
        'tipitaka.lk': _tipitakaLkLink(
          node.nodeKey,
          from,
          ContentLanguage.fromIso('${record['lang']}'),
        ),
      },
    };
  }

  /// As the app's breadcrumb draws it.
  static const _pathSeparator = ' \u203A ';

  /// [time] as the sheet holds a date: days since 30 December 1899, on this
  /// device's clock face, since a sheet's dates have no time zone.
  static double _sheetDate(DateTime time) =>
      _epochOnSheet +
      (time.millisecondsSinceEpoch + time.timeZoneOffset.inMilliseconds) /
          Duration.millisecondsPerDay;

  /// 1 January 1970 as a sheet date.
  static const _epochOnSheet = 25569;

  static String _tipitakaLkLink(
    String nodeKey,
    EntryRef? from,
    ContentLanguage? side,
  ) => [
    'https://tipitaka.lk',
    nodeKey,
    if (from != null) ...[
      '${from.page}-${from.entry}',
      ?switch (side) {
        ContentLanguage.pali => 'pali',
        ContentLanguage.sinhala => 'sinh',
        null => null,
      },
    ],
  ].join('/');
}
