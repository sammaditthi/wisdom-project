import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// One Google spreadsheet behind the Sheets API, as far as `GoogleSheetApi`
/// uses it. It answers real HTTP requests, and is as strict as Google: what
/// Google rejects, it rejects. What it takes on trust about Google is listed
/// in `docs/todo/notes/sheet-sync-tests.md`, *What the fake takes on trust*.
class FakeGoogle {
  /// [tabs] are the data tabs. Each gets its header row, and `_meta` the
  /// layout version.
  FakeGoogle(Iterable<String> tabs, {int rowCount = 1000}) {
    for (final (index, title) in ['_meta', ...tabs].indexed) {
      this.tabs[title] = GoogleTab(700 + index, rowCount);
    }
    for (final title in tabs) {
      this.tabs[title]!.rows[0] = [...header];
    }
    layout = 1;
  }

  static const header = ['id', 'updatedAt', 'writer', 'deleted'];

  static const maxCellLength = 50000;
  static const maxBodyBytes = 10485760;
  static const maxUrlLength = 8192;

  final tabs = <String, GoogleTab>{};

  set layout(int version) => tabs['_meta']!.rows[0] = ['layout', version];

  /// Every request received, in order, those refused included.
  final requests = <http.Request>[];

  /// The access tokens it accepts.
  final tokens = {'token-1'};

  /// When this answers, its response is sent and the sheet isn't touched.
  http.Response? Function(http.Request request)? refuse;

  /// Answers each request at once.
  http.Client get client => MockClient((request) async => answer(request));

  /// `index`, `rows`, `write`, or `tabs` for the read of the tabs' ids.
  static String kindOf(http.Request request) {
    final path = request.url.path;
    if (path.endsWith(':batchUpdate')) return 'write';
    if (!path.endsWith('/values:batchGet')) return 'tabs';
    final ranges = request.url.queryParametersAll['ranges'] ?? const [];
    return ranges.any((r) => r.startsWith("'_meta'")) ? 'index' : 'rows';
  }

  List<String> get kinds => [for (final r in requests) kindOf(r)];

  http.Response answer(http.Request request) {
    requests.add(request);
    if (refuse?.call(request) case final response?) return response;
    try {
      if (!tokens.contains(
        request.headers['Authorization']?.replaceFirst('Bearer ', ''),
      )) {
        throw const _Refusal(
          401,
          'UNAUTHENTICATED',
          'Request had invalid authentication credentials.',
        );
      }
      if (request.url.toString().length > maxUrlLength) {
        throw const _Refusal(414, 'INVALID_ARGUMENT', 'URL too long');
      }
      if (request.bodyBytes.length > maxBodyBytes) {
        throw const _Refusal.badRequest(
          'Request payload size exceeds the limit: $maxBodyBytes bytes.',
        );
      }
      if (request.method == 'POST' &&
          request.headers['Content-Type']?.startsWith('application/json') !=
              true) {
        throw const _Refusal.badRequest('The body must be sent as JSON.');
      }
      return json(200, switch ((request.method, kindOf(request))) {
        ('GET', 'index' || 'rows') => _batchGet(request.url),
        ('GET', 'tabs') => _properties(request.url),
        ('POST', 'write') => _batchUpdate(
          jsonDecode(utf8.decode(request.bodyBytes)) as Map<String, dynamic>,
        ),
        _ => throw const _Refusal(404, 'NOT_FOUND', 'No such call'),
      });
    } on _Refusal catch (refusal) {
      return error(refusal.code, refusal.status, refusal.message);
    }
  }

  /// UTF-8 bytes, as Google sends them.
  static http.Response json(int code, Object? body) => http.Response.bytes(
    utf8.encode(jsonEncode(body)),
    code,
    headers: {'content-type': 'application/json; charset=UTF-8'},
  );

  static http.Response error(int code, String status, String message) =>
      json(code, {
        'error': {'code': code, 'message': message, 'status': status},
      });

  Map<String, Object?> _batchGet(Uri url) {
    final query = url.queryParametersAll;
    final formatted = query['valueRenderOption']?.single != 'UNFORMATTED_VALUE';
    return {
      'spreadsheetId': 'sheet',
      'valueRanges': [
        for (final range in query['ranges']!) _values(range, formatted),
      ],
    };
  }

  static final _a1 = RegExp(
    r"^'((?:[^']|'')+)'(?:!([A-Z]*)(\d*):([A-Z]*)(\d*))?$",
  );

  /// One range's values. Empty cells at the end of a row and empty rows at the
  /// end are left out, and so is `values` when nothing is left.
  Map<String, Object?> _values(String range, bool formatted) {
    final match = _a1.firstMatch(range);
    final tab = tabs[match?[1]?.replaceAll("''", "'")];
    if (match == null || tab == null) {
      throw _Refusal.badRequest('Unable to parse range: $range');
    }
    int? number(int group) => int.tryParse(match[group] ?? '');
    final firstRow = (number(3) ?? 1) - 1;
    final endRow = number(5) ?? tab.rows.length;
    if (firstRow >= tab.rows.length) {
      throw _Refusal.badRequest(
        'Range ($range) exceeds grid limits. Max rows: ${tab.rows.length}',
      );
    }
    final firstColumn = _column(match[2]) ?? 0;
    final lastColumn = _column(match[4]);

    final values = [
      for (final row in tab.rows.take(endRow).skip(firstRow))
        _withoutEnd([
          for (final (column, value) in row.indexed)
            if (column >= firstColumn &&
                (lastColumn == null || column <= lastColumn))
              formatted ? _shown(value) : value ?? '',
        ], (cell) => cell == ''),
    ];
    _withoutEnd(values, (row) => row.isEmpty);
    return {
      'range': range,
      'majorDimension': 'ROWS',
      if (values.isNotEmpty) 'values': values,
    };
  }

  /// A cell as a person sees it, what Google sends unless asked otherwise.
  static Object _shown(Object? value) => switch (value) {
    null => '',
    true => 'TRUE',
    false => 'FALSE',
    final num n => n.toStringAsFixed(0),
    _ => value,
  };

  static int? _column(String? letters) => letters == null || letters.isEmpty
      ? null
      : letters.codeUnits.fold(0, (n, c) => n * 26 + c - 64) - 1;

  static List<T> _withoutEnd<T>(List<T> list, bool Function(T) isEmpty) {
    while (list.isNotEmpty && isEmpty(list.last)) {
      list.removeLast();
    }
    return list;
  }

  Map<String, Object?> _properties(Uri url) => {
    'sheets': [
      // A chart the person put on a tab of its own has no grid.
      {
        'properties': {'sheetId': 1, 'title': 'Chart1'},
      },
      for (final MapEntry(key: title, value: tab) in tabs.entries)
        {
          'properties': {
            'sheetId': tab.id,
            'title': title,
            'gridProperties': {'rowCount': tab.rows.length, 'columnCount': 26},
          },
        },
    ],
  };

  /// All of it or, when one request is wrong, none.
  Map<String, Object?> _batchUpdate(Map<String, dynamic> body) {
    final changed = {
      for (final tab in tabs.values)
        tab.id: [
          for (final row in tab.rows) [...row],
        ],
    };
    List<List<Object?>> rowsOf(Object? id) =>
        changed[id] ?? (throw _Refusal.badRequest('No grid with id: $id'));

    final requests = body['requests'] as List;
    for (final request in requests.cast<Map<String, dynamic>>()) {
      switch (request) {
        case {
          'appendDimension': {
            'sheetId': final Object? id,
            'dimension': 'ROWS',
            'length': final int length,
          },
        }:
          final rows = rowsOf(id);
          for (var i = 0; i < length; i++) {
            rows.add([]);
          }
        case {'updateCells': final Map<String, dynamic> update}:
          _updateCells(update, rowsOf);
        default:
          throw _Refusal.badRequest('Invalid request: ${request.keys}');
      }
    }

    for (final tab in tabs.values) {
      tab.rows = changed[tab.id]!;
    }
    return {
      'spreadsheetId': 'sheet',
      'replies': [for (final _ in requests) const <String, Object?>{}],
    };
  }

  /// Sets every cell in the range, and clears those `rows` doesn't reach. A
  /// range without columns covers the whole row.
  static void _updateCells(
    Map<String, dynamic> update,
    List<List<Object?>> Function(Object? id) rowsOf,
  ) {
    if (update['fields'] != 'userEnteredValue') {
      throw const _Refusal.badRequest(
        'At least one field must be listed in \'fields\'.',
      );
    }
    final range = update['range'] as Map<String, dynamic>;
    final rows = rowsOf(range['sheetId']);
    final start = range['startRowIndex'] as int;
    final end = range['endRowIndex'] as int;
    final data = (update['rows'] as List? ?? const [])
        .cast<Map<String, dynamic>>();
    if (end > rows.length) {
      throw _Refusal.badRequest(
        'Range exceeds grid limits. Max rows: ${rows.length}',
      );
    }
    if (data.length > end - start) {
      throw const _Refusal.badRequest('More rows than the range holds.');
    }
    final firstColumn = range['startColumnIndex'] as int? ?? 0;
    final endColumn = range['endColumnIndex'] as int?;
    for (var row = start; row < end; row++) {
      final cells = row - start < data.length
          ? (data[row - start]['values'] as List? ?? const [])
          : const [];
      final old = rows[row];
      rows[row] = [
        for (var i = 0; i < firstColumn; i++) i < old.length ? old[i] : null,
        for (final cell in cells.cast<Map<String, dynamic>>())
          _entered(cell['userEnteredValue'] as Map<String, dynamic>?),
        if (endColumn != null) ...old.skip(endColumn),
      ];
    }
  }

  /// Google keeps every number as a double.
  static Object? _entered(Map<String, dynamic>? value) => switch (value) {
    null => null,
    {'numberValue': final num n} => n.toDouble(),
    {'boolValue': final bool b} => b,
    {'stringValue': ''} => null,
    {'stringValue': final String text} =>
      text.length <= maxCellLength
          ? text
          : throw const _Refusal.badRequest(
              'Your input contains more than the maximum of $maxCellLength '
              'characters in a single cell.',
            ),
    _ => throw _Refusal.badRequest('Invalid value: $value'),
  };
}

/// A tab's grid, its header row included. An empty cell is null or missing.
class GoogleTab {
  GoogleTab(this.id, int rowCount)
    : rows = List.generate(rowCount, (_) => <Object?>[]);

  int id;
  List<List<Object?>> rows;
}

final class _Refusal implements Exception {
  const _Refusal(this.code, this.status, this.message);
  const _Refusal.badRequest(this.message)
    : code = 400,
      status = 'INVALID_ARGUMENT';

  final int code;
  final String status;
  final String message;
}
