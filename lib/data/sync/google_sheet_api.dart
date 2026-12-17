import 'dart:convert';
import 'dart:developer' as developer;

import 'package:http/http.dart' as http;

import '../datasources/api_client.dart';
import 'sheet_api.dart';
import 'sync_record.dart';

/// A Google access token. [rejected] is the one Google just refused, to be
/// dropped for a new one. Throws [SyncNeedsPerson] when that needs a tap.
typedef AccessToken = Future<String> Function({String? rejected});

/// [SheetApi] over Google's Sheets API, for one spreadsheet. Traps and
/// choices: `docs/todo/notes/sheet-sync-design.md`, *The Google calls*.
class GoogleSheetApi implements SheetApi {
  GoogleSheetApi({
    required String spreadsheetId,
    required this._token,
    http.Client? client,
  }) : _client = ApiClient(
         baseUrl:
             'https://sheets.googleapis.com/v4/spreadsheets/$spreadsheetId',
         client: client,
       );

  static const _metaTab = '_meta';

  /// Row 0 of the sync is the sheet's second row, under the header.
  static const _headerRows = 1;

  /// Ranges in one read, so its URL stays short.
  static const _maxRanges = 100;

  /// What Google recommends at most for one request.
  static const _maxPartBytes = 2000000;

  /// An upper bound for an `updateCells` without its rows, or for an
  /// `appendDimension`.
  static const _requestBytes = 200;

  final ApiClient _client;
  final AccessToken _token;

  /// What a write needs to know of each tab, read before the first one.
  Map<String, _Grid>? _grids;

  @override
  Future<SheetIndex> readIndex(List<String> tabs) async {
    final [meta, ...data] = await _read([
      _range(_metaTab, 'A:B'),
      for (final tab in tabs) _range(tab, 'A:C'),
    ]);
    return SheetIndex(
      layout: _layoutOf(meta),
      tabs: {for (final (i, tab) in tabs.indexed) tab: _entriesOf(data[i])},
    );
  }

  @override
  Future<Map<String, Map<int, SyncRecord?>>> readRows(
    Map<String, Set<int>> rows,
  ) async {
    final spans = [
      for (final MapEntry(key: tab, value: wanted) in rows.entries)
        for (final span in _spansOf(wanted, _maxRanges ~/ rows.length))
          (tab, span),
    ];
    final read = await _read([
      for (final (tab, (first, last)) in spans)
        _range(tab, '${_sheetRow(first)}:${_sheetRow(last)}'),
    ]);
    final found = {for (final tab in rows.keys) tab: <int, SyncRecord?>{}};
    for (final (i, (tab, (first, last))) in spans.indexed) {
      for (var row = first; row <= last; row++) {
        if (!rows[tab]!.contains(row)) continue;
        // Google leaves out blank rows at the end of a range.
        final at = row - first;
        found[tab]![row] = at < read[i].length ? _recordOf(read[i][at]) : null;
      }
    }
    return found;
  }

  @override
  Future<void> write(SheetWrite write) async {
    final grids = _grids ??= await _readGrids();
    try {
      for (final requests in _partsOf(write, grids)) {
        await _call(
          (headers) => _client.postJson(':batchUpdate', {
            'requests': requests,
          }, headers: headers),
        );
      }
    } catch (_) {
      // A tab may have been made again, or lost rows, by hand.
      _grids = null;
      rethrow;
    }
  }

  /// The rows of each of [ranges], in order. `UNFORMATTED_VALUE` keeps
  /// `updatedAt` a number.
  Future<List<List<List<Object?>>>> _read(List<String> ranges) async {
    final query = [
      'valueRenderOption=UNFORMATTED_VALUE',
      for (final range in ranges) 'ranges=${Uri.encodeQueryComponent(range)}',
    ].join('&');
    final response = await _call(
      (headers) => _client.getJson('/values:batchGet?$query', headers: headers),
    );
    return [
      for (final range in response['valueRanges'] as List)
        [
          // Google leaves `values` out of an empty range.
          for (final row in (range as Map)['values'] as List? ?? const [])
            row as List,
        ],
    ];
  }

  Future<Map<String, _Grid>> _readGrids() async {
    const fields = 'sheets.properties(sheetId,title,gridProperties.rowCount)';
    final response = await _call(
      (headers) => _client.getJson(
        '?fields=${Uri.encodeQueryComponent(fields)}',
        headers: headers,
      ),
    );
    return {
      for (final sheet in response['sheets'] as List)
        // A chart on a tab of its own has no grid.
        if ((sheet as Map)['properties'] case {
          'sheetId': final int id,
          'title': final String title,
          'gridProperties': {'rowCount': final int rowCount},
        })
          title: _Grid(id, rowCount),
    };
  }

  /// One call to Google. A refused token is renewed once, never in a loop.
  Future<Map<String, dynamic>> _call(
    Future<Map<String, dynamic>> Function(Map<String, String> headers) send,
  ) async {
    Future<Map<String, dynamic>> sendWith(String token) =>
        send({'Authorization': 'Bearer $token'});
    final token = await _token();
    try {
      try {
        return await sendWith(token);
      } on ApiStatusException catch (e) {
        if (e.statusCode != 401) rethrow;
        return await sendWith(await _token(rejected: token));
      }
    } on ApiStatusException catch (e) {
      // Neither exception's text says why, and Google's answer does.
      developer.log(
        'Google refused a call: ${e.statusCode} ${e.body}',
        name: 'GoogleSheetApi',
      );
      if (_stepFor(e) case final step?) throw SyncNeedsPerson(step);
      rethrow;
    }
  }

  /// What the person must do about [error], or null when a retry may do. The
  /// bodies of a 403 are partly a guess (`sheet-sync-tests.md`, *What the fake
  /// takes on trust*), so one it doesn't know is retried.
  static PersonStep? _stepFor(ApiStatusException error) {
    final ApiStatusException(:statusCode, :body) = error;
    if (statusCode == 401) return PersonStep.reconnect;
    if (statusCode != 403) return null;
    if (body.contains('storageQuotaExceeded') ||
        body.contains('storage quota')) {
      return PersonStep.freeDriveSpace;
    }
    return body.contains('PERMISSION_DENIED') ? PersonStep.reconnect : null;
  }

  /// [write] as the requests of one `batchUpdate` or, when it is large, of
  /// several. Each row is written whole: its range names no columns, so Google
  /// clears every cell the record doesn't fill.
  static List<List<Map<String, Object?>>> _partsOf(
    SheetWrite write,
    Map<String, _Grid> grids,
  ) {
    final parts = [<Map<String, Object?>>[]];
    var bytes = 0;
    for (final tab in {...write.blanks.keys, ...write.records.keys}) {
      final rows = <int, SyncRecord?>{
        for (final row in write.blanks[tab] ?? const <int>{}) row: null,
        ...?write.records[tab],
      };
      if (rows.isEmpty) continue;
      final grid =
          grids[tab] ?? (throw StateError('The sheet lacks tab $tab.'));
      final order = rows.keys.toList()..sort();

      final lacking = _sheetRow(order.last) - grid.rowCount;
      if (lacking > 0) {
        parts.last.add({
          'appendDimension': {
            'sheetId': grid.id,
            'dimension': 'ROWS',
            'length': lacking,
          },
        });
        bytes += _requestBytes;
        grid.rowCount += lacking;
      }

      // Neighbouring rows share one `updateCells`.
      var range = <String, Object?>{};
      var data = <Object?>[];
      for (final row in order) {
        final cells = _rowData(rows[row]);
        final size = utf8.encode(jsonEncode(cells)).length + 1;
        if (parts.last.isNotEmpty &&
            bytes + size + _requestBytes > _maxPartBytes) {
          parts.add([]);
          bytes = 0;
          range = {};
        }
        final index = row + _headerRows;
        if (range['endRowIndex'] != index) {
          range = {'sheetId': grid.id, 'startRowIndex': index};
          data = [];
          parts.last.add({
            'updateCells': {
              'range': range,
              'rows': data,
              'fields': 'userEnteredValue',
            },
          });
          bytes += _requestBytes;
        }
        range['endRowIndex'] = index + 1;
        data.add(cells);
        bytes += size;
      }
    }
    return parts;
  }

  /// A row in Google's form; null blanks it.
  static Map<String, Object?> _rowData(SyncRecord? record) => {
    if (record != null)
      'values': [
        for (final value in [
          record.id,
          record.version.updatedAt,
          record.version.writer,
          record.deleted ? true : null,
          ...record.cells,
        ])
          {
            if (value != null && value != '')
              'userEnteredValue': {
                // Never `formulaValue`: text that starts with `=` stays text.
                switch (value) {
                  String() => 'stringValue',
                  num() => 'numberValue',
                  bool() => 'boolValue',
                  _ => throw ArgumentError.value(value, 'cell'),
                }: value,
              },
          },
      ],
  };

  static String _range(String tab, String cells) => "'$tab'!$cells";

  /// The number Google's ranges use: from 1, the header included.
  static int _sheetRow(int row) => row + _headerRows + 1;

  /// [rows] as runs of neighbours, `(first, last)`, or as one run over all of
  /// them when that makes more than [most].
  static List<(int, int)> _spansOf(Set<int> rows, int most) {
    final sorted = rows.toList()..sort();
    final spans = <(int, int)>[];
    for (final row in sorted) {
      if (spans.lastOrNull case (final first, final last)
          when row == last + 1) {
        spans.last = (first, row);
      } else {
        spans.add((row, row));
      }
    }
    return spans.length > most ? [(sorted.first, sorted.last)] : spans;
  }

  static int _layoutOf(List<List<Object?>> meta) {
    for (final row in meta) {
      if (row case ['layout', final num version]) return version.toInt();
    }
    throw const FormatException('The sheet has no layout version.');
  }

  static List<IndexEntry> _entriesOf(List<List<Object?>> rows) => [
    for (final (i, row) in rows.indexed)
      if (i >= _headerRows)
        if (_keyOf(row) case (final id, final version))
          IndexEntry(i - _headerRows, id, version),
  ];

  /// A row's id and version, or null for a row that holds no record: blank, or
  /// the header, sorted in by hand. A time that isn't a whole number counts as
  /// the oldest, so any device holding the record writes over it.
  static (String, SyncVersion)? _keyOf(List<Object?> row) {
    final id = _cell(row, 0);
    final updatedAt = _cell(row, 1);
    if (id == null || (id == 'id' && updatedAt == 'updatedAt')) return null;
    return (
      '$id',
      SyncVersion(updatedAt is int ? updatedAt : 0, '${_cell(row, 2) ?? ''}'),
    );
  }

  static SyncRecord? _recordOf(List<Object?> row) {
    final key = _keyOf(row);
    if (key == null) return null;
    final (id, version) = key;
    return SyncRecord(
      id: id,
      version: version,
      // A checkbox value, or the word typed by hand.
      deleted: '${_cell(row, 3)}'.trim().toLowerCase() == 'true',
      cells: [for (var i = 4; i < row.length; i++) _cell(row, i)],
    );
  }

  /// A cell as the app keeps it: an empty one is null, never `''`, and a whole
  /// number is an int, though Google may send `1.765E12`.
  static Object? _cell(List<Object?> row, int column) =>
      switch (column < row.length ? row[column] : null) {
        '' => null,
        final double n when n == n.truncateToDouble() && n.abs() < 1e15 =>
          n.toInt(),
        final value => value,
      };
}

/// A tab's id and how many rows it has, the header included.
final class _Grid {
  _Grid(this.id, this.rowCount);

  final int id;
  int rowCount;
}
