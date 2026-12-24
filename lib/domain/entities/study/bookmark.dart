import 'package:freezed_annotation/freezed_annotation.dart';

part 'bookmark.freezed.dart';

/// A bookmark on a tree entry: a sutta, a vagga, anything the tree lists
/// (`study-space-design.md`, *Bookmarks, Read later and Read*).
@freezed
abstract class Bookmark with _$Bookmark {
  const factory Bookmark({
    /// The entry, and the bookmark's id: one bookmark per entry.
    required String nodeKey,
    required DateTime created,

    /// The canon text version the bookmark was made on.
    required String canon,
  }) = _Bookmark;
}
