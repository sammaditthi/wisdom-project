import 'package:flutter_test/flutter_test.dart';
import 'package:the_wisdom_project/data/datasources/api_client.dart';
import 'package:the_wisdom_project/data/sync/google_sheet_api.dart';
import 'package:the_wisdom_project/data/sync/sheet_api.dart';
import 'package:the_wisdom_project/data/sync/sync_record.dart';

import 'fake_google.dart';

// The R ids are the cases in docs/todo/notes/sheet-sync-tests.md.

const _tab = '_bookmarks';
const _at = 1765432101234;

void main() {
  late FakeGoogle google;
  late GoogleSheetApi api;

  setUp(() {
    google = FakeGoogle([_tab, '_notes']);
    api = _apiOf(google);
  });

  group('the index', () {
    test(
      'R1: counts rows from under the header, over blank and short rows',
      () async {
        google.tabs[_tab]!.rows
          ..[3] = ['a', _at, 'phone']
          ..[5] = ['b', _at + 1, 'laptop', true, 'x'];

        final index = await api.readIndex([_tab, '_notes']);

        expect(_entries(index, _tab), [
          (2, 'a', const SyncVersion(_at, 'phone')),
          (4, 'b', const SyncVersion(_at + 1, 'laptop')),
        ]);
        expect(index.tabs['_notes'], isEmpty);
        expect(google.kinds, ['index']);
      },
    );

    test('reads the layout version by its name in the meta tab', () async {
      google.tabs['_meta']!.rows
        ..[0] = ['something', 9]
        ..[1] = ['layout', 3];

      expect((await api.readIndex([_tab])).layout, 3);
    });

    test('a meta tab with no layout version fails, never a guess', () {
      google.tabs['_meta']!.rows[0] = [];

      expect(api.readIndex([_tab]), throwsFormatException);
    });

    test('R15: a data tab renamed by hand fails the read', () {
      google.tabs['Old'] = google.tabs.remove(_tab)!;

      expect(api.readIndex([_tab]), throwsA(isA<ApiStatusException>()));
    });

    test('R15: a header sorted into the data is no record', () async {
      google.tabs[_tab]!.rows
        ..[0] = ['a', _at, 'phone']
        ..[1] = [...FakeGoogle.header]
        ..[2] = ['b', _at, 'phone'];

      expect(_entries(await api.readIndex([_tab]), _tab), [
        (1, 'b', const SyncVersion(_at, 'phone')),
      ]);
    });

    test(
      'R15: a row with no readable time keeps its place, as the oldest',
      () async {
        google.tabs[_tab]!.rows
          ..[1] = ['a', 'yesterday', 'phone']
          ..[2] = ['b', null, 'phone']
          ..[3] = ['c', 12.5, 'phone'];

        expect(_entries(await api.readIndex([_tab]), _tab), [
          (0, 'a', const SyncVersion(0, 'phone')),
          (1, 'b', const SyncVersion(0, 'phone')),
          (2, 'c', const SyncVersion(0, 'phone')),
        ]);
      },
    );
  });

  group('reading rows', () {
    test(
      'asks for neighbours as one range, and tells the rows apart',
      () async {
        google.tabs[_tab]!.rows
          ..[1] = ['a', _at, 'phone', null, 'one']
          ..[2] = ['b', _at, 'phone', null, 'two']
          ..[9] = ['c', _at, 'phone', null, 'three'];
        google.tabs['_notes']!.rows[4] = ['n', _at, 'phone', null, 'note'];

        final got = await api.readRows({
          _tab: {8, 1, 0, 20},
          '_notes': {3},
        });

        expect(google.requests.single.url.queryParametersAll['ranges'], [
          "'_bookmarks'!2:3",
          "'_bookmarks'!10:10",
          "'_bookmarks'!22:22",
          "'_notes'!5:5",
        ]);
        expect(got[_tab]!.map((row, r) => MapEntry(row, r?.cells)), {
          0: ['one'],
          1: ['two'],
          8: ['three'],
          20: null,
        });
        expect(got['_notes']![3]!.id, 'n');
      },
    );

    test('R3: deleted as a checkbox value, or typed by hand', () async {
      google.tabs[_tab]!.rows
        ..[1] = ['a', _at, 'phone', true]
        ..[2] = ['b', _at, 'phone', 'TRUE']
        ..[3] = ['c', _at, 'phone', 'true ']
        ..[4] = ['d', _at, 'phone', false, 'kept']
        ..[5] = ['e', _at, 'phone', null, 'kept'];

      final got = (await api.readRows({
        _tab: {0, 1, 2, 3, 4},
      }))[_tab]!;

      expect(
        [for (final r in got.values) r!.deleted],
        [true, true, true, false, false],
      );
    });

    test('R20: a blank cell inside a row is null', () async {
      google.tabs[_tab]!.rows[1] = ['a', _at, 'phone', null, 1.0, null, 'pi'];

      final got = await api.readRows({
        _tab: {0},
      });

      expect(got[_tab]![0]!.cells, [1, null, 'pi']);
    });

    test('R8: 1,500 scattered rows still make a short URL', () async {
      final grid = google.tabs[_tab]!.rows;
      for (var row = 0; row < 3000; row++) {
        grid.add([]);
      }
      final wanted = {for (var i = 0; i < 1500; i++) i * 2};
      for (final row in wanted) {
        grid[row + 1] = ['r$row', _at, 'phone', null, row];
      }
      google.tabs['_notes']!.rows[4] = ['n', _at, 'phone', null, 'note'];
      final notes = {for (var i = 0; i < 150; i++) i * 2 + 3};

      final got = await api.readRows({_tab: wanted, '_notes': notes});

      final url = google.requests.single.url;
      expect(url.queryParametersAll['ranges']!.length, lessThanOrEqualTo(100));
      expect(url.toString().length, lessThan(6000));
      expect(got[_tab]!.keys.toSet(), wanted);
      expect(got[_tab]![2998]!.id, 'r2998');
      expect(got['_notes']!.keys.toSet(), notes);
      expect(got['_notes']![3]!.id, 'n');
    });

    test('R8: tabs share the limit on ranges', () async {
      // Under the limit for either tab, over it for both.
      final wanted = {for (var i = 0; i < 60; i++) i * 2};
      for (final tab in [_tab, '_notes']) {
        for (final row in wanted) {
          google.tabs[tab]!.rows[row + 1] = ['$tab$row', _at, 'phone'];
        }
      }

      final got = await api.readRows({_tab: wanted, '_notes': wanted});

      final url = google.requests.single.url;
      expect(url.queryParametersAll['ranges']!.length, lessThanOrEqualTo(100));
      for (final tab in [_tab, '_notes']) {
        expect(got[tab]!.map((row, r) => MapEntry(row, r?.id)), {
          for (final row in wanted) row: '$tab$row',
        });
      }
    });
  });

  group('writing', () {
    test(
      'puts each record on its row, after one read of the tabs\' ids',
      () async {
        await api.write(
          _write({
            _tab: {
              0: _record('a', cells: ['one', 7, null, true]),
              1: _record('b', cells: ['two']),
              5: _record('c', deleted: true),
            },
            '_notes': {
              2: _record('n', cells: ['note']),
            },
          }),
        );
        await api.write(
          _write({
            _tab: {2: _record('d')},
          }),
        );

        expect(google.tabs[_tab]!.rows.take(8), [
          FakeGoogle.header,
          ['a', _at, 'phone', null, 'one', 7, null, true],
          ['b', _at, 'phone', null, 'two'],
          ['d', _at, 'phone', null],
          <Object?>[],
          <Object?>[],
          ['c', _at, 'phone', true],
          <Object?>[],
        ]);
        expect(google.tabs['_notes']!.rows[3], [
          'n',
          _at,
          'phone',
          null,
          'note',
        ]);
        expect(google.tabs[_tab]!.rows, hasLength(1000));
        expect(google.kinds, ['tabs', 'write', 'write']);
      },
    );

    test(
      'R2: an id or a writer that looks like a number stays as it is',
      () async {
        final ids = ['0123', 'TRUE', '1e5'];
        await api.write(
          _write({
            _tab: {
              for (final (row, id) in ids.indexed) row: _record(id, writer: id),
            },
          }),
        );

        final expected = [for (final id in ids) (id, SyncVersion(_at, id))];
        final index = await api.readIndex([_tab]);
        expect([
          for (final e in index.tabs[_tab]!) (e.id, e.version),
        ], expected);
        final got = await api.readRows({
          _tab: {0, 1, 2},
        });
        expect([
          for (final r in got[_tab]!.values) (r!.id, r.version),
        ], expected);
      },
    );

    test('R4: a delete and a blanked row leave no old text', () async {
      for (final row in [1, 2]) {
        google.tabs[_tab]!.rows[row] = [
          'old$row',
          _at,
          'phone',
          null,
          'a long note',
          null,
          'more',
          'a link', //
        ];
      }

      await api.write(
        SheetWrite(
          records: {
            _tab: {0: _record('old1', deleted: true)},
          },
          blanks: {
            _tab: {1},
          },
        ),
      );

      final rows = google.tabs[_tab]!.rows;
      expect(rows[1], ['old1', _at, 'phone', true]);
      expect(rows[2].nonNulls, isEmpty);
    });

    test('R5: adds the rows a full tab lacks, in the same request', () async {
      google = FakeGoogle([_tab, '_notes'], rowCount: 3);
      api = _apiOf(google);

      await api.write(
        _write({
          _tab: {5: _record('a')},
          '_notes': {1: _record('n')},
        }),
      );
      expect(google.kinds, ['tabs', 'write']);
      expect(google.tabs[_tab]!.rows, hasLength(7));
      expect(google.tabs[_tab]!.rows.last.first, 'a');
      expect(google.tabs['_notes']!.rows, hasLength(3));

      // It counts the rows it added.
      await api.write(
        _write({
          _tab: {6: _record('b')},
        }),
      );
      expect(google.tabs[_tab]!.rows, hasLength(8));
    });

    test('R6: splits a first connect into parts of 2 MB or less', () async {
      final words = 'එවං මෙ සුතං ' * 42; // about 500 characters
      final long = 'දීඝනිකාය ' * 5000; // 45,000 characters
      await api.write(
        _write({
          _tab: {
            for (var i = 0; i < 2000; i++) i: _record('h$i', cells: [words]),
          },
          '_notes': {
            for (var i = 0; i < 60; i++) i: _record('n$i', cells: [long]),
          },
        }),
      );

      final writes = google.requests.where(
        (r) => FakeGoogle.kindOf(r) == 'write',
      );
      expect(writes.length, greaterThan(1));
      for (final request in writes) {
        expect(request.bodyBytes.length, lessThanOrEqualTo(2000000));
      }
      // Nearly full parts, not one per record.
      final bytes = writes.fold(0, (sum, r) => sum + r.bodyBytes.length);
      expect(writes.length, lessThanOrEqualTo(bytes ~/ 1800000 + 1));

      final bookmarks = google.tabs[_tab]!.rows;
      expect(bookmarks, hasLength(2001));
      expect(
        [for (final row in bookmarks.skip(1)) (row[0], row[4])],
        [for (var i = 0; i < 2000; i++) ('h$i', words)],
      );
      expect(
        [
          for (final row in google.tabs['_notes']!.rows.skip(1).take(60))
            (row[0], row[4]),
        ],
        [for (var i = 0; i < 60; i++) ('n$i', long)],
      );
    });

    test('R17: text comes back exactly as written', () async {
      const texts = [
        'ක්‍ෂ ඤ්‍ජ බ්‍රහ්මජාල සූත්‍රය', // joined by ZWJ
        '👨‍👩‍👧 🙏🏽',
        'one\r\ntwo\nthree',
        '=1+1',
        '+94',
        "'quoted",
        ' spaces ',
        '0123',
        'TRUE',
      ];
      await api.write(
        _write({
          _tab: {0: _record('a', cells: texts)},
        }),
      );

      final got = await api.readRows({
        _tab: {0},
      });
      expect(got[_tab]![0]!.cells, texts);
    });

    test(
      'a tab made again by hand, or short of rows, heals on the next write',
      () async {
        await api.write(
          _write({
            _tab: {0: _record('a')},
          }),
        );
        google.tabs[_tab]!
          ..id = 999
          ..rows.length = 2;
        final write = _write({
          _tab: {4: _record('b')},
        });

        await expectLater(api.write(write), throwsA(isA<ApiStatusException>()));
        await api.write(write);

        expect(google.tabs[_tab]!.rows[5].first, 'b');
        expect(google.kinds, ['tabs', 'write', 'write', 'tabs', 'write']);
      },
    );

    test('a tab gone from the sheet fails the write', () {
      google.tabs.remove(_tab);

      expect(
        api.write(
          _write({
            _tab: {0: _record('a')},
          }),
        ),
        throwsStateError,
      );
    });
  });

  group('when Google refuses', () {
    final write = _write({
      _tab: {0: _record('a')},
    });

    test('R9: over the limit fails the write, left to the scheduler', () async {
      google.refuse = (request) => FakeGoogle.kindOf(request) == 'write'
          ? FakeGoogle.error(429, 'RESOURCE_EXHAUSTED', 'Quota exceeded')
          : null;

      await expectLater(api.write(write), _failsWithStatus(429));
      expect(google.kinds, ['tabs', 'write']);
    });

    test(
      'R10: an expired token is renewed once, and the call goes on',
      () async {
        google.tokens
          ..clear()
          ..add('token-2');
        final asked = <String?>[];
        api = _apiOf(
          google,
          token: ({rejected}) async {
            asked.add(rejected);
            return rejected == null ? 'token-1' : 'token-2';
          },
        );

        expect((await api.readIndex([_tab])).layout, 1);
        expect(asked, [null, 'token-1']);
        expect(google.kinds, ['index', 'index']);
      },
    );

    test(
      'R10: a new token that needs a tap asks the person to reconnect',
      () async {
        google.tokens.clear();
        api = _apiOf(
          google,
          token: ({rejected}) async => rejected == null
              ? 'token-1'
              : throw const SyncNeedsPerson(PersonStep.reconnect),
        );

        await expectLater(
          api.readIndex([_tab]),
          _needsPerson(PersonStep.reconnect),
        );
        expect(google.kinds, ['index']);
      },
    );

    test(
      'R11: a new token refused too asks to reconnect, with no loop',
      () async {
        google.tokens.clear();

        await expectLater(
          api.readIndex([_tab]),
          _needsPerson(PersonStep.reconnect),
        );
        expect(google.kinds, ['index', 'index']);
      },
    );

    test('R11: no permission for the sheet asks to reconnect', () {
      google.refuse = (_) => FakeGoogle.error(
        403,
        'PERMISSION_DENIED',
        'The caller does not have permission',
      );

      expect(api.write(write), _needsPerson(PersonStep.reconnect));
    });

    test('R19: a full Drive says so', () {
      // As Drive words it; the Sheets API's own answer is still to be seen.
      google.refuse = (request) => FakeGoogle.kindOf(request) != 'write'
          ? null
          : FakeGoogle.json(403, {
              'error': {
                'errors': [
                  {
                    'domain': 'global',
                    'message':
                        "The user's Drive storage quota has been exceeded.",
                    'reason': 'storageQuotaExceeded',
                  },
                ],
                'code': 403,
                'message': "The user's Drive storage quota has been exceeded.",
              },
            });

      expect(api.write(write), _needsPerson(PersonStep.freeDriveSpace));
    });

    test('any other 403 is left to the scheduler', () {
      google.refuse = (_) => FakeGoogle.json(403, {
        'error': {
          'errors': [
            {'domain': 'usageLimits', 'reason': 'userRateLimitExceeded'},
          ],
          'code': 403,
          'message': 'User Rate Limit Exceeded',
        },
      });

      expect(api.readIndex([_tab]), _failsWithStatus(403));
    });
  });
}

Matcher _needsPerson(PersonStep step) =>
    throwsA(isA<SyncNeedsPerson>().having((e) => e.step, 'step', step));

Matcher _failsWithStatus(int code) => throwsA(
  isA<ApiStatusException>().having((e) => e.statusCode, 'status', code),
);

SheetWrite _write(Map<String, Map<int, SyncRecord>> records) =>
    SheetWrite(records: records, blanks: const {});

SyncRecord _record(
  String id, {
  String writer = 'phone',
  bool deleted = false,
  List<Object?> cells = const [],
}) => SyncRecord(
  id: id,
  version: SyncVersion(_at, writer),
  deleted: deleted,
  cells: cells,
);

GoogleSheetApi _apiOf(FakeGoogle google, {AccessToken? token}) =>
    GoogleSheetApi(
      spreadsheetId: 'sheet',
      token: token ?? ({rejected}) async => 'token-1',
      client: google.client,
    );

List<(int, String, SyncVersion)> _entries(SheetIndex index, String tab) => [
  for (final e in index.tabs[tab]!) (e.row, e.id, e.version),
];
