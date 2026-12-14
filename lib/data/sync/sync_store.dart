import 'sync_record.dart';

/// A feature's local database, as the sync reaches it.
abstract interface class SyncStore {
  /// Runs [action] as one transaction: it sees one consistent state, and no
  /// edit lands in the middle of it.
  Future<T> transaction<T>(Future<T> Function(SyncTxn txn) action);
}

abstract interface class SyncTxn {
  /// The sync state of every record in [tab], deletes included.
  Future<List<LocalSyncState>> states(String tab);

  Future<SyncRecord?> record(String tab, String id);

  /// Keeps [record] as the sheet holds it: nothing to send.
  Future<void> putFromSheet(String tab, SyncRecord record);

  Future<void> mark(String tab, String id, {required bool unsent});
}

/// What the sync keeps for one record on this device.
final class LocalSyncState {
  const LocalSyncState({
    required this.id,
    required this.version,
    required this.unsent,
  });

  final String id;
  final SyncVersion version;

  /// This version hasn't reached the sheet yet. Only the sync line reads it:
  /// each pass works out what to send from the index.
  final bool unsent;
}
