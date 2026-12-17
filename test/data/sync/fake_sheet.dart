import 'dart:async';
import 'dart:math';

import 'package:the_wisdom_project/data/sync/sheet_api.dart';
import 'package:the_wisdom_project/data/sync/sync_record.dart';

/// Per tab, its data rows from row 0; null is a blank row.
typedef SheetRows = Map<String, List<SyncRecord?>>;

/// A sheet the fixed steps run on: [FakeSheet], or a fake Google behind the
/// real `GoogleSheetApi`.
abstract interface class TestSheet {
  set layout(int version);

  /// What the data tabs hold now.
  SheetRows get rows;
  List<PendingRequest> get pending;
  List<String> get sent;

  SheetApi clientFor(String device);

  Object snapshot();
  void restore(covariant Object snapshot);
}

/// A sheet in memory, shared by every simulated device. A request waits in
/// [pending] until the test lands it, so other devices can act between one
/// device's read and its write, as on the real network.
class FakeSheet implements TestSheet {
  FakeSheet(Iterable<String> tabs) : rows = {for (final t in tabs) t: []};

  @override
  SheetRows rows;
  @override
  int layout = 1;

  @override
  final pending = <PendingRequest>[];
  int writes = 0;

  /// The kind of each request sent, in order: `index`, `rows` or `write`.
  @override
  final sent = <String>[];

  @override
  SheetApi clientFor(String device) => _Client(this, device);

  /// A copy of every row, as Google's version history keeps it.
  @override
  SheetRows snapshot() => {
    for (final e in rows.entries) e.key: [...e.value],
  };

  /// Restores [snapshot], as File → Version history → Restore does.
  @override
  void restore(SheetRows snapshot) => rows = {
    for (final e in snapshot.entries) e.key: [...e.value],
  };

  /// Sorts a tab's rows by hand: every row may move, blanks included.
  void sortByHand(String tab, Random rng) => rows[tab]!.shuffle(rng);

  /// Deletes one to three rows by hand, blank or not: the rows below move up.
  void deleteRowsByHand(String tab, Random rng) {
    final list = rows[tab]!;
    for (var n = 1 + rng.nextInt(3); n > 0 && list.isNotEmpty; n--) {
      list.removeAt(rng.nextInt(list.length));
    }
  }

  /// Inserts one to three blank rows by hand: the rows below move down.
  void insertRowsByHand(String tab, Random rng) {
    final list = rows[tab]!;
    for (var n = 1 + rng.nextInt(3); n > 0; n--) {
      list.insert(rng.nextInt(list.length + 1), null);
    }
  }

  /// Copies a row and pastes it as a new row: one record on two rows.
  void copyRowByHand(String tab, Random rng) {
    final list = rows[tab]!;
    final filled = [
      for (final (row, r) in list.indexed)
        if (r != null) row,
    ];
    if (filled.isEmpty) return;
    final copy = list[filled[rng.nextInt(filled.length)]];
    list.insert(rng.nextInt(list.length + 1), copy);
  }

  /// A tab the sheet lacks is left out of the index.
  SheetIndex _index(List<String> tabs) => SheetIndex(
    layout: layout,
    tabs: {
      for (final tab in tabs)
        if (rows[tab] case final list?)
          tab: [
            for (final (row, r) in list.indexed)
              if (r != null) IndexEntry(row, r.id, r.version),
          ],
    },
  );

  Map<String, Map<int, SyncRecord?>> _read(Map<String, Set<int>> wanted) => {
    for (final MapEntry(key: tab, value: want) in wanted.entries)
      tab: {
        for (final row in want)
          row: row < rows[tab]!.length ? rows[tab]![row] : null,
      },
  };

  /// Applies [write]. With [lands], only the rows it says yes to change, as
  /// when a write split in parts is cut off.
  void _write(SheetWrite write, bool Function()? lands) {
    writes++;
    for (final MapEntry(key: tab, value: blanks) in write.blanks.entries) {
      for (final row in blanks) {
        if (lands != null && !lands()) continue;
        if (row < rows[tab]!.length) rows[tab]![row] = null;
      }
    }
    for (final MapEntry(key: tab, value: records) in write.records.entries) {
      final list = rows[tab]!;
      for (final MapEntry(key: row, value: record) in records.entries) {
        if (lands != null && !lands()) continue;
        while (list.length <= row) {
          list.add(null);
        }
        list[row] = record;
      }
    }
  }
}

/// One request on its way to the sheet.
class PendingRequest {
  PendingRequest(this.device, this._apply, this._done);

  final String device;
  final Object? Function(bool Function()? lands) _apply;
  final Completer<Object?> _done;

  /// The app that sent it was killed: it may still land, but no one hears.
  bool orphaned = false;

  void land() {
    final result = _apply(null);
    if (!orphaned) _done.complete(result);
  }

  /// The connection drops. A write may have landed before it did, whole or,
  /// with [partly], only some of its rows.
  void fail({required bool afterLanding, Random? partly}) {
    if (afterLanding) {
      _apply(partly?.nextBool);
    }
    if (!orphaned) _done.completeError(const _Offline());
  }
}

class _Offline implements Exception {
  const _Offline();
}

class _Client implements SheetApi {
  _Client(this._sheet, this._device);

  final FakeSheet _sheet;
  final String _device;

  Future<T> _send<T>(String kind, T Function(bool Function()? lands) apply) {
    final done = Completer<Object?>();
    _sheet.sent.add(kind);
    _sheet.pending.add(PendingRequest(_device, apply, done));
    return done.future.then((result) => result as T);
  }

  @override
  Future<SheetIndex> readIndex(List<String> tabs) =>
      _send('index', (_) => _sheet._index(tabs));

  @override
  Future<Map<String, Map<int, SyncRecord?>>> readRows(
    Map<String, Set<int>> rows,
  ) => _send('rows', (_) => _sheet._read(rows));

  @override
  Future<void> write(SheetWrite write) =>
      _send('write', (lands) => _sheet._write(write, lands));
}
