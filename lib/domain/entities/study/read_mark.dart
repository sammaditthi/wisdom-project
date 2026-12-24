import 'package:freezed_annotation/freezed_annotation.dart';

part 'read_mark.freezed.dart';

/// A tree entry is one of these or neither, never both. The names are what
/// `notes.db` and the sheet hold, so don't rename them.
enum ReadStatus { later, read }

/// *Read later* or *Read* on a tree entry: its state now, not a log of reads
/// (`study-space-design.md`, *Bookmarks, Read later and Read*).
@freezed
abstract class ReadMark with _$ReadMark {
  const factory ReadMark({
    /// The entry, and the mark's id: one mark per entry.
    required String nodeKey,
    required ReadStatus status,

    /// When [status] was set.
    required DateTime since,

    /// The canon text version the mark was made on.
    required String canon,
  }) = _ReadMark;
}
