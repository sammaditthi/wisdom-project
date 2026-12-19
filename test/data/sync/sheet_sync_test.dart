import 'dart:async';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:the_wisdom_project/data/database/notes/notes_database.dart';
import 'package:the_wisdom_project/data/database/notes/notes_sheet_api.dart';
import 'package:the_wisdom_project/data/database/notes/notes_sync_store.dart';
import 'package:the_wisdom_project/data/database/notes/notes_tables.dart';
import 'package:the_wisdom_project/data/datasources/api_client.dart';
import 'package:the_wisdom_project/data/repositories/navigation_tree_repository_impl.dart';
import 'package:the_wisdom_project/data/sync/google_sheet_api.dart';
import 'package:the_wisdom_project/data/sync/sheet_api.dart';
import 'package:the_wisdom_project/data/sync/sheet_sync.dart';
import 'package:the_wisdom_project/data/sync/sync_record.dart';
import 'package:the_wisdom_project/data/sync/sync_store.dart';

import '../../helpers/real_tree.dart';
import 'fake_google.dart';
import 'fake_sheet.dart';
import 'memory_sync_store.dart';

// Fixed steps through what the random runs can't pin down: what one pass
// sends, and what it does when the sheet isn't what it expects. Run on the
// tests' own database and on the study space's `notes.db`, each with a sheet in
// memory and with the fake Google behind the real `GoogleSheetApi`. `notes.db`
// reaches Google through `NotesSheetApi`, as the app will.

const _tab = '_bookmarks';

/// A bookmark's columns, in the sheet's order.
const _values = <String, Object?>{
  'created': 1765000000000,
  'node_key': 'dn-1-1',
  'from_entry': '0.6',
  'lang': 'pi',
  'words': 'එවං මෙ සුතං',
  'canon': '2026-10-19',
};

void main() {
  // Each device has a database of its own.
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  tearDownAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = false);

  for (final (database, open, google) in [
    ('in memory', _openInMemory, _GoogleSheet.new),
    ('on notes.db', _openNotesDb, _NotesGoogleSheet.new),
  ]) {
    group('$database:', () => _steps(open, FakeSheet.new));
    group('$database, over Google:', () => _steps(open, google));
  }
}

/// The fake Google, with each request held until a step lands it.
class _GoogleSheet implements TestSheet {
  _GoogleSheet(Iterable<String> tabs) : _google = FakeGoogle(tabs);

  final FakeGoogle _google;

  @override
  final pending = <PendingRequest>[];

  @override
  final sent = <String>[];

  @override
  set layout(int version) => _google.layout = version;

  @override
  SheetApi clientFor(String device) => GoogleSheetApi(
    spreadsheetId: 'sheet',
    token: ({rejected}) async => 'token-1',
    client: MockClient((request) {
      final kind = FakeGoogle.kindOf(request);
      // The tabs' ids don't change here, so it doesn't matter when they're
      // read.
      if (kind == 'tabs') return Future.value(_google.answer(request));
      final done = Completer<Object?>();
      sent.add(kind);
      pending.add(PendingRequest(device, (_) => _google.answer(request), done));
      return done.future.then((response) => response as http.Response);
    }),
  );

  @override
  SheetRows get rows => {
    for (final MapEntry(key: title, value: tab) in _google.tabs.entries)
      if (title != '_meta') title: _records(tab.rows),
  };

  /// The records under the header, up to the last one.
  static List<SyncRecord?> _records(List<List<Object?>> grid) {
    final end = grid.lastIndexWhere((row) => row.nonNulls.isNotEmpty) + 1;
    return [
      for (final row in grid.take(end).skip(1))
        if (row.nonNulls.isEmpty)
          null
        else
          SyncRecord(
            id: row[0]! as String,
            version: SyncVersion((row[1]! as num).toInt(), row[2]! as String),
            deleted: row[3] == true,
            cells: row.sublist(4),
          ),
    ];
  }

  @override
  Map<String, List<List<Object?>>> snapshot() => {
    for (final MapEntry(key: title, value: tab) in _google.tabs.entries)
      title: [...tab.rows],
  };

  @override
  void restore(Map<String, List<List<Object?>>> snapshot) {
    for (final MapEntry(key: title, value: rows) in snapshot.entries) {
      _google.tabs[title]!.rows = [...rows];
    }
  }
}

/// The same, with the columns for people that a `notes.db` row gets.
class _NotesGoogleSheet extends _GoogleSheet {
  _NotesGoogleSheet(super.tabs);

  @override
  SheetApi clientFor(String device) => NotesSheetApi(
    super.clientFor(device),
    notesTables,
    tree: NavigationTreeRepositoryImpl(RealTree()),
    linkBaseUrl: 'https://sammaditthi.net',
  );
}

/// A device's database, and the edit a tap in the app makes to it.
typedef _Database = ({
  SyncStore store,
  Future<void> Function(
    String id, {
    required String writer,
    required int now,
    required bool deleted,
  })
  edit,
});

_Database _openInMemory() {
  final store = MemorySyncStore();
  return (
    store: store,
    edit: (id, {required writer, required now, required deleted}) => store.edit(
      _tab,
      id,
      writer: writer,
      now: now,
      deleted: deleted,
      cells: _values.values.toList(),
    ),
  );
}

/// Stamps its edits with the real clock, not `now`.
_Database _openNotesDb() {
  final db = NotesDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  return (
    store: NotesSyncStore(db, notesTables),
    edit: (id, {required writer, required now, required deleted}) =>
        db.saveEdit(
          bookmarksTable,
          id,
          writer: writer,
          deleted: deleted,
          values: deleted ? const {} : _values,
        ),
  );
}

void _steps(
  _Database Function() open,
  TestSheet Function(Iterable<String> tabs) newSheet,
) {
  test('a new record costs the index and a write; then the index alone', () {
    fakeAsync((async) {
      final sheet = newSheet([_tab]);
      final phone = _Device(async, open(), 'phone', sheet)..edit('h1');

      expect(_syncNow(phone, sheet, async), SyncOutcome.done);
      expect(sheet.sent, ['index', 'write']);
      expect(phone.hasUnsent, isFalse);

      sheet.sent.clear();
      _syncNow(phone, sheet, async);
      expect(sheet.sent, ['index']);
    });
  });

  test('a fresh install fetches what the sheet holds and writes nothing', () {
    fakeAsync((async) {
      final sheet = newSheet([_tab]);
      final phone = _Device(async, open(), 'phone', sheet)
        ..edit('h1')
        ..edit('h2');
      _syncNow(phone, sheet, async);

      final laptop = _Device(async, open(), 'laptop', sheet);
      sheet.sent.clear();
      _syncNow(laptop, sheet, async);

      expect(sheet.sent, ['index', 'rows']);
      expect(laptop.records.keys, unorderedEquals(['h1', 'h2']));
      expect(laptop.records['h1']!.cells, _values.values);
      expect(laptop.hasUnsent, isFalse);
    });
  });

  test('a tab the index lacks stops the pass before it writes', () {
    fakeAsync((async) {
      final sheet = newSheet([_tab]);
      final phone = _Device(
        async,
        open(),
        'phone',
        sheet,
        tabs: [_tab, '_notes'],
      )..edit('h1');

      final run = _start(phone, async);
      _landAll(sheet, async);

      // The sync's own check, or Google refusing the range.
      expect(run.error, anyOf(isA<StateError>(), isA<ApiStatusException>()));
      expect(sheet.sent, ['index']);
      expect(phone.hasUnsent, isTrue);
    });
  });

  test('a sheet from a newer app is left alone, and the edits wait', () {
    fakeAsync((async) {
      final sheet = newSheet([_tab])..layout = 2;
      final phone = _Device(async, open(), 'phone', sheet)..edit('h1');

      expect(_syncNow(phone, sheet, async), SyncOutcome.newerLayout);
      expect(sheet.sent, ['index']);
      expect(sheet.rows[_tab], isEmpty);
      expect(phone.hasUnsent, isTrue);
    });
  });

  test('a sync asked for during a pass sends the edit made meanwhile', () {
    fakeAsync((async) {
      final sheet = newSheet([_tab]);
      final phone = _Device(async, open(), 'phone', sheet)..edit('h1');

      final first = _start(phone, async);
      _land(sheet, async, 'phone'); // the index: the pass now writes h1
      phone.edit('h2'); // too late for this pass
      final second = _start(phone, async);
      _landAll(sheet, async);

      expect(first.outcome, SyncOutcome.done);
      expect(second.outcome, SyncOutcome.done);
      expect(sheet.sent, ['index', 'write', 'index', 'write']);
      expect(sheet.rows[_tab]!.map((r) => r?.id), ['h1', 'h2']);
      expect(phone.hasUnsent, isFalse);
    });
  });

  test('an edit made while its write is in flight stays unsent', () {
    fakeAsync((async) {
      final sheet = newSheet([_tab]);
      final phone = _Device(async, open(), 'phone', sheet)..edit('h1');

      _start(phone, async);
      _land(sheet, async, 'phone'); // the index: the pass now writes h1
      phone.edit('h1');
      _landAll(sheet, async);

      expect(phone.hasUnsent, isTrue);
    });
  });

  test('a version restored from the sheet\'s history is written over', () {
    fakeAsync((async) {
      final sheet = newSheet([_tab]);
      final phone = _Device(async, open(), 'phone', sheet)..edit('h1');
      _syncNow(phone, sheet, async);
      final before = sheet.snapshot();

      phone
        ..edit('h1', deleted: true)
        ..edit('h2');
      _syncNow(phone, sheet, async);
      sheet.restore(before); // h1 back as it was, h2 gone
      _syncNow(phone, sheet, async);

      final rows = sheet.rows[_tab]!.nonNulls;
      expect(rows.map((r) => r.id), ['h1', 'h2']);
      expect(rows.first.deleted, isTrue);
    });
  });

  test('two devices that first connect at once both end up whole', () {
    fakeAsync((async) {
      final sheet = newSheet([_tab]);
      final phone = _Device(async, open(), 'phone', sheet);
      final laptop = _Device(async, open(), 'laptop', sheet);
      for (var i = 0; i < 200; i++) {
        phone.edit('p$i');
        laptop.edit('l$i');
      }

      // Both read the empty sheet, so both write rows 0 to 199, and the
      // laptop's write covers the phone's: the "sent" window.
      _start(phone, async);
      _start(laptop, async);
      _land(sheet, async, 'phone');
      _land(sheet, async, 'laptop');
      _land(sheet, async, 'phone');
      _land(sheet, async, 'laptop');
      expect(sheet.rows[_tab]!.map((r) => r!.id[0]).toSet(), {'l'});
      expect(phone.hasUnsent, isFalse);

      // The phone's next pass finds its records missing and sends them again.
      _syncNow(phone, sheet, async);
      _syncNow(laptop, sheet, async);

      final ids = [for (final r in sheet.rows[_tab]!) r!.id];
      expect(ids.toSet(), hasLength(400));
      expect(ids, hasLength(400));
      for (final device in [phone, laptop]) {
        expect(device.records, hasLength(400));
        expect(device.hasUnsent, isFalse);
      }
    });
  });
}

/// One simulated device: its database and its sync.
class _Device {
  _Device(
    this._async,
    this._database,
    this.name,
    TestSheet sheet, {
    List<String> tabs = const [_tab],
  }) {
    sync = SheetSync(
      api: sheet.clientFor(name),
      store: _database.store,
      tabs: tabs,
      layout: 1,
    );
  }

  final FakeAsync _async;
  final _Database _database;
  final String name;
  late final SheetSync sync;
  int _clock = 1765000000000;

  /// Makes or edits [id], as a tap in the app does.
  void edit(String id, {bool deleted = false}) => _wait(
    _database.edit(id, writer: name, now: _clock += 1000, deleted: deleted),
  );

  bool get hasUnsent =>
      _wait(_database.store.transaction((txn) => txn.states(_tab)))
          .any((state) => state.unsent);

  /// Every record, deletes included.
  Map<String, SyncRecord> get records => _wait(
    _database.store.transaction(
      (txn) async => {
        for (final state in await txn.states(_tab))
          state.id: (await txn.record(_tab, state.id))!,
      },
    ),
  );

  T _wait<T>(Future<T> future) {
    late T result;
    future.then((value) => result = value);
    _async.flushMicrotasks();
    return result;
  }
}

/// A started sync, and how it ended once it has.
final class _Run {
  SyncOutcome? outcome;
  Object? error;
}

_Run _start(_Device device, FakeAsync async) {
  final run = _Run();
  device.sync.syncOnce().then<void>(
    (outcome) {
      run.outcome = outcome;
    },
    onError: (Object e) {
      run.error = e;
    },
  );
  async.flushMicrotasks();
  return run;
}

SyncOutcome? _syncNow(_Device device, TestSheet sheet, FakeAsync async) {
  final run = _start(device, async);
  _landAll(sheet, async);
  if (run.error case final error?) throw error;
  return run.outcome;
}

/// Lands every request in the order sent, and the ones they lead to.
void _landAll(TestSheet sheet, FakeAsync async) {
  while (sheet.pending.isNotEmpty) {
    sheet.pending.removeAt(0).land();
    async.flushMicrotasks();
  }
}

/// Lands the first request [device] has in flight.
void _land(TestSheet sheet, FakeAsync async, String device) {
  final request = sheet.pending.firstWhere((r) => r.device == device);
  sheet.pending.remove(request);
  request.land();
  async.flushMicrotasks();
}
