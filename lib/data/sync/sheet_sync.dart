import 'sheet_api.dart';
import 'sync_record.dart';
import 'sync_store.dart';

enum SyncOutcome {
  done,

  /// The sheet was changed by a newer app: nothing synced until this updates.
  newerLayout,
}

/// One device's sync of a feature's data tabs with its sheet: read the index,
/// fetch the rows that changed, write what the sheet lacks or holds older.
/// Generic: it knows tabs, rows and the four sync columns, never what a record
/// means. Rules: `docs/todo/notes/sheet-sync-design.md`.
class SheetSync {
  SheetSync({
    required this.api,
    required this.store,
    required this.tabs,
    required this.layout,
  });

  final SheetApi api;
  final SyncStore store;
  final List<String> tabs;

  /// The newest sheet layout this app knows.
  final int layout;

  Future<SyncOutcome>? _running;
  bool _again = false;

  /// One sync pass. Asked while one runs, it runs one more after it, so an
  /// edit made too late for the running pass is sent too. A pass that fails
  /// leaves nothing the next pass can't put right.
  Future<SyncOutcome> syncOnce() {
    if (_running case final running?) {
      _again = true;
      return running;
    }
    return _running = _passes();
  }

  Future<SyncOutcome> _passes() async {
    try {
      SyncOutcome outcome;
      do {
        _again = false;
        outcome = await _pass();
      } while (_again && outcome == SyncOutcome.done);
      return outcome;
    } finally {
      _running = null;
    }
  }

  Future<SyncOutcome> _pass() async {
    final index = await api.readIndex(tabs);
    if (index.layout > layout) return SyncOutcome.newerLayout;
    final sheet = {
      for (final tab in tabs)
        // Never read a missing tab as empty: the write would cover its rows.
        tab: _TabIndex(
          index.tabs[tab] ?? (throw StateError('The index lacks tab $tab.')),
        ),
    };

    final wanted = await store.transaction((txn) async {
      final wanted = <String, Set<int>>{};
      for (final tab in tabs) {
        final mine = {for (final s in await txn.states(tab)) s.id: s.version};
        final rows = {
          for (final held in sheet[tab]!.newest.values)
            if (mine[held.id] == null || held.version > mine[held.id]!)
              held.row,
        };
        if (rows.isNotEmpty) wanted[tab] = rows;
      }
      return wanted;
    });
    final fetched = wanted.isEmpty
        ? const <String, Map<int, SyncRecord?>>{}
        : await api.readRows(wanted);

    final write = await store.transaction((txn) async {
      final records = <String, Map<int, SyncRecord>>{};
      final blanks = <String, Set<int>>{};
      for (final tab in tabs) {
        for (final got in (fetched[tab] ?? const <int, SyncRecord?>{}).values) {
          if (got == null) continue;
          final mine = await txn.record(tab, got.id);
          if (mine == null || got.version > mine.version) {
            await txn.putFromSheet(tab, got);
          }
        }
        records[tab] = await _planTab(txn, tab, sheet[tab]!);
        blanks[tab] = sheet[tab]!.duplicates;
      }
      return SheetWrite(records: records, blanks: blanks);
    });
    if (write.isEmpty) return SyncOutcome.done;
    await api.write(write);

    // Google took the write: what it held is sent, unless edited since.
    await store.transaction((txn) async {
      for (final MapEntry(key: tab, value: rows) in write.records.entries) {
        for (final sent in rows.values) {
          if ((await txn.record(tab, sent.id))?.version == sent.version) {
            await txn.mark(tab, sent.id, unsent: false);
          }
        }
      }
    });
    return SyncOutcome.done;
  }

  /// Compares [tab]'s records with what the sheet holds, and plans its write:
  /// a record the sheet holds older goes onto that row, one it lacks onto the
  /// first free row.
  Future<Map<int, SyncRecord>> _planTab(
    SyncTxn txn,
    String tab,
    _TabIndex sheet,
  ) async {
    final ids = <int, String>{};
    final missing = <String>[];
    for (final s in await txn.states(tab)) {
      final held = sheet.newest[s.id];
      if (held == null) {
        // Missing never means deleted: it is sent again.
        missing.add(s.id);
      } else if (held.version < s.version) {
        ids[held.row] = s.id;
      } else if (held.version == s.version && s.unsent) {
        await txn.mark(tab, s.id, unsent: false);
      }
      // A newer copy on the sheet is one the fetch missed, because its row
      // changed in between. The next pass fetches it.
    }
    var free = 0;
    for (final id in missing) {
      while (sheet.used.contains(free)) {
        free++;
      }
      ids[free++] = id;
    }

    final records = <int, SyncRecord>{};
    for (final MapEntry(key: row, value: id) in ids.entries) {
      await txn.mark(tab, id, unsent: true);
      records[row] = (await txn.record(tab, id))!;
    }
    return records;
  }
}

/// One tab of the index: the newest copy of each id, and the rows holding an
/// older copy of one, which the next write blanks.
final class _TabIndex {
  _TabIndex(List<IndexEntry> entries) {
    for (final e in entries) {
      used.add(e.row);
      final kept = newest[e.id];
      if (kept == null) {
        newest[e.id] = e;
      } else if (e.version > kept.version) {
        duplicates.add(kept.row);
        newest[e.id] = e;
      } else {
        duplicates.add(e.row);
      }
    }
  }

  final newest = <String, IndexEntry>{};
  final duplicates = <int>{};
  final used = <int>{};
}
