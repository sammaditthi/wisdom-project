import 'sync_record.dart';

/// The rows of a feature's sheet, as the sync reaches them. Rows are counted
/// from 0, the first row under a tab's header.
abstract interface class SheetApi {
  /// The meta tab, plus the id and version of every row that holds a record,
  /// for each of [tabs], an empty tab included. One request.
  Future<SheetIndex> readIndex(List<String> tabs);

  /// What [rows] of each tab hold now; a blank row maps to null. One request.
  Future<Map<String, Map<int, SyncRecord?>>> readRows(
    Map<String, Set<int>> rows,
  );

  /// Applies [write]: one request, or several when it is large. A part that
  /// fails is put right by the next pass.
  Future<void> write(SheetWrite write);
}

// TODO(study-space): say which failure it was, so the sync line can show
// Reconnect or Drive full. sheet-sync-design.md, *Left to the builder*.
/// A sync failure retrying can't fix: access revoked, a web sign-in that needs
/// a tap, the person's Drive full, a web tab that must reload. The scheduler
/// stops at once and waits for the person.
class SyncNeedsPerson implements Exception {
  const SyncNeedsPerson();
}

/// What one read of the index found.
final class SheetIndex {
  const SheetIndex({required this.layout, required this.tabs});

  /// The sheet's layout version, from the meta tab.
  final int layout;

  /// Per tab asked for, every row that holds a record.
  final Map<String, List<IndexEntry>> tabs;
}

final class IndexEntry {
  const IndexEntry(this.row, this.id, this.version);

  final int row;
  final String id;
  final SyncVersion version;
}

/// One write: records onto their rows, and rows to blank (older copies of a
/// record found on a second row).
final class SheetWrite {
  const SheetWrite({required this.records, required this.blanks});

  final Map<String, Map<int, SyncRecord>> records;
  final Map<String, Set<int>> blanks;

  bool get isEmpty =>
      records.values.every((rows) => rows.isEmpty) &&
      blanks.values.every((rows) => rows.isEmpty);
}
