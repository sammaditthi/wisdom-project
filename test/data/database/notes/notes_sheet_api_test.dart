import 'package:flutter_test/flutter_test.dart';
import 'package:the_wisdom_project/data/database/notes/notes_sheet_api.dart';
import 'package:the_wisdom_project/data/database/notes/notes_tables.dart';
import 'package:the_wisdom_project/data/repositories/navigation_tree_repository_impl.dart';
import 'package:the_wisdom_project/data/sync/google_sheet_api.dart';
import 'package:the_wisdom_project/data/sync/sheet_api.dart';
import 'package:the_wisdom_project/data/sync/sync_record.dart';

import '../../../helpers/real_tree.dart';
import '../../sync/fake_google.dart';

// A bookmark's row on the sheet, with the canon's real tree behind it. The
// sync's own steps run through this class in
// `test/data/sync/sheet_sync_test.dart`.

const _tab = '_bookmarks';

/// What the sheet's columns are called, from the left.
const _headings = [
  'id',
  'updatedAt',
  'writer',
  'deleted',
  'created',
  'nodeKey',
  'canon',
  'date',
  'sutta',
  'path',
  'link',
  'tipitaka.lk',
];

const _version = SyncVersion(1765000000000, 'phone');

/// 17 November 2026, 6 pm, wherever this runs.
final _created = DateTime(2026, 11, 17, 18).millisecondsSinceEpoch;

/// The Brahmajālasutta's bookmark, as `notes.db` holds it.
SyncRecord _bookmark({Object? created, String nodeKey = 'dn-1-1'}) =>
    SyncRecord(
      id: 'b1',
      version: _version,
      deleted: false,
      cells: [created ?? _created, nodeKey, '2026-10-19'],
    );

/// A table whose records have a place in the text, as highlights will.
const _placesTable = NotesTable(
  name: 'places',
  tab: _tab,
  dateColumn: 'created',
  columns: [
    ('created', 'INTEGER'),
    ('node_key', 'TEXT'),
    ('from_entry', 'TEXT'),
    ('lang', 'TEXT'),
    ('canon', 'TEXT'),
  ],
  sheetColumns: [
    ('created', 'created'),
    ('nodeKey', 'node_key'),
    ('from', 'from_entry'),
    ('lang', 'lang'),
    ('canon', 'canon'),
    ('link', null),
    ('tipitaka.lk', null),
  ],
);

/// A paragraph of the Brahmajālasutta, in [_placesTable].
SyncRecord _place({
  String nodeKey = 'dn-1-1',
  String? from = '0.6',
  String? lang = 'pi',
}) => SyncRecord(
  id: 'p1',
  version: _version,
  deleted: false,
  cells: [_created, nodeKey, from, lang, '2026-10-19'],
);

void main() {
  late FakeGoogle google;
  late SheetApi sheet;

  SheetApi sheetOf(List<NotesTable> tables, {int treeFailures = 0}) =>
      NotesSheetApi(
        GoogleSheetApi(
          spreadsheetId: 'sheet',
          token: ({rejected}) async => 'token-1',
          client: google.client,
        ),
        tables,
        tree: NavigationTreeRepositoryImpl(RealTree(failures: treeFailures)),
        linkBaseUrl: 'https://sammaditthi.net',
      );

  setUp(() {
    google = FakeGoogle([_tab]);
    sheet = sheetOf(notesTables);
  });

  Future<void> write(SyncRecord record, {SheetApi? to}) => (to ?? sheet).write(
    SheetWrite(
      records: {
        _tab: {0: record},
      },
      blanks: const {},
    ),
  );

  /// The first row under the header, by heading, its empty cells left out.
  Map<String, Object?> row() => {
    for (final (i, value) in google.tabs[_tab]!.rows[1].indexed)
      if (value != null) _headings[i]: value,
  };

  Future<SyncRecord?> readBack({SheetApi? from}) async =>
      (await (from ?? sheet).readRows({
        _tab: {0},
      }))[_tab]![0];

  group('written', () {
    test('a sutta: the bookmark, then what a person reads', () async {
      await write(_bookmark());

      expect(row(), {
        'id': 'b1',
        'updatedAt': 1765000000000,
        'writer': 'phone',
        'created': _created,
        'nodeKey': 'dn-1-1',
        'canon': '2026-10-19',
        'date': 46343.75,
        // Pali names in plain letters, which a search can find.
        'sutta': 'බ්රහ්මජාලසුත්තං',
        'path': 'සුත්තපිටක › දීඝනිකාය › සීලක්ඛන්ධවග්ගො',
        'link': 'https://sammaditthi.net/tipitaka/dn-1-1',
        'tipitaka.lk': 'https://tipitaka.lk/dn-1-1',
      });
    });

    test('a read mark: its status, and the date it was set', () async {
      google = FakeGoogle(['_reading']);
      await sheetOf(notesTables).write(
        SheetWrite(
          records: {
            '_reading': {
              0: SyncRecord(
                id: 'dn-1',
                version: _version,
                deleted: false,
                cells: ['dn-1', 'later', _created, '2026-10-19'],
              ),
            },
          },
          blanks: const {},
        ),
      );

      expect(google.tabs['_reading']!.rows[1], [
        ...['dn-1', 1765000000000, 'phone', null],
        ...['dn-1', 'later', _created, '2026-10-19'],
        46343.75,
        'සීලක්ඛන්ධවග්ගො',
        'සුත්තපිටක › දීඝනිකාය',
        'https://sammaditthi.net/tipitaka/dn-1',
        'https://tipitaka.lk/dn-1',
      ]);
    });

    test('a short sutta that shares a page links to that page', () async {
      await write(_bookmark(nodeKey: 'sn-1-1-1-3'));

      expect(
        row()['link'],
        'https://sammaditthi.net/tipitaka/sn-1-1-1-2#sn-1-1-1-3',
      );
      // Every sutta has an address of its own there.
      expect(row()['tipitaka.lk'], 'https://tipitaka.lk/sn-1-1-1-3');
    });

    test('a pitaka has nothing above it, so no path', () async {
      await write(_bookmark(nodeKey: 'anya'));

      expect(row()['sutta'], isNotNull);
      expect(row(), isNot(contains('path')));
    });

    test('the date is the day it was here, not in UTC', () async {
      // An hour that is another day in UTC on one side of it or the other.
      for (final (local, date) in [
        (DateTime(2026, 12, 1, 0, 30), 46357 + 0.5 / 24),
        (DateTime(2026, 11, 30, 23, 30), 46356 + 23.5 / 24),
      ]) {
        await write(_bookmark(created: local.millisecondsSinceEpoch));

        expect(row()['date'], closeTo(date, 1e-6));
      }
    });

    test(
      'a sutta this app doesn\'t know keeps its bookmark, unnamed',
      () async {
        await write(_bookmark(nodeKey: 'dn-99-1'));

        expect(row(), containsPair('nodeKey', 'dn-99-1'));
        expect(row(), containsPair('canon', '2026-10-19'));
        for (final heading in ['sutta', 'path', 'link', 'tipitaka.lk']) {
          expect(row(), isNot(contains(heading)));
        }
      },
    );

    test('a created changed by hand leaves the date blank', () async {
      // Text, and a number too big to be a date.
      for (final created in ['last week', 10000000000000000]) {
        await write(_bookmark(created: created));

        expect(row(), containsPair('created', created));
        expect(row(), isNot(contains('date')));
        expect(row(), contains('sutta'));
      }
    });

    test('a delete clears the row, names and links too', () async {
      await write(_bookmark());
      // Even one that still held its text would leave none.
      await write(
        SyncRecord(
          id: 'b1',
          version: _version,
          deleted: true,
          cells: _bookmark().cells,
        ),
      );

      expect(row(), {
        'id': 'b1',
        'updatedAt': 1765000000000,
        'writer': 'phone',
        'deleted': true,
      });
    });

    test('a row to blank is blanked', () async {
      await write(_bookmark());
      await sheet.write(
        const SheetWrite(
          records: {},
          blanks: {
            _tab: {0},
          },
        ),
      );

      expect(row(), isEmpty);
    });
  });

  // No table has these columns until highlights are built.
  group('a record with a place in the text', () {
    late SheetApi sheet;
    setUp(() => sheet = sheetOf([_placesTable]));

    /// The two links, the last cells of the row.
    List<Object?> links() => google.tabs[_tab]!.rows[1].sublist(9);

    test('links to its paragraph, on the side it was picked', () async {
      await write(_place(), to: sheet);
      expect(links(), [
        'https://sammaditthi.net/tipitaka/dn-1-1?e=0.6',
        'https://tipitaka.lk/dn-1-1/0-6/pali',
      ]);

      await write(_place(lang: 'si'), to: sheet);
      expect(links().last, 'https://tipitaka.lk/dn-1-1/0-6/sinh');
    });

    test('in a short sutta that shares a page links to that page', () async {
      await write(_place(nodeKey: 'sn-1-1-1-3'), to: sheet);

      expect(links(), [
        'https://sammaditthi.net/tipitaka/sn-1-1-1-2?e=0.6#sn-1-1-1-3',
        'https://tipitaka.lk/sn-1-1-1-3/0-6/pali',
      ]);
    });

    test('for a whole sutta keeps its paragraph blank', () async {
      final whole = _place(from: null, lang: null);
      await write(whole, to: sheet);

      expect((await readBack(from: sheet))!.cells, whole.cells);
    });
  });

  group('when the tree can\'t load', () {
    test('nothing is written, and the next try writes it all', () async {
      final sheet = sheetOf(notesTables, treeFailures: 1);

      await expectLater(write(_bookmark(), to: sheet), throwsStateError);
      expect(row(), isEmpty);

      await write(_bookmark(), to: sheet);
      expect(row(), contains('sutta'));
    });

    test('a delete, which names nothing, still goes out', () async {
      await write(
        const SyncRecord(
          id: 'b1',
          version: _version,
          deleted: true,
          cells: [null, null, null],
        ),
        to: sheetOf(notesTables, treeFailures: 1),
      );

      expect(row(), containsPair('deleted', true));
    });
  });

  group('read back', () {
    test('a bookmark is what was written, with nothing for people', () async {
      final written = _bookmark();
      await write(written);

      final read = await readBack();

      expect(read!.id, 'b1');
      expect(read.version, _version);
      expect(read.deleted, isFalse);
      expect(read.cells, written.cells);
    });

    test('a delete is still one', () async {
      await write(
        const SyncRecord(
          id: 'b1',
          version: _version,
          deleted: true,
          cells: [null, null, null],
        ),
      );

      final read = await readBack();

      expect(read!.deleted, isTrue);
      expect(read.cells, everyElement(isNull));
    });

    test('a blank row holds no record', () async {
      expect(await readBack(), isNull);
    });

    test('a column added later, right of those for people, is found', () async {
      // As a later version of the app would add one.
      final table = NotesTable(
        name: bookmarksTable.name,
        tab: _tab,
        dateColumn: bookmarksTable.dateColumn,
        columns: [...bookmarksTable.columns, ('colour', 'TEXT')],
        sheetColumns: [...bookmarksTable.sheetColumns, ('colour', 'colour')],
      );
      final sheet = sheetOf([table]);
      final cells = [..._bookmark().cells, 'green'];
      await write(
        SyncRecord(id: 'b1', version: _version, deleted: false, cells: cells),
        to: sheet,
      );

      // Past the last heading of today's.
      expect(google.tabs[_tab]!.rows[1][_headings.length], 'green');
      expect((await readBack(from: sheet))!.cells, cells);
      // Today's app reads the same row without it.
      expect((await readBack())!.cells, _bookmark().cells);
    });

    test('a column left off the sheet\'s list is refused at once', () {
      final table = NotesTable(
        name: bookmarksTable.name,
        tab: _tab,
        dateColumn: bookmarksTable.dateColumn,
        columns: [...bookmarksTable.columns, ('colour', 'TEXT')],
        sheetColumns: bookmarksTable.sheetColumns,
      );

      expect(() => sheetOf([table]), throwsAssertionError);
    });
  });
}
