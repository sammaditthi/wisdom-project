/// A record's version: the higher `(updatedAt, writer)` pair is the newer one.
final class SyncVersion implements Comparable<SyncVersion> {
  const SyncVersion(this.updatedAt, this.writer);

  /// Milliseconds since the epoch, on the clock of the device that wrote it.
  final int updatedAt;

  /// The writing device's id. Breaks a tie in [updatedAt].
  final String writer;

  @override
  int compareTo(SyncVersion other) {
    final byTime = updatedAt.compareTo(other.updatedAt);
    return byTime != 0 ? byTime : writer.compareTo(other.writer);
  }

  bool operator >(SyncVersion other) => compareTo(other) > 0;
  bool operator <(SyncVersion other) => compareTo(other) < 0;

  @override
  bool operator ==(Object other) =>
      other is SyncVersion &&
      other.updatedAt == updatedAt &&
      other.writer == writer;

  @override
  int get hashCode => Object.hash(updatedAt, writer);

  @override
  String toString() => '$updatedAt/$writer';
}

/// One row of a data tab: the four sync columns, then the feature's own
/// [cells], which the sync carries but never reads.
final class SyncRecord {
  const SyncRecord({
    required this.id,
    required this.version,
    required this.deleted,
    required this.cells,
  });

  final String id;
  final SyncVersion version;

  /// A delete is a flag with the cells blanked, so every device learns of it.
  final bool deleted;
  final List<Object?> cells;

  @override
  String toString() => '$id@$version${deleted ? ' deleted' : ''}';
}

/// The `updatedAt` for an edit of a record last stamped [previous]: later
/// than it even when this device's clock is behind, so an edit never loses to
/// the version it was made from.
int nextStamp(int now, int? previous) =>
    previous == null || now > previous ? now : previous + 1;
