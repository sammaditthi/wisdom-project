import 'package:the_wisdom_project/data/sync/sync_record.dart';
import 'package:the_wisdom_project/data/sync/sync_store.dart';

/// A device's local database in memory. Transactions run one at a time.
class MemorySyncStore implements SyncStore, SyncTxn {
  MemorySyncStore();

  /// A copy of [other], as an OS backup restores it.
  MemorySyncStore.copyOf(MemorySyncStore other) {
    for (final MapEntry(key: tab, value: kept) in other._tabs.entries) {
      _tabs[tab] = {...kept};
    }
  }

  final _tabs = <String, Map<String, _Kept>>{};
  Future<void> _queue = Future.value();

  Map<String, _Kept> _tab(String tab) => _tabs[tab] ??= {};

  @override
  Future<T> transaction<T>(Future<T> Function(SyncTxn txn) action) {
    final result = _queue.then((_) => action(this));
    _queue = result.then((_) {}, onError: (_) {});
    return result;
  }

  /// A local edit, stamped as a feature's repository stamps it. Returns the
  /// version it was made from, if any, and the new one.
  Future<(SyncVersion?, SyncRecord)> edit(
    String tab,
    String id, {
    required String writer,
    required int now,
    required bool deleted,
    List<Object?> cells = const [],
  }) => transaction((_) async {
    final kept = _tab(tab)[id];
    final record = SyncRecord(
      id: id,
      version: SyncVersion(
        nextStamp(now, kept?.record.version.updatedAt),
        writer,
      ),
      deleted: deleted,
      cells: deleted ? const [] : cells,
    );
    _tab(tab)[id] = _Kept(record, unsent: true);
    return (kept?.record.version, record);
  });

  /// Every record in [tab], deletes included.
  Map<String, SyncRecord> records(String tab) => {
    for (final MapEntry(key: id, value: kept) in _tab(tab).entries)
      id: kept.record,
  };

  /// The records in [tab] this device takes as sent.
  Iterable<SyncRecord> sent(String tab) => [
    for (final kept in _tab(tab).values)
      if (!kept.unsent) kept.record,
  ];

  bool hasUnsent(String tab) => _tab(tab).values.any((k) => k.unsent);

  @override
  Future<List<LocalSyncState>> states(String tab) async => [
    for (final kept in _tab(tab).values)
      LocalSyncState(
        id: kept.record.id,
        version: kept.record.version,
        unsent: kept.unsent,
      ),
  ];

  @override
  Future<SyncRecord?> record(String tab, String id) async =>
      _tab(tab)[id]?.record;

  @override
  Future<void> putFromSheet(String tab, SyncRecord record) async =>
      _tab(tab)[record.id] = _Kept(record, unsent: false);

  @override
  Future<void> mark(String tab, String id, {required bool unsent}) async {
    _tab(tab)[id] = _Kept(_tab(tab)[id]!.record, unsent: unsent);
  }
}

final class _Kept {
  const _Kept(this.record, {required this.unsent});

  final SyncRecord record;
  final bool unsent;
}
